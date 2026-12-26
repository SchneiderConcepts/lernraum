@TestOn('linux')
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/infrastructure/local_speech.dart';

void main() {
  const germanConfig = '{"phoneme_type":"espeak","espeak":{"voice":"de"}}';
  late Directory root;
  late Directory bin;
  late Directory work;
  late File config;
  late File model;
  late File log;
  late PiperSpeech piper;

  Future<void> executable(String name, String script) async {
    final path = '${bin.path}/$name';
    await File(path).writeAsString('#!/bin/sh\nset -eu\n$script\n');
    final result = await Process.run('chmod', ['700', path]);
    expect(result.exitCode, 0);
  }

  Future<void> waitFor(bool Function() condition) async {
    for (var i = 0; i < 100; i++) {
      if (condition()) return;
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    fail('The local speech process did not reach the expected state.');
  }

  setUp(() async {
    root = await Directory.systemTemp.createTemp('lernraum-speech-test-');
    bin = await Directory('${root.path}/bin').create();
    work = await Directory('${root.path}/work').create();
    model = await File('${root.path}/voice.onnx').writeAsString('fake model');
    config = await File('${model.path}.json').writeAsString(germanConfig);
    log = File('${root.path}/input');
    piper = PiperSpeech(
      environment: {
        'PATH': bin.path,
        'LERNRAUM_PIPER_MODEL': model.path,
        'XDG_RUNTIME_DIR': root.path,
      },
      temporaryRoot: work,
    );
  });

  tearDown(() async {
    piper.stop();
    await waitFor(() => work.listSync().isEmpty);
    await root.delete(recursive: true);
  });

  test(
    'Piper receives curated text on stdin and locally plays its WAV',
    () async {
      await executable('piper', '''
test "\$1" = -m
test "\$2" = '${model.path}'
test "\$3" = -c
test "\$(cat "\$4")" = '$germanConfig'
test "\$5" = -f
test "\$7" = --length_scale
test "\$8" = 1.68
cat > '${log.path}'
printf 'RIFF1234WAVE00000000000000000000000000000000000' > "\$6"
''');
      await executable('paplay', '''
test "\$1" = '--server=unix:${root.path}/pulse/native'
exit 1
''');
      await executable('aplay', '''
test "\$1" = -q
test "\$2" = -D
test "\$3" = plughw:0
test -s "\$4"
printf 'played' > '${root.path}/played'
''');
      var fallbackCalls = 0;
      final speech = LocalSpeech(
        piper: piper,
        linuxFallback: (_, _) {
          fallbackCalls++;
          return true;
        },
      );
      expect(await speech.read('Jänner, Straße und ein Würfel', true), isTrue);
      expect(await log.readAsString(), 'Jänner, Straße und ein Würfel\n');
      expect(File('${root.path}/played').existsSync(), isTrue);
      expect(fallbackCalls, 0);
      expect(speech.usesPiper, isTrue);
    },
  );

  test(
    'Missing or nonlocal phonemizer configurations use the local fallback',
    () async {
      await executable('piper', "touch '${log.path}'");
      await executable('aplay', 'exit 0');
      var fallbackCalls = 0;
      final speech = LocalSpeech(
        piper: piper,
        linuxFallback: (_, _) {
          fallbackCalls++;
          return true;
        },
      );
      await config.writeAsString('{"phoneme_type":"pinyin"}');
      expect(await speech.read('Text', false), isTrue);
      await config.delete();
      expect(await speech.read('Text', false), isTrue);
      expect(log.existsSync(), isFalse);
      expect(fallbackCalls, 2);
    },
  );

  test(
    'Synthesis failure falls back and an unavailable fallback stays silent',
    () async {
      await executable('piper', 'cat > /dev/null\nexit 1');
      await executable('paplay', 'exit 0');
      final speech = LocalSpeech(piper: piper, linuxFallback: (_, _) => false);
      expect(await speech.read('Text', false), isFalse);
    },
  );

  test('Autodiscovers the voice in the Linux data directory', () async {
    final voiceDirectory = await Directory('${root.path}/share/lernraum/voices')
        .create(recursive: true);
    final defaultModel =
        '${voiceDirectory.path}/de_DE-thorsten_cc0-medium.onnx';
    await model.copy(defaultModel);
    await config.copy('$defaultModel.json');
    piper = PiperSpeech(
      environment: {'PATH': bin.path, 'XDG_DATA_HOME': '${root.path}/share'},
      temporaryRoot: work,
    );
    await executable('piper', '''
test "\$2" = '$defaultModel'
cat > /dev/null
printf 'RIFF1234WAVE00000000000000000000000000000000000' > "\$6"
''');
    await executable('aplay', 'exit 0');
    expect(await piper.read('Bundel', false), isTrue);
  });

  test('Stopping a pending request does not start the fallback', () async {
    await executable('piper', '''
cat > '${log.path}'
exec sleep 60
''');
    await executable('paplay', 'exit 0');
    var fallbackCalls = 0;
    final speech = LocalSpeech(
      piper: piper,
      linuxFallback: (_, _) {
        fallbackCalls++;
        return true;
      },
    );
    final pending = speech.read('Unterbrechbarer Text', false);
    await waitFor(log.existsSync);
    await speech.stop();
    expect(await pending, isFalse);
    expect(fallbackCalls, 0);
  });

  test('App-local Piper has priority, system-only skips synthesis', () async {
    final voices = await Directory('${root.path}/.local/share/lernraum/voices')
        .create(recursive: true);
    final installed = '${voices.path}/de_DE-thorsten_cc0-medium.onnx';
    await model.copy(installed);
    await config.copy('$installed.json');
    final engine = await Directory('${voices.path}/engine/bin')
        .create(recursive: true);
    await executable('installed', '''
cat > '${log.path}'
printf 'RIFF1234WAVE00000000000000000000000000000000000' > "\$6"
''');
    await File('${bin.path}/installed').rename('${engine.path}/piper');
    await executable('piper', 'exit 1');
    await executable('aplay', 'exit 0');
    piper = PiperSpeech(
      environment: {'PATH': bin.path, 'HOME': root.path},
      temporaryRoot: work,
    );
    expect(await piper.installed(), isTrue);
    String? spoken;
    final speech = LocalSpeech(
      piper: piper,
      linuxFallback: (text, slow) {
        spoken = text;
        return true;
      },
    );
    expect(await speech.read('3 + 5 = ?', false, preferPiper: false), isTrue);
    expect(spoken, '3 plus 5 ist gleich ?');
    expect(log.existsSync(), isFalse);
    expect(speech.usesPiper, isFalse);
    expect(await speech.read('3 + 5 = ?', false), isTrue);
    expect(await log.readAsString(), '3 plus 5 ist gleich ?\n');
    expect(speech.usesPiper, isTrue);
    await File('$installed.json').delete();
    expect(await piper.installed(), isFalse);
  });
}
