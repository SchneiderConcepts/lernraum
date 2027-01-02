import 'dart:async';
import 'dart:ui' show LocaleStringAttribute;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show AttributedString;

import '../infrastructure/local_speech.dart';
import '../model/messages.dart';
import '../model/profile_preferences.dart';
import 'learning_text.dart';

abstract final class SpeechText {
  static String get play =>
      Messages.text('SpeechText_play', channel: MessageChannel.help);
  static String get stop =>
      Messages.text('SpeechText_stop', channel: MessageChannel.help);
  static String get slow =>
      Messages.text('SpeechText_slow', channel: MessageChannel.help);
  static String get failed =>
      Messages.text('SpeechText_failed', channel: MessageChannel.help);
  static String get starting =>
      Messages.text('SpeechText_starting', channel: MessageChannel.help);
  static String get started =>
      Messages.text('SpeechText_started', channel: MessageChannel.help);
  static String get stopped =>
      Messages.text('SpeechText_stopped', channel: MessageChannel.help);
  static String get note =>
      Messages.text('SpeechText_note', channel: MessageChannel.help);
  static String get neural =>
      Messages.text('SpeechText_neural', channel: MessageChannel.help);
}

/// Only call sites that opt in may start automatically. Reading passages,
/// where hearing the text would change the task, remain manual.
class SpeechScope extends InheritedWidget {
  const SpeechScope({
    required this.preferences,
    required this.grade,
    required super.child,
    super.key,
  });

  final ProfilePreferences preferences;
  final int? grade;

  static SpeechScope? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SpeechScope>();

  @override
  bool updateShouldNotify(SpeechScope oldWidget) =>
      oldWidget.grade != grade ||
      oldWidget.preferences.focusSteps != preferences.focusSteps ||
      oldWidget.preferences.narration != preferences.narration ||
      oldWidget.preferences.preferPiper != preferences.preferPiper;
}

class VoicePreview extends StatefulWidget {
  const VoicePreview({
    super.key,
    required this.preferences,
    required this.onChanged,
  });
  final ProfilePreferences preferences;
  final ValueChanged<ProfilePreferences> onChanged;
  @override
  State<VoicePreview> createState() => _VoicePreviewState();
}

class _VoicePreviewState extends State<VoicePreview> {
  late final _installed = PiperSpeech().installed();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final preferences = widget.preferences;
    final sample = Messages.text(
      'SpeechText_sample',
      channel: MessageChannel.instruction,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (PiperSpeech.supported) ...[
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            key: const ValueKey('prefer-piper'),
            value: preferences.preferPiper,
            onChanged: (enabled) =>
                widget.onChanged(preferences.copyWith(preferPiper: enabled)),
            title: Text(Messages.text('SpeechText_usePiper')),
          ),
          // A multiline installation note can exceed the viewport at 200%
          // text scaling. Keep the switch and its focus target independent.
          if (preferences.preferPiper)
            FutureBuilder<bool>(
              future: _installed,
              builder: (_, status) => status.hasData
                  ? Text(
                      Messages.text(
                        status.data == true
                            ? 'SpeechText_useDetected'
                            : 'SpeechText_useMissing',
                      ),
                    )
                  : const SizedBox.shrink(),
            )
          else
            Text(Messages.text('SpeechText_systemVoice')),
          const SizedBox(height: 8),
        ],
        Semantics(
          header: true,
          child: Text(
            Messages.text('SpeechText_sampleTitle'),
            style: theme.textTheme.titleMedium,
          ),
        ),
        const SizedBox(height: 6),
        LearningText.instruction(sample),
        ReadAloud(sample, preferPiper: preferences.preferPiper),
      ],
    );
  }
}

class ReadAloud extends StatefulWidget {
  static Future<void> stopSession() async {
    _ReadAloudState._generation++;
    await _ReadAloudState._owner?._cancelSpeech();
  }

  const ReadAloud(
    this.passage, {
    super.key,
    this.onRead,
    this.speech,
    this.english = false,
    this.autoStart = false,
    this.compact = false,
    this.lesson = false,
    this.playLabel,
    this.autoKey,
    this.preferPiper,
  });
  final String passage;
  final VoidCallback? onRead;
  final LocalSpeech? speech;
  final bool autoStart, compact, lesson, english;
  final String? playLabel;
  final Object? autoKey;
  final bool? preferPiper;
  @override
  State<ReadAloud> createState() => _ReadAloudState();
}

enum _SpeechState { idle, starting, started, stopped, failed }

class _ReadAloudState extends State<ReadAloud> {
  static _ReadAloudState? _owner;
  static int _generation = 0;
  // Keep only authored text and attempt identifiers, and release them with
  // their route. ListView may discard and recreate an off-screen control.
  static final _played = Expando<Set<(Object?, String)>>();
  late final _speech = widget.speech ?? LocalSpeech(english: widget.english);
  bool _slow = false, _neural = false;
  bool _automatic = false, _preferPiper = true;
  bool _canAutoPlay = false, _current = false;
  _SpeechState _state = _SpeechState.idle;

  bool get _canStop =>
      _state == _SpeechState.starting || _state == _SpeechState.started;
  int _request = 0;
  late final AppLifecycleListener _listener;
  @override
  void initState() {
    super.initState();
    _listener = AppLifecycleListener(
      onInactive: _stop,
      onResume: () {
        // On Linux the first frame can precede the window gaining focus.
        // Retry only unplayed instructions, never an interrupted narration.
        if (mounted && widget.autoStart && _canAutoPlay) setState(() {});
      },
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scope = SpeechScope.of(context);
    final voice = widget.preferPiper ?? scope?.preferences.preferPiper ?? true;
    _current = ModalRoute.isCurrentOf(context) ?? true;
    _canAutoPlay =
        _current &&
        scope != null &&
        scope.preferences.narration.startsFor(scope.grade) &&
        !MediaQuery.accessibleNavigationOf(context);
    if (!_current || voice != _preferPiper || (_automatic && !_canAutoPlay)) {
      _reset();
    }
    _preferPiper = voice;
  }

  @override
  void didUpdateWidget(ReadAloud oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.passage != oldWidget.passage ||
        widget.autoKey != oldWidget.autoKey ||
        widget.preferPiper != oldWidget.preferPiper ||
        (!widget.autoStart && _automatic)) {
      _reset();
      _preferPiper =
          widget.preferPiper ??
          SpeechScope.of(context)?.preferences.preferPiper ??
          true;
    }
  }

  void _reset() {
    unawaited(_cancelSpeech());
    _state = _SpeechState.idle;
    _neural = false;
  }

  void _schedule() {
    if (!widget.autoStart ||
        !_canAutoPlay ||
        widget.passage.trim().isEmpty ||
        WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
      return;
    }
    final route = ModalRoute.of(context);
    if (route == null) return;
    final seen = _played[route] ??= {};
    if (!seen.add((widget.autoKey ?? widget.key, widget.passage))) return;
    if (seen.length > 128) seen.remove(seen.first);
    final request = _request;
    final generation = ++_generation;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted ||
          generation != _generation ||
          await _speech.linuxScreenReader()) {
        return;
      }
      if (!mounted ||
          generation != _generation ||
          request != _request ||
          !_canAutoPlay ||
          !route.isCurrent ||
          WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
        return;
      }
      unawaited(_play(automatic: true));
    });
  }

  Future<void> _cancelSpeech() async {
    _request++;
    if (_owner != this) return;
    _owner = null;
    await _speech.stop();
  }

  Future<void> _stop() async {
    if (!mounted) return;
    if (!_canStop) {
      _request++;
      return;
    }
    setState(() => _state = _SpeechState.stopped);
    await _cancelSpeech();
  }

  Future<void> _play({bool automatic = false}) async {
    if (!_current) return;
    _generation++;
    final previous = _owner;
    final stopped = previous?._stop();
    final request = ++_request;
    _owner = this;
    _automatic = automatic;
    setState(() => _state = _SpeechState.starting);
    if (stopped != null) await stopped;
    if (!mounted || request != _request || _owner != this) return;
    var finished = false;
    void onDone() {
      finished = true;
      if (mounted && request == _request && _state == _SpeechState.started) {
        _owner = null;
        setState(() => _state = _SpeechState.idle);
      }
    }

    final ok = await _speech.read(
      widget.passage,
      _slow,
      preferPiper: _preferPiper,
      onDone: onDone,
    );
    if (!mounted || request != _request) return;
    if (!ok || finished) _owner = null;
    if (ok) widget.onRead?.call();
    if (!ok && widget.compact) {
      final messenger = ScaffoldMessenger.maybeOf(context);
      messenger?.hideCurrentSnackBar();
      messenger?.showSnackBar(
        SnackBar(content: LearningText.selectedHelp(SpeechText.failed)),
      );
    }
    setState(() {
      _neural = ok && _speech.usesPiper;
      _state = !ok
          ? _SpeechState.failed
          : finished
          ? _SpeechState.idle
          : _SpeechState.started;
    });
  }

  String get _status => switch (_state) {
    _SpeechState.idle => _neural ? SpeechText.neural : SpeechText.note,
    _SpeechState.starting => SpeechText.starting,
    _SpeechState.started =>
      '${SpeechText.started} ${_neural ? SpeechText.neural : SpeechText.note}',
    _SpeechState.stopped => SpeechText.stopped,
    _SpeechState.failed => SpeechText.failed,
  };

  @override
  void dispose() {
    _listener.dispose();
    unawaited(_cancelSpeech());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _schedule();
    if (widget.lesson) {
      return Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          TextButton.icon(
            onPressed: _canStop ? _stop : _play,
            icon: Icon(
              _canStop ? Icons.stop_circle_outlined : Icons.volume_up_outlined,
            ),
            label: LearningText.selectedHelp(
              _canStop ? SpeechText.stop : widget.playLabel ?? SpeechText.play,
            ),
          ),
          if (_canStop || _slow)
            FilterChip(
              label: LearningText.selectedHelp(SpeechText.slow),
              selected: _slow,
              onSelected: (slow) async {
                setState(() => _slow = slow);
                if (_canStop) {
                  await _stop();
                  if (mounted) await _play();
                }
              },
            ),
          if (_state == _SpeechState.failed)
            Semantics(
              liveRegion: true,
              child: LearningText.selectedHelp(SpeechText.failed),
            ),
        ],
      );
    }
    if (widget.compact) {
      final action = _canStop ? SpeechText.stop : SpeechText.play;
      final tooltip = _canStop ? action : '$action · ${widget.passage}';
      return Tooltip(
        message: tooltip,
        excludeFromSemantics: true,
        child: IconButton(
          onPressed: _canStop ? _stop : _play,
          icon: Semantics(
            attributedLabel: AttributedString(
              tooltip,
              attributes: [
                LocaleStringAttribute(
                  locale: LearningText.language(Messages.help),
                  range: TextRange(start: 0, end: action.length),
                ),
                if (!_canStop && widget.passage.isNotEmpty)
                  LocaleStringAttribute(
                    locale: LearningText.language(
                      widget.english ? 'en_GB' : 'de_AT',
                    ),
                    range: TextRange(
                      start: tooltip.length - widget.passage.length,
                      end: tooltip.length,
                    ),
                  ),
              ],
            ),
            child: Icon(
              _canStop ? Icons.stop_circle_outlined : Icons.volume_up_outlined,
            ),
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            TextButton.icon(
              icon: const Icon(Icons.volume_up_outlined),
              label: LearningText.selectedHelp(SpeechText.play),
              onPressed: _state == _SpeechState.starting ? null : _play,
            ),
            IconButton(
              onPressed: _canStop ? _stop : null,
              tooltip: SpeechText.stop,
              icon: const Icon(Icons.stop_circle_outlined),
            ),
            FilterChip(
              label: LearningText.selectedHelp(SpeechText.slow),
              selected: _slow,
              onSelected: (value) => setState(() => _slow = value),
            ),
          ],
        ),
        Semantics(
          key: const ValueKey('speech-status'),
          liveRegion: _state != _SpeechState.idle,
          container: true,
          child: LearningText.selectedHelp(
            _status,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}
