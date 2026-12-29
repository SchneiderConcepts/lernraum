import 'dart:math';

import 'package:flutter/foundation.dart';

import '../model/learning_observation.dart';
import '../model/round_task.dart';
import '../model/answer_pattern.dart';

typedef RoundObservationWriter = Future<void> Function(LearningObservation);
typedef RoundCheckpointWriter = void Function(Map<String, dynamic>?);

enum RoundHelp { hint, visual, foundation, companion, storyUnderstanding }

enum RoundFeedback { incomplete, correct, tryAgain, notSaved }

final class RoundController extends ChangeNotifier {
  RoundController({
    required int preferredGrade,
    required this.kind,
    required List<Map<String, dynamic>> tasks,
    required this.onObservation,
    this.onCheckpoint,
    Map<String, dynamic>? initialCheckpoint,
    int? configuredRoundSize,
    String? interestId,
  }) : _roundSize = configuredRoundSize != null && configuredRoundSize > 0
           ? configuredRoundSize
           : kind.defaultSize {
    _interestId = interestId;
    _catalog = switch (kind) {
      RoundKind.math =>
        tasks
            .map<RoundTask>(
              (task) => task.containsKey('topic')
                  ? TopicRoundTask.fromMap(task)
                  : MathRoundTask.fromMap(task),
            )
            .toList(),
      RoundKind.reading => tasks.map(ReadingRoundTask.fromMap).toList(),
    };
    if (_catalog.any((task) => task.grade < 1 || task.grade > 4) ||
        _catalog.map((task) => task.id).toSet().length != _catalog.length) {
      throw const FormatException('Invalid or duplicate round tasks');
    }
    _grade = grades.contains(preferredGrade)
        ? preferredGrade
        : grades.firstOrNull ?? preferredGrade;
    _restore(initialCheckpoint);
  }

  final RoundKind kind;
  final RoundObservationWriter onObservation;
  final RoundCheckpointWriter? onCheckpoint;
  final int _roundSize;

  late final List<RoundTask> _catalog;
  late int _grade;
  int _round = 0;
  int _position = 0;
  int? _choice;
  int _incorrect = 0;
  String? _interestId;
  String? _pattern;
  String? get pattern => _pattern;
  String get attempt => _attemptId;
  late String _attemptId = _randomId();
  final Set<RoundHelp> _usedHelp = {};
  final Set<RoundHelp> _recordedHelp = {};
  final Set<RoundHelp> _visibleHelp = {};
  bool _busy = false;
  bool _disposed = false;
  bool _listening = false;
  void markListening() {
    if (task is ReadingRoundTask && !_busy && !_solved) {
      _listening = true;
      _publishCheckpoint();
      notifyListeners();
    }
  }

  bool _paused = false;
  bool _solved = false;
  RoundFeedback? _feedback;
  bool _helpSaveFailed = false;

  int get grade => _grade;
  int get round => _round;
  int get position => _position;
  int? get choice => _choice;
  String? get interestId => _interestId;
  bool get busy => _busy;
  bool get paused => _paused;
  bool get solved => _solved;
  int get incorrect => _incorrect;

  Future<void> openRetry(RoundHelp help) async {
    final current = task;
    if (current == null ||
        _busy ||
        _paused ||
        _solved ||
        (_incorrect < 1 && help != RoundHelp.hint)) {
      return;
    }
    await _recordHelp(current, help);
  }

  bool get offersFoundation => !_solved && !_paused && _incorrect >= 2;
  bool get helpSaveFailed => _helpSaveFailed;
  RoundFeedback? get feedback => _feedback;

  List<int> get grades =>
      _catalog.map((task) => task.grade).toSet().toList()..sort();
  List<RoundTask> get _gradeTasks =>
      _catalog.where((task) => task.grade == _grade).toList();
  List<RoundTask> get _roundTasks =>
      _gradeTasks.skip(_round * _roundSize).take(_roundSize).toList();
  int get numberOfRounds => (_gradeTasks.length + _roundSize - 1) ~/ _roundSize;
  MathTopic? roundTopic(int index) {
    final first = _gradeTasks.elementAtOrNull(index * _roundSize);
    return first is TopicRoundTask ? first.topic : null;
  }

  int get length => _roundTasks.length;
  bool get finished => length > 0 && _position >= length;
  RoundTask? get task => _roundTasks.elementAtOrNull(_position);
  Set<String> get themes => _gradeTasks
      .whereType<MathRoundTask>()
      .expand((task) => task.contexts.keys)
      .toSet();

  bool helpVisible(RoundHelp help) => _visibleHelp.contains(help);

  void selectGrade(int grade) {
    if (_busy || grade == _grade || !grades.contains(grade)) return;
    _grade = grade;
    _round = 0;
    _position = 0;
    _resetAttempt();
  }

  void selectRound(int round) {
    if (_busy || round == _round || round < 0 || round >= numberOfRounds) {
      return;
    }
    _round = round;
    _position = 0;
    _resetAttempt();
  }

  void nextRound() {
    if (_busy || !finished) return;
    _round = (_round + 1) % numberOfRounds;
    _position = 0;
    _resetAttempt();
  }

  void selectTheme(String? theme) {
    if (_busy || (theme != null && !themes.contains(theme))) return;
    _interestId = theme;
    _publishCheckpoint();
    notifyListeners();
  }

  void editAnswer() {
    if (_busy || _solved || _paused) return;
    if (_feedback == RoundFeedback.tryAgain ||
        _feedback == RoundFeedback.incomplete) {
      _feedback = null;
      _pattern = null;
      notifyListeners();
    }
  }

  void selectChoice(int? choice) {
    final current = task;
    if (_busy ||
        _paused ||
        _solved ||
        current is! ChoiceRoundTask ||
        choice == null ||
        choice < 0 ||
        choice >= current.choices.length) {
      return;
    }
    _choice = choice;
    if (_feedback != RoundFeedback.notSaved) _feedback = null;
    notifyListeners();
  }

  Future<void> setPaused(bool value) async {
    if (_busy || _paused == value) return;
    _paused = value;
    _publishCheckpoint();
    final current = task;
    if (value && current != null) {
      await _recordNavigation(current, 'pause');
    } else {
      notifyListeners();
    }
  }

  Future<void> next() async {
    final current = task;
    if (_busy || _paused || current == null) return;
    if (!_solved) {
      await _recordNavigation(current, 'skip');
      if (_disposed) return;
    }
    _position++;
    _resetAttempt();
  }

  Future<void> _recordNavigation(RoundTask current, String event) async {
    _busy = true;
    notifyListeners();
    try {
      await onObservation(_observation(current, correct: false, event: event));
    } catch (_) {
      // Navigation remains available when the adult storage cannot be written.
    } finally {
      _busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> toggleHelp(RoundHelp help) async {
    final current = task;
    if (_busy ||
        _paused ||
        current == null ||
        _solved ||
        help == RoundHelp.foundation ||
        help == RoundHelp.storyUnderstanding ||
        (help == RoundHelp.visual && current is! MathRoundTask)) {
      return;
    }
    if (_visibleHelp.remove(help)) {
      notifyListeners();
      return;
    }
    _visibleHelp.add(help);
    await _recordHelp(current, help);
  }

  Future<void> useCompanion() async {
    final current = task;
    if (_busy || current == null || _paused || _solved) return;
    await _recordHelp(current, RoundHelp.companion);
  }

  Future<void> useStoryUnderstanding() async {
    final current = task;
    if (_busy ||
        _paused ||
        _solved ||
        current is! MathRoundTask ||
        current.storyFor(_interestId) == null) {
      return;
    }
    await _recordHelp(current, RoundHelp.storyUnderstanding);
  }

  Future<void> useFoundation() async {
    final current = task;
    if (_busy || current == null || !offersFoundation) return;
    if (current is TopicRoundTask) _visibleHelp.add(RoundHelp.foundation);
    await _recordHelp(current, RoundHelp.foundation);
  }

  Future<void> _recordHelp(RoundTask current, RoundHelp help) async {
    _usedHelp.add(help);
    _helpSaveFailed = false;
    _publishCheckpoint();
    if (_recordedHelp.contains(help)) {
      notifyListeners();
      return;
    }
    _busy = true;
    notifyListeners();
    try {
      await onObservation(
        _observation(current, correct: false, help: help, event: 'help'),
      );
      if (_disposed) return;
      _recordedHelp.add(help);
      _publishCheckpoint();
    } catch (_) {
      if (_disposed) return;
      _helpSaveFailed = true;
    } finally {
      _busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> submit({String numberAnswer = ''}) async {
    final current = task;
    if (_busy || _paused || _solved || current == null) return;
    final correct = switch (current) {
      MathRoundTask() => current.matches(numberAnswer),
      ChoiceRoundTask() => current.matches(_choice),
      _ => null,
    };
    if (correct == null) {
      _feedback = RoundFeedback.incomplete;
      notifyListeners();
      return;
    }
    _publishCheckpoint();
    _busy = true;
    notifyListeners();
    try {
      final pattern = !correct && current is MathRoundTask
          ? AnswerPattern.arithmetic(current, numberAnswer)
          : null;
      await onObservation(
        _observation(current, correct: correct, errorPattern: pattern),
      );
      if (!_disposed) _pattern = pattern;
      if (_disposed) return;
      _solved = correct;
      if (correct) _publishCheckpoint();
      if (!correct) _incorrect++;
      _feedback = correct ? RoundFeedback.correct : RoundFeedback.tryAgain;
    } catch (_) {
      if (_disposed) return;
      _feedback = RoundFeedback.notSaved;
    } finally {
      _busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  LearningObservation _observation(
    RoundTask task, {
    required bool correct,
    RoundHelp? help,
    String? errorPattern,
    String event = 'answer',
  }) => LearningObservation(
    subject: kind.subject,
    taskId: task.id,
    competency: _listening
        ? 'language.listening.comprehension'
        : task.competency,
    correct: correct,
    supported: _usedHelp.isNotEmpty,
    mode: 'practice',
    event: event,
    errorPattern: errorPattern,
    helpKind:
        help?.name ?? (_usedHelp.length == 1 ? _usedHelp.single.name : null),
    representation: _listening
        ? 'spokenText'
        : task is TopicRoundTask
        ? task.representation
        : task is ReadingRoundTask
        ? 'text'
        : task is MathRoundTask && task.contexts.containsKey(_interestId)
        ? 'story'
        : _usedHelp.contains(RoundHelp.visual)
        ? 'visual'
        : 'symbolic',
    day: DateTime.now().toIso8601String().substring(0, 10),
    attemptId: _attemptId,
  );

  void _resetAttempt() {
    _pattern = null;
    _choice = null;
    _listening = false;
    _incorrect = 0;
    _solved = false;
    _feedback = null;
    _helpSaveFailed = false;
    _attemptId = _randomId();
    _usedHelp.clear();
    _recordedHelp.clear();
    _visibleHelp.clear();
    _publishCheckpoint();
    notifyListeners();
  }

  void _publishCheckpoint() {
    if (!solved && !finished) {
      onCheckpoint?.call(checkpoint);
      return;
    }
    final tasks = _gradeTasks;
    final index =
        (_round * _roundSize + _position + (solved ? 1 : 0)) % tasks.length;
    onCheckpoint?.call({
      'version': 1,
      'grade': _grade,
      'round': index ~/ _roundSize,
      'position': index % _roundSize,
      'taskId': tasks[index].id,
      if (_interestId != null) 'interestId': _interestId,
    });
  }

  Map<String, dynamic> get checkpoint => {
    'version': 1,
    'grade': _grade,
    'round': _round,
    'position': _position,
    'listening': _listening,
    'taskId': task?.id,
    'attemptId': _attemptId,
    'usedHelp': _usedHelp.map((help) => help.name).toList(),
    'recordedHelp': _recordedHelp.map((help) => help.name).toList(),
    if (_interestId != null) 'interestId': _interestId,
  };

  void _restore(Map<String, dynamic>? stored) {
    if (stored == null || stored['version'] != 1) return;
    final grade = stored['grade'];
    if (grade is! int || !grades.contains(grade)) return;
    _grade = grade;
    final round = stored['round'];
    if (round is int && round >= 0 && round < numberOfRounds) _round = round;
    final position = stored['position'];
    if (position is! int || position < 0 || position > length) return;
    _position = position;
    final source = stored['taskId'];
    if (source != task?.id) {
      _position = 0;
      return;
    }
    _listening = task is ReadingRoundTask && stored['listening'] == true;
    final theme = stored['interestId'];
    if (theme is String && themes.contains(theme)) _interestId = theme;
    final attemptId = stored['attemptId'];
    if (attemptId is String && RegExp(r'^[a-f0-9]{32}$').hasMatch(attemptId)) {
      _attemptId = attemptId;
    }
    for (final help in RoundHelp.values) {
      if (kind == RoundKind.reading && help == RoundHelp.visual) continue;
      if (stored['usedHelp'] case final List<Object?> used
          when used.contains(help.name)) {
        _usedHelp.add(help);
        if (task is TopicRoundTask && help == RoundHelp.foundation) {
          _visibleHelp.add(help);
        }
        if (stored['recordedHelp'] case final List<Object?> recorded
            when recorded.contains(help.name)) {
          _recordedHelp.add(help);
        }
      }
    }
  }

  static String _randomId() {
    final random = Random.secure();
    return List.generate(
      16,
      (_) => random.nextInt(256),
    ).map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
