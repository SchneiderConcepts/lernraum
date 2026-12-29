import 'package:flutter/foundation.dart';

import '../model/language_task.dart';
import '../model/learning_progress.dart';
import '../model/learning_observation.dart';
import '../model/number_board.dart';
import '../model/number_task.dart';
import '../model/token_order.dart';
import '../model/workshop_task.dart';

typedef RecordLearning = Future<void> Function(LearningObservation);

enum NumberRepresentation { boxes, field, line, placeTable, symbolic, dienes }

enum WorkshopFeedback { incomplete, correct, incorrect, notSaved }

final class WorkshopController extends ChangeNotifier {
  WorkshopController({
    required int grade,
    required this.kind,
    required List<Map<String, dynamic>> tasks,
    required this.onObservation,
    this.relations = const [],
    this.routing,
    this.onActivity,
    this.onExplored,
    Map<String, dynamic>? checkpoint,
    this.difficultiesBeforeOffer = 2,
    WorkshopMode initialMode = WorkshopMode.exploration,
  }) : _mode = initialMode {
    _catalog = switch (kind) {
      WorkshopKind.number => tasks.map(NumberTask.fromMap).toList(),
      WorkshopKind.language => tasks.map(LanguageTask.fromMap).toList(),
    };
    final options = scopes;
    final preferred = kind == WorkshopKind.number
        ? NumberBoard.gradeRanges[grade]
        : grade;
    _scope = options.contains(preferred)
        ? preferred!
        : options.firstOrNull ?? 1;
    _selectCurrentTask();
    if (checkpoint != null) _restore(checkpoint);
  }

  static const _historyLimit = 40;

  final WorkshopKind kind;
  final RecordLearning onObservation;
  final RecordLearning? onActivity;
  // A local milestone only. Free play never writes an assessment event.
  final VoidCallback? onExplored;
  bool _explored = false;
  void _milestone() {
    if (scored || _explored || onExplored == null) return;
    _explored = true;
    onExplored!();
  }

  final FoundationRouting? routing;
  String? _helpKind;
  String get attempt => _attemptId;
  String _attemptId = LearningObservation.newAttempt();
  final _redoBoards = <NumberBoard>[];
  final _redoOrders = <List<String>>[];
  bool get canRedo => _redoBoards.isNotEmpty || _redoOrders.isNotEmpty;
  bool _listening = false;
  void markListening() {
    if (canEdit && languageTask != null) {
      _listening = true;
      notifyListeners();
    }
  }

  String draftAnswer = '';
  Map<String, dynamic>? get continuation {
    if ((solved || feedback == WorkshopFeedback.correct) &&
        tasks.length > 1 &&
        !returning) {
      final available = tasks;
      return {
        'version': 1,
        'task':
            available[(available.indexOf(_task!) + 1) % available.length].id,
        'mode': mode.name,
      };
    }
    return checkpoint;
  }

  Map<String, dynamic>? get checkpoint => solved || _task == null
      ? null
      : {
          'version': 1,
          'task': _task!.id,
          'mode': mode.name,
          'view': representation.name,
          'attemptId': _attemptId,
          if (_explored) 'explored': true,
          'tokens': tokens,
          'answer': draftAnswer,
          'counts': board.counts,
          'automatic': automatic,
          'help': _helpKind,
          'listening': _listening,
          if (returning) 'return': _returnTask!.id,
          if (returning) 'returnMode': _returnMode!.name,
        };
  void _restore(Map<String, dynamic> saved) {
    final item = _catalog.where((e) => e.id == saved['task']).firstOrNull;
    final savedMode = WorkshopMode.values
        .where((e) => e.name == saved['mode'])
        .firstOrNull;
    if (saved['version'] != 1 ||
        item == null ||
        savedMode == null ||
        item.transfer && savedMode != WorkshopMode.assessment) {
      return;
    }
    _mode = savedMode;
    _scope = _taskScope(item);
    _selectCurrentTask(preferred: item.id);
    final back = _catalog.where((e) => e.id == saved['return']).firstOrNull;
    final backMode = WorkshopMode.values
        .where((e) => e.name == saved['returnMode'])
        .firstOrNull;
    if (back != null && backMode != null) {
      _returnTask = back;
      _returnMode = backMode;
    }
    _explored = saved['explored'] == true;
    if (saved['attemptId'] case final String id) {
      if (RegExp(r'^[A-Za-z0-9_-]{24}$').hasMatch(id)) _attemptId = id;
    }
    if (saved['answer'] case final String value) {
      if (RegExp(r'^\d{0,7}$').hasMatch(value)) draftAnswer = value;
    }
    _representation =
        numberRepresentations
            .where((v) => v.name == saved['view'])
            .firstOrNull ??
        _representation;
    _listening = saved['listening'] == true;
    _automatic = saved['automatic'] == true;
    if (saved['help'] case final String help) {
      if (scored &&
          const {
            'hint',
            'example',
            'bridge',
            'foundation',
            'companion',
          }.contains(help)) {
        _helpKind = help;
        _supported = true;
      }
    }
    if (saved['tokens'] case final List tokens) {
      final valid = languageTask?.tiles.map((e) => e.id).toSet();
      if (valid != null &&
          tokens.length <= valid.length &&
          tokens.toSet().length == tokens.length &&
          tokens.every(valid.contains)) {
        _tokens = tokens.cast<String>();
      }
    }
    if (canEditNumber && saved['counts'] is List) {
      final restored = NumberBoard.restore(
        saved['counts'] as List,
        maximum: scope,
      );
      if (restored != null &&
          (numberTask?.usesManualGrouping != true ||
              !scored ||
              restored.total == board.total)) {
        _board = restored;
      }
    }
  }

  LearningObservation _event(String type, {bool correct = false}) =>
      LearningObservation(
        subject: kind.observationSubject,
        taskId: _task!.id,
        competency: _listening && languageTask?.activity == 'reading'
            ? 'language.listening.comprehension'
            : _task!.competency,
        correct: correct,
        supported: _supported,
        mode: mode.name,
        event: type,
        helpKind: _helpKind,
        attemptId: _attemptId,
        transfer: _task!.transfer,
        day: LearningObservation.today(),
        representation: _listening
            ? 'spokenText'
            : languageTask?.activity ??
                  (numberRepresentations.isEmpty
                      ? 'symbolic'
                      : representation.name),
      );
  void _activity(String type) {
    if (!scored || solved || _task == null) return;
    final id = _attemptId;
    onActivity?.call(_event(type)).catchError((Object _) {
      if (!_disposed && id == _attemptId) {
        _feedback = WorkshopFeedback.notSaved;
        notifyListeners();
      }
    });
  }

  void useHelp(String kind) {
    if (!scored || !canEdit) return;
    _helpKind = kind;
    _supported = true;
    _activity('help');
    notifyListeners();
  }

  void skip() {
    if (!canEdit || !scored || tasks.length < 2) return;
    _activity('skip');
    _selectCurrentTask(
      preferred: tasks[(tasks.indexOf(_task!) + 1) % tasks.length].id,
    );
    notifyListeners();
  }

  final List<Map<String, dynamic>> relations;
  final int difficultiesBeforeOffer;
  late final List<WorkshopTask> _catalog;
  late int _scope;
  WorkshopMode _mode;
  WorkshopTask? _task;
  NumberBoard _board = NumberBoard.canonical(0);
  final Map<int, NumberBoard> _freeBoards = {};
  final List<NumberBoard> _boards = [];
  List<String> _tokens = const [];
  final List<List<String>> _orders = [];
  NumberRepresentation _representation = NumberRepresentation.boxes;
  WorkshopTask? _returnTask;
  WorkshopMode? _returnMode;
  var _hintStage = 0;
  var _incorrect = 0;
  var _automatic = false;
  var _busy = false;
  var _paused = false;
  var _solved = false;
  var _supported = false;
  var _disposed = false;
  WorkshopFeedback? _feedback;

  int get scope => _scope;
  WorkshopMode get mode => _mode;
  WorkshopTask? get task => _task;
  NumberTask? get numberTask =>
      _task is NumberTask ? _task! as NumberTask : null;
  LanguageTask? get languageTask =>
      _task is LanguageTask ? _task! as LanguageTask : null;
  NumberBoard get board => _board;
  List<String> get tokens => List.unmodifiable(_tokens);
  NumberRepresentation get representation => _representation;
  List<NumberRepresentation> get numberRepresentations {
    final available = _scope <= 1000
        ? NumberRepresentation.values
        : NumberRepresentation.values
              .where((view) => view != NumberRepresentation.dienes)
              .toList();
    if (!scored || solved) return available;
    return switch (numberTask?.operation) {
      NumberActivity.quantity => const [NumberRepresentation.field],
      _ when numberTask?.usesVisibleMaterial == false => const [],
      NumberActivity.bundle ||
      NumberActivity.unbundle => const [NumberRepresentation.boxes],
      _ => available,
    };
  }

  bool get busy => _busy;
  bool get paused => _paused;
  bool get solved => _solved;
  bool get automatic => _automatic;
  bool get canUndo => _boards.isNotEmpty || _orders.isNotEmpty;
  bool get scored => _mode != WorkshopMode.exploration;
  bool get canCheck => scored || kind == WorkshopKind.language;
  bool get canEdit => !_busy && !_solved && !_paused;
  bool get canEditNumber =>
      canEdit && (!scored || numberTask?.editsBoard == true);
  bool get returning => _returnTask != null;
  int get incorrect => _incorrect;
  int get hintStage => _hintStage;
  WorkshopFeedback? get feedback => _feedback;

  List<int> get scopes => _catalog.map(_taskScope).toSet().toList()..sort();

  List<WorkshopTask> get tasks {
    final items = _catalog
        .where(
          (task) =>
              _taskScope(task) == _scope &&
              (_mode == WorkshopMode.assessment || !task.transfer),
        )
        .toList();
    if (kind != WorkshopKind.language) return items;
    final groups = <String, List<WorkshopTask>>{};
    for (final item in items) {
      (groups[item.activity] ??= []).add(item);
    }
    final ordered = <WorkshopTask>[];
    for (int i = 0; ordered.length < items.length; i++) {
      for (final group in groups.values) {
        if (i < group.length) ordered.add(group[i]);
      }
    }
    return ordered;
  }

  static int _taskScope(WorkshopTask task) => switch (task) {
    NumberTask(:final range) => range,
    LanguageTask(:final grade) => grade,
    _ => throw ArgumentError('Unsupported workshop task'),
  };

  void selectMode(WorkshopMode next) {
    if (_busy || next == _mode) return;
    _mode = next;
    _selectCurrentTask(preferred: _task?.id);
    notifyListeners();
  }

  void selectScope(int next) {
    if (_busy || next == _scope || !scopes.contains(next)) return;
    final current = _task;
    _scope = next;
    _selectCurrentTask(preferred: current?.id);
    notifyListeners();
  }

  void selectTask(String id) {
    if (_busy || _task?.id == id || !tasks.any((task) => task.id == id)) return;
    _selectCurrentTask(preferred: id);
    notifyListeners();
  }

  void nextTask() {
    final available = tasks;
    if (_busy || available.length < 2 || _task == null) return;
    if (!solved && scored) {
      skip();
      return;
    }
    selectTask(
      available[(available.indexOf(_task!) + 1) % available.length].id,
    );
  }

  void editAnswer() {
    if (!canEdit) return;
    if (_feedback == WorkshopFeedback.incorrect ||
        _feedback == WorkshopFeedback.incomplete) {
      _feedback = null;
      notifyListeners();
    }
  }

  void retry() {
    if (_busy) return;
    _selectCurrentTask(preferred: _task?.id);
    notifyListeners();
  }

  void setPaused(bool value) {
    if (_busy || _paused == value) return;
    if (value) _activity("pause");
    _paused = value;
    notifyListeners();
  }

  void setRepresentation(NumberRepresentation value) {
    if (_busy ||
        _representation == value ||
        !numberRepresentations.contains(value)) {
      return;
    }
    _representation = value;
    notifyListeners();
  }

  void setAutomatic(bool value) {
    if (_busy ||
        (scored && numberTask?.usesManualGrouping == true) ||
        _automatic == value) {
      return;
    }
    _automatic = value;
    notifyListeners();
  }

  void moveUnits(NumberMove move, {int level = 0}) {
    if (!canEditNumber) return;
    final next = _board.moved(
      move,
      maximum: _scope,
      level: level,
      automatic:
          _automatic && (!scored || numberTask?.usesManualGrouping != true),
    );
    if (next == null) return;
    _redoBoards.clear();
    _remember(_boards, _board);
    if (!scored &&
        (move == NumberMove.bundle ||
            (_automatic &&
                move == NumberMove.add &&
                next.total % NumberBoard.base == 0)))
      _milestone();
    _board = next;
    _afterEdit();
  }

  void editTokens(TokenMove move, [String? token]) {
    final language = languageTask;
    if (!canEdit || language == null) return;
    final next = moveToken(
      _tokens,
      move,
      token,
      language.tiles.map((tile) => tile.id).toSet(),
    );
    if (identical(next, _tokens)) return;
    _redoOrders.clear();
    _remember(_orders, _tokens);
    _tokens = next;
    _afterEdit();
  }

  void undo() {
    if (!canEdit || !canUndo) return;
    if (_boards.isNotEmpty) {
      _redoBoards.add(_board);
      _board = _boards.removeLast();
    }
    if (_orders.isNotEmpty) {
      _redoOrders.add(_tokens);
      _tokens = _orders.removeLast();
    }
    _afterEdit();
  }

  void redo() {
    if (!canEdit || !canRedo) return;
    if (_redoOrders.isNotEmpty) {
      _orders.add(_tokens);
      _tokens = _redoOrders.removeLast();
    }
    if (_redoBoards.isNotEmpty) {
      _boards.add(_board);
      _board = _redoBoards.removeLast();
    }
    _afterEdit();
  }

  void _afterEdit() {
    if (!scored && kind == WorkshopKind.number) _freeBoards[_scope] = _board;
    if (_feedback != WorkshopFeedback.notSaved) _feedback = null;
    notifyListeners();
  }

  static void _remember<T>(List<T> past, T value) {
    if (past.length == _historyLimit) past.removeAt(0);
    past.add(value);
  }

  void guidance(int stage) {
    if (!canEdit || stage < 0 || stage > 2 || _hintStage == stage) return;
    _hintStage = stage;
    if (scored && stage > 0) {
      useHelp(stage == 1 ? 'hint' : 'example');
      return;
    }
    notifyListeners();
  }

  WorkshopTask? get foundationOffer {
    final current = _task;
    if (current == null ||
        !scored ||
        _solved ||
        returning ||
        _incorrect < difficultiesBeforeOffer) {
      return null;
    }
    final prerequisites = relations
        .where(
          (relation) =>
              relation['from'] == current.competency &&
              relation['type'] == 'prerequisite',
        )
        .map((relation) => relation['to'] as String)
        .toSet();
    for (final competency
        in routing?.prioritize(prerequisites) ?? prerequisites) {
      final found = _catalog
          .where(
            (task) =>
                _taskScope(task) <= _scope &&
                task.competency == competency &&
                !task.transfer,
          )
          .firstOrNull;
      if (found != null) return found;
    }
    return null;
  }

  void openFoundation() {
    final foundation = foundationOffer;
    if (_busy || foundation == null) return;
    _returnTask = _task;
    _returnMode = _mode;
    _mode = WorkshopMode.guided;
    _scope = _taskScope(foundation);
    _selectCurrentTask(preferred: foundation.id);
    notifyListeners();
  }

  void revisitTask() {
    final original = _returnTask;
    final previousMode = _returnMode;
    if (_busy || original == null || previousMode == null) return;
    _mode = previousMode;
    _scope = _taskScope(original);
    _returnTask = null;
    _returnMode = null;
    final comparable = tasks
        .where(
          (candidate) =>
              candidate.id != original.id &&
              candidate.competency == original.competency &&
              candidate.activity == original.activity,
        )
        .firstOrNull;
    _selectCurrentTask(preferred: comparable?.id ?? original.id);
    if (comparable == null) useHelp('foundation');
    notifyListeners();
  }

  void _selectCurrentTask({String? preferred}) {
    final available = tasks;
    _task =
        available.where((task) => task.id == preferred).firstOrNull ??
        available.firstOrNull;
    final number = numberTask;
    _board = scored && number != null
        ? number.initialBoard()
        : _freeBoards[_scope] ?? NumberBoard.canonical(0);
    _representation = !scored
        ? NumberRepresentation.boxes
        : switch (number?.operation) {
            NumberActivity.quantity => NumberRepresentation.field,
            NumberActivity.place ||
            NumberActivity.decomposition => NumberRepresentation.symbolic,
            _ => NumberRepresentation.boxes,
          };
    _tokens = const [];
    _boards.clear();
    _orders.clear();
    _redoBoards.clear();
    _redoOrders.clear();
    draftAnswer = '';
    _attemptId = LearningObservation.newAttempt();
    _helpKind = null;
    _listening = false;
    _hintStage = 0;
    _incorrect = 0;
    _paused = false;
    _supported = false;
    _solved = false;
    _explored = false;
    _feedback = null;
  }

  Future<void> submit({String numberAnswer = ''}) async {
    final current = _task;
    if (!canCheck || !canEdit || current == null) return;
    final correct = switch (current) {
      NumberTask() => current.matches(numberAnswer, _board),
      LanguageTask() => current.matches(_tokens),
      _ => null,
    };
    if (correct == null) {
      _feedback = WorkshopFeedback.incomplete;
      notifyListeners();
      return;
    }
    if (!scored) {
      if (correct) _milestone();
      _feedback = correct
          ? WorkshopFeedback.correct
          : WorkshopFeedback.incorrect;
      notifyListeners();
      return;
    }
    _busy = true;
    notifyListeners();
    try {
      await onObservation(_event('answer', correct: correct));
      if (_disposed) return;
      _solved = correct;
      _feedback = correct
          ? WorkshopFeedback.correct
          : WorkshopFeedback.incorrect;
      if (!correct) _incorrect++;
    } catch (_) {
      if (_disposed) return;
      _feedback = WorkshopFeedback.notSaved;
    } finally {
      _busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
