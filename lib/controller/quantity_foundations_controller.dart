import 'package:flutter/foundation.dart';

import '../model/quantity_foundations.dart';

/// Deliberately local to the page. No activity records or deadlines.
class QuantityFoundationsController extends ChangeNotifier {
  QuantityFoundationsController(this.grade);
  final int grade;
  final _rounds = {for (final activity in QuantityActivity.values) activity: 0};
  final _history = <(int, bool)>[];
  var _activity = QuantityActivity.split;
  var _moved = 0, _revision = 0;
  bool _alternative = false;
  QuantityResult? _result;

  QuantityActivity get activity => _activity;
  QuantityChallenge get task =>
      QuantityChallenge.forGrade(grade, _rounds[_activity]!);
  int get moved => _moved;
  bool get canUndo => _history.isNotEmpty;
  int get revision => _revision;
  int get groupSize => _alternative ? task.alternative : task.group;
  int get nextGroupSize => _alternative ? task.group : task.alternative;
  int get rest => task.total - moved * groupSize;
  QuantityResult? get result => _result;
  bool canMove(int amount) {
    if (activity == QuantityActivity.compare && amount < 0) return false;
    if (amount.abs() != 1 &&
        (activity == QuantityActivity.regroup || amount.abs() != task.step)) {
      return false;
    }
    return moved + amount >= 0 &&
        moved + amount <= task.limit(activity, _alternative);
  }

  void select(QuantityActivity activity) {
    if (activity == _activity) return;
    _activity = activity;
    reset();
  }

  void next() {
    _rounds[_activity] = _rounds[_activity]! + 1;
    reset();
  }

  void reset() {
    _history.clear();
    _moved = 0;
    _alternative = false;
    _revision++;
    _changed();
  }

  void _save() {
    if (_history.length == 100) _history.removeAt(0);
    _history.add((_moved, _alternative));
  }

  void move(int amount) {
    if (!canMove(amount)) return;
    _save();
    _moved += amount;
    _changed();
  }

  void regroup() {
    if (activity != QuantityActivity.regroup) return;
    _save();
    _moved = 0;
    _alternative = !_alternative;
    _revision++;
    _changed();
  }

  void undo() {
    if (!canUndo) return;
    final (previous, wasAlternative) = _history.removeLast();
    if (wasAlternative != _alternative) _revision++;
    _alternative = wasAlternative;
    _moved = previous;
    _changed();
  }

  void _changed() {
    _result = null;
    notifyListeners();
  }

  void check([QuantityComparison? choice]) {
    if ((activity == QuantityActivity.compare) != (choice != null)) return;
    _result = task.evaluate(activity, moved, _alternative, choice);
    notifyListeners();
  }
}
