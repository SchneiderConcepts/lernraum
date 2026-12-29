import 'package:flutter/foundation.dart';

import '../model/discovery_tasks.dart';
import 'practice_cursor.dart';

enum DiscoveryPhase { choose, retry, solved, project }

class DiscoveryController extends ChangeNotifier {
  DiscoveryController(this.grade, this.cursor, this.onSolved);
  final int grade;
  final PracticeCursor cursor;
  final VoidCallback onSolved;
  DiscoveryArea? _area;
  DiscoveryArea? get area => _area;
  List<DiscoveryTask> get tasks => DiscoveryCatalog.forGrade(_area!, grade);
  int _visit = 0;
  int get visit => _visit;
  int _index = 0;
  int get index => _index;
  DiscoveryTask get task => tasks[index];
  List<String> _choices = const [];
  List<String> get choices => _choices;
  final _picked = <String>[];
  List<String> get picked => List.unmodifiable(_picked);
  DiscoveryPhase _phase = DiscoveryPhase.choose;
  DiscoveryPhase get phase => _phase;
  bool get active =>
      phase == DiscoveryPhase.choose || phase == DiscoveryPhase.retry;
  bool _transcript = false;
  bool get transcript => _transcript;
  int _errors = 0;
  int get errors => _errors;
  int _step = 0;
  int get step => _step;
  bool get lastStep => step + 1 == task.steps.length;
  bool _repeat = false;
  bool get repeat => _repeat;
  late final int _path = cursor.profile == null
      ? 0
      : cursor.app?.subjectPath(cursor.profile!) ?? 0;
  String _key(DiscoveryArea a) => DiscoveryCatalog.progressKey(a, _path);
  Map<String, dynamic> _state(DiscoveryArea a) => cursor.load(_key(a));
  bool done(DiscoveryArea a, int position) =>
      _state(a)['done-$position'] == true;
  int count(DiscoveryArea a) {
    final state = _state(a);
    return DiscoveryCatalog.forGrade(
      a,
      grade,
    ).asMap().keys.where((i) => state["done-$i"] == true).length;
  }

  int? firstOpen(DiscoveryArea area) {
    final state = _state(area);
    for (final i in DiscoveryCatalog.forGrade(area, grade).asMap().keys) {
      if (state['done-$i'] != true) return i;
    }
    return null;
  }

  int get total => DiscoveryCatalog.total(grade);
  int get completed => DiscoveryArea.values.fold(0, (n, a) => n + count(a));
  int? pending(DiscoveryArea a, int i) {
    final value = _state(a)['project-$i'];
    return value is int &&
            value >= 0 &&
            value < DiscoveryCatalog.forGrade(a, grade)[i].steps.length
        ? value
        : null;
  }

  bool hasProject(DiscoveryArea a) =>
      pending(
        a,
        cursor.read(_key(a)) % DiscoveryCatalog.forGrade(a, grade).length,
      ) !=
      null;
  DiscoveryArea get nextArea => index + 1 < tasks.length
      ? area!
      : DiscoveryArea.values[(area!.index + 1) % DiscoveryArea.values.length];
  void _save(int next, {bool finish = false}) {
    final data = {..._state(_area!), 'next': next};
    if (phase == DiscoveryPhase.solved || phase == DiscoveryPhase.project) {
      data['done-$index'] = true;
    }
    if (finish) {
      data.remove('project-$index');
    } else if (phase == DiscoveryPhase.project) {
      data['project-$index'] = step;
    }
    cursor.save(_key(_area!), data);
  }

  void open(DiscoveryArea value, {int? position}) {
    _visit++;
    _area = value;
    _index = (position ?? cursor.read(_key(value))) % tasks.length;
    _repeat = done(value, index);
    _errors = 0;
    _transcript = false;
    _picked.clear();
    _choices = [...task.solution, ...task.distractors]..shuffle();
    if (task.format == DiscoveryFormat.order && task.matches(_choices)) {
      _choices = [..._choices.skip(1), _choices.first];
    }
    final saved = pending(value, index);
    _step = saved ?? 0;
    _phase = saved == null ? DiscoveryPhase.choose : DiscoveryPhase.project;
    if (position != null) _save(index);
    notifyListeners();
  }

  void showText() {
    _transcript = true;
    notifyListeners();
  }

  void choose(String value) {
    if (!active ||
        !choices.contains(value) ||
        _picked.contains(value) ||
        task.format == DiscoveryFormat.number) {
      return;
    }
    if (task.format == DiscoveryFormat.pair) {
      _picked.clear();
    } else if (selectionComplete) {
      return;
    }
    _picked.add(value);
    notifyListeners();
  }

  bool get selectionComplete =>
      active &&
      task.format != DiscoveryFormat.number &&
      _picked.length == task.solution.length;

  void checkSelection() {
    if (selectionComplete) _evaluate(_picked);
  }

  void digit(int n) {
    if (!active ||
        task.format != DiscoveryFormat.number ||
        n < 0 ||
        n > 9 ||
        _picked.length >= 2) {
      return;
    }
    _picked.add('$n');
    notifyListeners();
  }

  void checkNumber() {
    if (active && task.format == DiscoveryFormat.number && picked.isNotEmpty) {
      _evaluate([int.parse(_picked.join()).toString()]);
    }
  }

  void undo() {
    if (!active || _picked.isEmpty) return;
    _picked.removeLast();
    notifyListeners();
  }

  void _evaluate(List<String> value) {
    final correct = task.matches(value);
    _picked.clear();
    if (correct) {
      _phase = DiscoveryPhase.solved;
      _save((index + 1) % tasks.length);
      if (!repeat) onSolved();
    } else {
      _errors++;
      _phase = DiscoveryPhase.retry;
    }
    notifyListeners();
  }

  void project() {
    if (phase != DiscoveryPhase.solved) return;
    _phase = DiscoveryPhase.project;
    _step = 0;
    _save(index);
    notifyListeners();
  }

  void moveStep(int delta) {
    if (phase != DiscoveryPhase.project ||
        delta.abs() != 1 ||
        step + delta < 0 ||
        step + delta >= task.steps.length) {
      return;
    }
    _step += delta;
    _save(index);
    notifyListeners();
  }

  void next({bool skip = false}) {
    if (active || phase == DiscoveryPhase.project && !lastStep && !skip) return;
    final target = nextArea;
    final next = (index + 1) % tasks.length;
    _save(next, finish: true);
    open(target, position: target == area ? next : null);
  }

  void close() {
    _area = null;
    notifyListeners();
  }
}
