import 'package:flutter/foundation.dart';

import '../model/curriculum.dart';
import '../model/learning_path.dart';
import '../model/learning_progress.dart';
import '../model/learning_observation.dart';
import 'path_exercise_controller.dart';

enum CurriculumFeedback { incomplete, retry, correct, writeFailed }

class CurriculumController extends ChangeNotifier {
  CurriculumController(
    this.catalog,
    int profileGrade, {
    required this.onObservation,
    this.onCheckpoint,
    this.paths = const {},
    this.links = PathLinks.empty,
    this.suggest,
    this.routing,
    this.difficultiesBeforeOffer = 2,
    CurriculumGoal? startGoal,
    int startIndex = 0,
    Map<String, dynamic>? checkpoint,
  }) : _grade = catalog.grades.contains(profileGrade)
           ? profileGrade
           : catalog.grades.first {
    if (startGoal != null && catalog.goals.contains(startGoal)) {
      _grade = startGoal.grade;
      _goal = startGoal;
      if (startIndex >= 0 && startIndex < startGoal.tasks.length) {
        _index = startIndex;
      }
    } else {
      _restore(checkpoint);
    }
  }

  final CurriculumCatalog catalog;
  final Future<void> Function(LearningObservation) onObservation;
  final ValueChanged<Map<String, dynamic>>? onCheckpoint;
  final Map<String, LearningPath> paths;
  final PathLinks links;
  final PracticePrompt? Function(Iterable<String>)? suggest;
  final FoundationRouting? routing;
  final int difficultiesBeforeOffer;
  int _errors = 0;
  bool _usedRoute = false;
  bool _usedBridge = false, _usedCompanion = false;

  void useCompanion() {
    if (_busy || solved || task == null || _usedCompanion) return;
    _supported = _usedCompanion = true;
    _save();
  }

  final _visited = <GuidedRoute>{};
  final _checks = <String, PathExerciseController>{};
  bool _missedStep = false;
  bool _listening = false;
  bool get listening => _listening;
  void hearReading() {
    if (_busy || solved || _disposed || _listening || goal?.reading != true)
      return;
    _listening = true;
    _save();
  }

  bool _routeSaveFailed = false;
  bool get routeSaveFailed => _routeSaveFailed;

  LearningPath? get path => paths[_goal?.id];
  bool get needsStep => _missedStep || _errors >= difficultiesBeforeOffer;
  bool get usedRoute => _usedRoute;
  bool get readyForTransfer =>
      solved ||
      (task?.closed == false && _checked.length == task!.steps.length);
  PathSuggestion? get suggestion {
    final goals = catalog.goals.where(
      (g) => g.grade == grade && paths.containsKey(g.id),
    );
    return PathSuggestion.from(
      suggest?.call(goals.map((g) => g.competency)),
      goals,
      paths,
    );
  }

  SubjectBridge? get bridge => links.bridge(goal?.id ?? '');
  GuidedRoute? get bridgeRoute {
    final target = bridge?.target;
    return target == null ? null : target.source.routes[target.index];
  }

  PathTarget? get _prior => links.previous(_goal?.id ?? '', _index);
  LearningPath? get foundation => _prior?.source;
  GuidedRoute? get foundationRoute => foundation?.routes[_prior!.index];
  GuidedRoute? get starterRoute {
    final current = path;
    if (current == null) return null;
    final index = links.starter(current.goal.id, _index);
    return index == null ? null : current.routes[index];
  }

  /// Only promote examples explicitly linked to this task. Other subtopics
  /// of a broad curriculum goal remain available for voluntary exploration.
  List<GuidedRoute> get routes {
    final current = path;
    if (current == null) return const [];
    final primary = current.routes[links.primary(current.goal.id, _index)];
    final earlier = foundation;
    final starter = starterRoute;
    final prior = foundationRoute;
    final reinforce =
        earlier != null &&
        (routing?.prioritize([earlier.goal.competency]).isNotEmpty ?? true);
    final related = <GuidedRoute>{
      if (needsStep && starter != null) starter,
      if (needsStep && reinforce && prior != null) prior,
      primary,
      if (starter != null) starter,
      if (reinforce && prior != null) prior,
    };
    return <GuidedRoute>{
      // Looking at an example alone is not evidence of difficulty.
      if (!needsStep) primary,
      ...related.where((r) => !_visited.contains(r)),
      ...related.where(_visited.contains),
      if (prior != null) prior,
      ...current.routes,
    }.toList();
  }

  bool isFoundation(GuidedRoute route) =>
      route == foundationRoute || route == starterRoute;
  bool visited(GuidedRoute route) => _visited.contains(route);
  void restartTask() {
    if (!_busy && task != null) _resetTask();
  }

  Future<PathExerciseController?> openRoute(GuidedRoute route) async {
    if (_busy || _disposed || (!routes.contains(route) && route != bridgeRoute))
      return null;
    final first = !_usedRoute && !solved && task!.closed;
    if (!solved) {
      _usedRoute = _supported = true;
      if (route == bridgeRoute) _usedBridge = true;
    }
    _visited.add(route);
    if (first) {
      _busy = true;
      _save();
      try {
        await onObservation(
          LearningObservation(
            subject: catalog.subject.observationSubject,
            taskId: goal!.taskId(_index),
            competency: goal!.competency,
            mode: 'practice',
            correct: false,
            supported: true,
            event: 'help',
            helpKind: _usedBridge ? 'bridge' : 'foundation',
            attemptId: _attempt,
          ),
        );
      } catch (_) {
        if (!_disposed) _routeSaveFailed = true;
      } finally {
        _busy = false;
      }
    }
    if (_disposed) return null;
    _save();
    return PathExerciseController(
      source: route == bridgeRoute
          ? bridge?.target.source
          : route == foundationRoute
          ? foundation
          : path,
      linkPrompt: route == bridgeRoute ? bridge?.prompt : null,
      question: route.question,
      route: route,
      onChecked: (correct) {
        if (_disposed) return;
        _missedStep = !correct;
        notifyListeners();
      },
    );
  }

  PathExerciseController? get transfer {
    final current = path;
    if (current == null || !readyForTransfer || _disposed) return null;
    final application = current.applications[_index];
    return _checks.putIfAbsent(
      application.id,
      () => PathExerciseController(
        source: current,
        question: application.transfer,
        reflection: application.reflection,
        reason: application.reason,
        record: (correct, attempt, pattern, heard) => onObservation(
          LearningObservation(
            subject: catalog.subject.observationSubject,
            taskId: application.id,
            competency: heard
                ? 'language.listening.comprehension'
                : current.goal.competency,
            mode: 'assessment',
            correct: correct,
            supported: false,
            errorPattern: pattern,
            transfer: true,
            representation: heard ? 'spokenText' : 'text',
            attemptId: attempt,
          ),
        ),
        onChecked: (correct) {
          if (_disposed) return;
          _missedStep = !correct;
          notifyListeners();
        },
      ),
    );
  }

  int _grade;
  CurriculumGoal? _goal;
  int _index = 0;
  String _input = '';
  final _order = <String>[];
  final _checked = <int>{};
  var _attempt = LearningObservation.newAttempt();
  bool _hintOpen = false, _supported = false, _busy = false, _disposed = false;
  CurriculumFeedback? _feedback;

  String get attempt => _attempt;
  int get grade => _grade;
  CurriculumGoal? get goal => _goal;
  CurriculumTask? get task => _goal?.tasks[_index];
  int get index => _index;
  String get input => _input;
  List<String> get order => List.unmodifiable(_order);
  List<String> get orderTiles => task!.shuffledOrder(_attempt);
  bool checked(int index) => _checked.contains(index);
  bool get hintOpen => _hintOpen;
  bool get busy => _busy;
  bool get solved => _feedback == CurriculumFeedback.correct;
  CurriculumFeedback? get feedback => _feedback;

  void selectGrade(int grade) {
    if (_busy || grade == _grade || !catalog.grades.contains(grade)) return;
    _grade = grade;
    _goal = null;
    _index = 0;
    _resetTask();
  }

  void selectGoal(CurriculumGoal goal) {
    if (_busy || goal == _goal || goal.grade != _grade) return;
    _goal = goal;
    _index = 0;
    _resetTask();
  }

  void selectTask(int index) {
    if (_busy ||
        _goal == null ||
        index == _index ||
        index < 0 ||
        index >= _goal!.tasks.length) {
      return;
    }
    _index = index;
    _resetTask();
  }

  void setInput(String value) {
    if (_busy || solved || value == _input) return;
    switch (task?.kind) {
      case CurriculumTaskKind.number
          when CurriculumTask.validNumberDraft(value):
      case CurriculumTaskKind.choice when task!.options.contains(value):
        _input = value;
        _feedback = null;
        _save();
      default:
        return;
    }
  }

  void toggleTile(String label) {
    if (_busy ||
        solved ||
        task?.kind != CurriculumTaskKind.order ||
        !task!.sequence.contains(label))
      return;
    if (!_order.remove(label)) _order.add(label);
    _feedback = null;
    _save();
  }

  void setChecked(int index, bool value) {
    if (task?.closed != false || index < 0 || index >= task!.steps.length)
      return;
    if (value) {
      _checked.add(index);
    } else {
      _checked.remove(index);
    }
    _save();
  }

  void toggleHint() {
    if (_busy || solved || task == null) return;
    _hintOpen = !_hintOpen;
    _supported = _supported || _hintOpen;
    _save();
  }

  Future<void> submit() async {
    final current = task;
    final goal = _goal;
    if (_busy || solved || current == null || goal == null || !current.closed)
      return;
    final correct = current.matches(_input, _order);
    if (correct == null) {
      _feedback = CurriculumFeedback.incomplete;
      notifyListeners();
      return;
    }
    _busy = true;
    notifyListeners();
    try {
      await onObservation(
        LearningObservation(
          subject: catalog.subject.observationSubject,
          taskId: goal.taskId(_index),
          competency: _listening
              ? 'language.listening.comprehension'
              : goal.competency,
          mode: 'practice',
          correct: correct,
          supported: _supported,
          helpKind: _usedBridge
              ? 'bridge'
              : _usedRoute
              ? 'foundation'
              : _usedCompanion
              ? 'companion'
              : _supported
              ? 'hint'
              : null,
          representation: _listening ? 'spokenText' : current.representation,
          errorPattern: current.pattern(_input, _order),
          attemptId: _attempt,
        ),
      );
      if (_disposed) return;
      if (!correct) _errors++;
      _feedback = correct
          ? CurriculumFeedback.correct
          : CurriculumFeedback.retry;
    } catch (_) {
      if (!_disposed) _feedback = CurriculumFeedback.writeFailed;
    } finally {
      _busy = false;
      if (!_disposed) _save();
    }
  }

  void _resetTask() {
    _listening = false;
    _errors = 0;
    _routeSaveFailed = false;
    _missedStep = false;
    _usedRoute = _usedBridge = _usedCompanion = false;
    _visited.clear();
    _input = '';
    _order.clear();
    _checked.clear();
    _attempt = LearningObservation.newAttempt();
    _hintOpen = false;
    _supported = false;
    _feedback = null;
    _save();
  }

  void _save() {
    final current = task;
    onCheckpoint?.call({
      'version': 2,
      'grade': _grade,
      'goal': _goal?.id,
      'task': _index,
      if (current != null && current.closed) ...{
        if (current.kind == CurriculumTaskKind.number) 'input': _input,
        if (current.kind == CurriculumTaskKind.choice && _input.isNotEmpty)
          'choice': current.options.indexOf(_input),
        if (current.kind == CurriculumTaskKind.order)
          'order': _order.map(current.sequence.indexOf).toList(),
        'attempt': _attempt,
        'solved': solved,
      },
      'checked': _checked.toList(),
      'help': _supported,
      if (_listening) 'listening': true,
      if (_usedRoute) 'route': true,
      if (_usedCompanion) 'companion': true,
      if (_usedBridge) 'bridge': true,
    });
    notifyListeners();
  }

  void _restore(Map<String, dynamic>? stored) {
    if (stored == null) return;
    final version = stored['version'];
    if (version != 1 && version != 2) return;
    if (stored['grade'] case final int grade
        when catalog.grades.contains(grade)) {
      _grade = grade;
    }
    final goal = catalog.goals
        .where((goal) => goal.id == stored['goal'] && goal.grade == _grade)
        .firstOrNull;
    if (goal == null) return;
    _goal = goal;
    if (stored['task'] case final int index
        when index >= 0 && index < goal.tasks.length) {
      _index = index;
    }
    final current = task!;
    switch (current.kind) {
      case CurriculumTaskKind.number:
        if (stored['input'] case final String value
            when CurriculumTask.validNumberDraft(value)) {
          _input = value;
        }
      case CurriculumTaskKind.choice:
        if (version == 1) {
          if (stored['input'] case final String label
              when current.options.contains(label)) {
            _input = label;
          }
        } else if (stored['choice'] case final int index
            when index >= 0 && index < current.options.length) {
          _input = current.options[index];
        }
      case CurriculumTaskKind.order:
        if (stored['order'] case final List source) {
          final labels = version == 1
              ? source.whereType<String>().where(current.sequence.contains)
              : source
                    .whereType<int>()
                    .where(
                      (index) => index >= 0 && index < current.sequence.length,
                    )
                    .map((index) => current.sequence[index]);
          _order.addAll(labels.toSet());
        }
      case CurriculumTaskKind.work:
      case CurriculumTaskKind.writing:
        break;
    }
    if (stored['checked'] case final List source when !current.closed) {
      _checked.addAll(
        source.whereType<int>().where(
          (index) => index >= 0 && index < current.steps.length,
        ),
      );
    }
    if (stored['attempt'] case final String attempt
        when RegExp(r'^[a-zA-Z0-9_-]{24}$').hasMatch(attempt)) {
      _attempt = attempt;
    }
    _listening = goal.reading && stored['listening'] == true;
    _usedRoute = stored['route'] == true;
    _usedBridge = _usedRoute && stored['bridge'] == true;
    _usedCompanion = stored['companion'] == true;
    _supported = _usedRoute || _usedCompanion || stored['help'] == true;
    if (stored['solved'] == true && current.matches(_input, _order) == true) {
      _feedback = CurriculumFeedback.correct;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    for (final check in _checks.values) {
      check.dispose();
    }
    super.dispose();
  }
}
