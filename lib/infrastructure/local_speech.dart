import 'dart:async';
import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';
import 'package:flutter_tts/flutter_tts.dart';

// The only input is authored catalog text. No microphone or learner input.
final class LocalSpeech {
  LocalSpeech({
    PiperSpeech? piper,
    bool Function(String, bool)? linuxFallback,
    this.fallbackPlayback,
  }) : _piper = piper ?? PiperSpeech(),
       _linuxFallback = linuxFallback;

  final PiperSpeech _piper;
  final bool Function(String, bool)? _linuxFallback;
  // Injected players without a completion signal remain stoppable.
  final Future<void> Function()? fallbackPlayback;
  static FlutterTts? _tts;
  static _LinuxSpeech? _linux;
  int _revision = 0;
  bool _active = false;
  bool usesPiper = false;

  // Flutter's Linux embedder enables the semantics tree even without an
  // active screen reader. Only the AT-SPI screen reader flag is relevant.
  Future<bool> linuxScreenReader() async {
    if (!Platform.isLinux ||
        _linuxFallback != null ||
        !Platform.environment.containsKey('DBUS_SESSION_BUS_ADDRESS')) {
      return false;
    }
    try {
      final result = await Process.run('/usr/bin/gdbus', const [
        'call',
        '--session',
        '--timeout',
        '1',
        '--dest',
        'org.a11y.Bus',
        '--object-path',
        '/org/a11y/bus',
        '--method',
        'org.freedesktop.DBus.Properties.Get',
        'org.a11y.Status',
        'ScreenReaderEnabled',
      ]);
      return result.exitCode == 0 &&
          result.stdout.toString().contains('<true>');
    } on ProcessException {
      return false;
    }
  }

  static Map<String, String>? voice(Iterable voices, {required bool android}) {
    for (final tag in ['de-at', 'de-de']) {
      for (final v in voices.whereType<Map>()) {
        if (android && v['network_required'] != '0') continue;
        final name = v['name'], locale = v['locale'];
        if (name is String &&
            locale is String &&
            locale.replaceAll('_', '-').toLowerCase() == tag) {
          return {'name': name, 'locale': locale};
        }
      }
    }
    return null;
  }

  Future<bool> read(
    String text,
    bool slow, {
    bool preferPiper = true,
    void Function()? onDone,
  }) async {
    final revision = ++_revision;
    try {
      text = spokenText(text);
      if (text.isEmpty) return false;
      if (Platform.isLinux) {
        _piper.stop();
        _linux?.stop();
        final neural = preferPiper && await _piper.read(text, slow);
        if (revision != _revision) return false;
        usesPiper = neural;
        if (neural) {
          if (onDone != null) {
            unawaited(
              _piper.playback?.then((_) {
                if (revision == _revision) onDone();
              }),
            );
          }
          return true;
        }
        _active =
            _linuxFallback?.call(text, slow) ??
            (_linux ??= _LinuxSpeech()).read(text, slow);
        if (_active && onDone != null) {
          unawaited(_waitForSystemVoice(revision, onDone));
        }
        return _active;
      }
      final speech = _tts ??= FlutterTts();
      final voices = await speech.getVoices;
      if (voices is! List || revision != _revision) return false;
      final choice = voice(voices, android: Platform.isAndroid);
      if (choice == null) return false;
      await speech.stop();
      if (revision != _revision) return false;
      if (await speech.setVoice(choice) != 1 || revision != _revision) {
        return false;
      }
      await speech.setSpeechRate(slow ? 0.28 : 0.36);
      if (revision != _revision) return false;
      try {
        await speech.setPitch(1.17);
      } catch (_) {
        /* Optional on some devices. */
      }
      if (revision != _revision) return false;
      speech.setCompletionHandler(() {
        if (revision == _revision) onDone?.call();
      });
      _active = true;
      return await speech.speak(text) == 1;
    } catch (_) {
      return false;
    }
  }

  Future<void> _waitForSystemVoice(int revision, void Function() onDone) async {
    if (_linuxFallback != null) {
      final wait = fallbackPlayback;
      if (wait == null) return;
      await wait();
    } else {
      do {
        await Future<void>.delayed(const Duration(milliseconds: 150));
        if (revision != _revision) return;
      } while (_linux!.isPlaying() != 0);
    }
    if (revision == _revision) onDone();
  }

  // Only interpret arithmetic between numbers. Dashes in syllables and
  // punctuation in ordinary text must retain their pronunciation.
  static String spokenText(String source) {
    const operations = {
      '+': 'plus',
      '-': 'minus',
      '−': 'minus',
      '·': 'mal',
      '×': 'mal',
      '*': 'mal',
      '÷': 'geteilt durch',
      ':': 'geteilt durch',
      '=': 'ist gleich',
      '<': 'ist kleiner als',
      '>': 'ist größer als',
    };
    const parts = [
      '',
      '',
      'Halbe',
      'Drittel',
      'Viertel',
      'Fünftel',
      'Sechstel',
      'Siebtel',
      'Achtel',
      'Neuntel',
      'Zehntel',
    ];
    const units = {
      'cm²': 'Quadratzentimeter',
      'm²': 'Quadratmeter',
      'dm²': 'Quadratdezimeter',
      'mm²': 'Quadratmillimeter',
      'km²': 'Quadratkilometer',
      'km': 'Kilometer',
      'm': 'Meter',
      'cm': 'Zentimeter',
      'mm': 'Millimeter',
      'dm': 'Dezimeter',
      'kg': 'Kilogramm',
      'dag': 'Dekagramm',
      'g': 'Gramm',
      'l': 'Liter',
      'ml': 'Milliliter',
      '€': 'Euro',
      'ct': 'Cent',
      'min': 'Minuten',
    };
    return source
        .trim()
        .replaceAllMapped(
          RegExp(r'(?<=\d)\s*([+−·×*÷=<>-]|\s:\s)\s*(?=\d|\?)'),
          (m) => ' ${operations[m[1]!.trim()]} ',
        )
        .replaceAllMapped(RegExp(r'\b(\d+)/(10|[2-9])\b'), (m) {
          final d = int.parse(m[2]!);
          if (d == 2 && m[1] == '1') return 'ein Halb';
          return '${m[1] == '1' ? 'ein' : m[1]} ${parts[d]}';
        })
        .replaceAllMapped(
          RegExp(
            r'(?<=\d) *(km²|cm²|mm²|dm²|m²|mm|cm|dm|km|kg|dag|ml|min|ct|m|g|l|€)(?![A-Za-zÄÖÜäöüß²])',
          ),
          (m) => ' ${units[m[1]]}',
        );
  }

  Future<void> stop() async {
    _revision++;
    _piper.stop();
    if (!_active) return;
    _active = false;
    try {
      if (Platform.isLinux) {
        _linux?.stop();
      } else {
        await _tts?.stop();
      }
    } catch (_) {
      return;
    }
  }
}

/// Runs an optional, explicitly installed German Piper voice on Linux.
final class PiperSpeech {
  PiperSpeech({
    Map<String, String>? environment,
    Directory? temporaryRoot,
    Duration synthesisTimeout = const Duration(seconds: 18),
  }) : _environment = environment ?? Platform.environment,
       _temporaryRoot = temporaryRoot ?? Directory.systemTemp,
       _synthesisTimeout = synthesisTimeout;

  final Map<String, String> _environment;
  final Directory _temporaryRoot;
  final Duration _synthesisTimeout;
  Process? _process;
  Future<int>? _playback;
  Future<int>? get playback => _playback;
  int _revision = 0;

  static bool get supported => Platform.isLinux;

  String? get _voiceDirectory {
    final data = _environment['XDG_DATA_HOME'];
    final home = _environment['HOME'];
    final base = data != null && data.startsWith('/')
        ? data
        : home != null && home.startsWith('/')
        ? '$home/.local/share'
        : null;
    return base == null ? null : '$base/lernraum/voices';
  }

  String? _onPath(String executable) {
    final home = _environment['HOME'];
    final directories = [
      if (executable == 'piper' && _voiceDirectory != null)
        '$_voiceDirectory/engine/bin',
      ...(_environment['PATH'] ?? '').split(':'),
      if (executable == 'piper' && home != null) '$home/.local/bin',
    ];
    for (final directory in directories) {
      if (!directory.startsWith('/')) continue;
      final file = File('$directory/$executable');
      if (file.existsSync() && (file.statSync().mode & 0x49) != 0) {
        return file.path;
      }
    }
    return null;
  }

  String? _modelPath() {
    final override = _environment['LERNRAUM_PIPER_MODEL'];
    if (override != null) {
      return override.startsWith('/') && override.endsWith('.onnx')
          ? override
          : null;
    }
    final directory = _voiceDirectory;
    return directory == null
        ? null
        : '$directory/de_DE-thorsten_cc0-medium.onnx';
  }

  Future<String?> _config(String model) async {
    final config = File('$model.json');
    if (!File(model).existsSync() ||
        !config.existsSync() ||
        config.lengthSync() > 1024 * 1024) {
      return null;
    }
    final configText = await config.readAsString();
    final decoded = jsonDecode(configText);
    // Piper also supports phonemizers that fetch extra data on demand.
    if (decoded is! Map ||
        decoded['phoneme_type'] != 'espeak' ||
        decoded['espeak'] is! Map ||
        !{'de', 'de-at', 'de-de'}.contains(decoded['espeak']['voice'])) {
      return null;
    }
    return configText;
  }

  // This is a local installation check, not a playback guarantee.
  Future<bool> installed() async {
    try {
      final model = _modelPath();
      return supported &&
          model != null &&
          _onPath('piper') != null &&
          _players().isNotEmpty &&
          await _config(model) != null;
    } catch (_) {
      return false;
    }
  }

  List<List<String>> _players() {
    final runtime = _environment['XDG_RUNTIME_DIR'];
    final pulse = _onPath('paplay');
    final alsa = _onPath('aplay');
    return [
      if (pulse != null && runtime != null && runtime.startsWith('/'))
        [pulse, '--server=unix:$runtime/pulse/native'],
      if (alsa != null) [alsa, '-q', '-D', 'plughw:0'],
    ];
  }

  Future<Process?> _start(
    String executable,
    List<String> arguments,
    int revision,
  ) async {
    if (revision != _revision) return null;
    final process = await Process.start(executable, arguments);
    unawaited(process.stdout.drain<void>());
    unawaited(process.stderr.drain<void>());
    if (revision != _revision) {
      process.kill(ProcessSignal.sigkill);
      return null;
    }
    _process = process;
    return process;
  }

  Future<bool> read(String text, bool slow) async {
    stop();
    final revision = _revision;
    Directory? work;
    var playing = false;
    try {
      final model = _modelPath();
      final piper = _onPath('piper');
      final players = _players();
      if (model == null || piper == null || players.isEmpty) return false;
      final configText = await _config(model);
      if (revision != _revision || configText == null) return false;
      work = await _temporaryRoot.createTemp('lernraum-speech-');
      final checkedConfig = File('${work.path}/voice.json');
      await checkedConfig.writeAsString(configText);
      final wav = File('${work.path}/line.wav');
      final filter = _onPath('ffmpeg');
      final standard =
          _environment['LERNRAUM_PIPER_MODEL'] == null &&
          (jsonDecode(configText) as Map)['audio']?['sample_rate'] == 22050;
      final brighten = standard && filter != null;
      final engine = await _start(piper, [
        '-m',
        model,
        '-c',
        checkedConfig.path,
        '-f',
        wav.path,
        '--length_scale',
        brighten ? '1.25' : (slow ? '1.68' : '1.36'),
        '--sentence-silence',
        brighten ? '.26' : '.38',
        '--volume',
        '.90',
        '--noise-w-scale',
        '.47',
      ], revision);
      if (engine == null) return false;
      engine.stdin.writeln(text);
      final exit = await Future.wait([engine.stdin.close(), engine.exitCode])
          .timeout(_synthesisTimeout);
      if (revision != _revision || exit.last != 0 || !await _isWave(wav)) {
        return false;
      }
      var output = wav;
      if (brighten) {
        // Keep the installed model intact. Raise pitch, then stretch speech
        // independently so that the little guide still leaves thinking time.
        final result = File('${work.path}/friend.wav');
        try {
          final effect = await _start(filter, [
            '-nostdin',
            '-loglevel',
            'error',
            '-protocol_whitelist',
            'file',
            '-f',
            'wav',
            '-i',
            wav.path,
            '-af',
            'asetrate=27342,aresample=24000,atempo=${slow ? ".56" : ".678"},lowpass=f=8400',
            result.path,
          ], revision);
          if (effect == null) return false;
          unawaited(effect.stdin.close());
          final code = await effect.exitCode.timeout(
            const Duration(seconds: 4),
            onTimeout: () {
              effect.kill(ProcessSignal.sigkill);
              return -1;
            },
          );
          if (code == 0 && await _isWave(result)) output = result;
        } on ProcessException {
          /* The unfiltered local voice remains available. */
        }
      }
      for (final player in players) {
        try {
          final playback = await _start(player.first, [
            ...player.skip(1),
            output.path,
          ], revision);
          if (playback == null) return false;
          unawaited(playback.stdin.close());
          final began = await playback.exitCode
              .then((code) => code == 0)
              .timeout(
                const Duration(milliseconds: 150),
                onTimeout: () => true,
              );
          if (revision != _revision) return false;
          if (!began) continue;
          playing = true;
          _playback = playback.exitCode;
          final playbackWork = work;
          unawaited(
            playback.exitCode.then((_) async {
              if (_process == playback) _process = null;
              await _clean(playbackWork);
            }),
          );
          return true;
        } on ProcessException {
          continue;
        }
      }
      return false;
    } catch (_) {
      return false;
    } finally {
      if (!playing) {
        if (revision == _revision) stop();
        if (work != null) await _clean(work);
      }
    }
  }

  static Future<bool> _isWave(File output) async {
    if (await output.length() <= 44) return false;
    final file = await output.open();
    try {
      final header = await file.read(12);
      return header.length == 12 &&
          ascii.decode(header.take(4).toList(), allowInvalid: true) == 'RIFF' &&
          ascii.decode(header.skip(8).toList(), allowInvalid: true) == 'WAVE';
    } finally {
      await file.close();
    }
  }

  static Future<void> _clean(Directory work) async {
    try {
      await work.delete(recursive: true);
    } on FileSystemException {
      return;
    }
  }

  void stop() {
    _revision++;
    _playback = null;
    _process?.kill(ProcessSignal.sigkill);
    _process = null;
  }
}

// eSpeak NG public C API. Playback mode copies the UTF-8 bytes before return.
final class _LinuxSpeech {
  final _lib = DynamicLibrary.open('libespeak-ng.so.1');
  late final isPlaying = _lib.lookupFunction<Int32 Function(), int Function()>(
    'espeak_IsPlaying',
  );
  late final stop = _lib.lookupFunction<Int32 Function(), int Function()>(
    'espeak_Cancel',
  );
  late final _rate = _lib
      .lookupFunction<
        Int32 Function(Int32, Int32, Int32),
        int Function(int, int, int)
      >('espeak_SetParameter');
  late final _synth = _lib
      .lookupFunction<
        Int32 Function(
          Pointer<Utf8>,
          Size,
          Uint32,
          Int32,
          Uint32,
          Uint32,
          Pointer<Uint32>,
          Pointer<Void>,
        ),
        int Function(
          Pointer<Utf8>,
          int,
          int,
          int,
          int,
          int,
          Pointer<Uint32>,
          Pointer<Void>,
        )
      >('espeak_Synth');
  _LinuxSpeech() {
    final start = _lib
        .lookupFunction<
          Int32 Function(Int32, Int32, Pointer<Utf8>, Int32),
          int Function(int, int, Pointer<Utf8>, int)
        >('espeak_Initialize');
    if (start(0, 0, nullptr, 0x8000) <= 0) {
      throw StateError('Speech unavailable');
    }
    final select = _lib
        .lookupFunction<
          Int32 Function(Pointer<Utf8>),
          int Function(Pointer<Utf8>)
        >('espeak_SetVoiceByName');
    using((arena) {
      if (select('de'.toNativeUtf8(allocator: arena)) != 0) {
        throw StateError('Voice unavailable');
      }
    });
  }
  bool read(String text, bool slow) => using((arena) {
    stop();
    _rate(1, slow ? 92 : 113, 0);
    _rate(3, 62, 0);
    _rate(4, 58, 0);
    final input = text.toNativeUtf8(allocator: arena);
    return _synth(input, input.length + 1, 0, 1, 0, 1, nullptr, nullptr) == 0;
  });
}
