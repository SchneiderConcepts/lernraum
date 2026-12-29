import 'package:flutter/foundation.dart';

import '../model/number_discovery.dart';

final class NumberDiscoveryController extends ChangeNotifier {
  NumberDiscoveryController(this.grade) : _houseTotal = grade == 1 ? 5 : 10;

  final int grade;
  NumberStation _station = NumberStation.table;
  int _tableNumber = 23;
  int _lineRound = 0;
  int? _lineGoal;
  int _linePosition = 0;
  int _neighborRound = 0;
  int? _neighborGoal;
  DiscoveryResult? _previousResult;
  DiscoveryResult? _nextResult;
  int _houseTotal;
  int _housePart = 0;
  int _pairPage = 0;
  NumberStrategy _strategy = NumberStrategy.friends;
  int _strategyRound = 0;
  int _magicTotal = 5;
  int _storyRound = 0;
  DiscoveryResult? _result;

  NumberStation get station => _station;
  int get tableNumber => _tableNumber;
  int get lineTarget =>
      _lineGoal ?? NumberDiscovery.lineTargets(grade)[_lineRound];
  int get linePosition => _linePosition;
  int get neighborTarget =>
      _neighborGoal ?? NumberDiscovery.lineTargets(grade)[_neighborRound];
  DiscoveryResult? get previousResult => _previousResult;
  DiscoveryResult? get nextResult => _nextResult;
  int get houseMaximum => NumberDiscovery.houseMaximum(grade);
  int get houseTotal => _houseTotal;
  int get housePart => _housePart;
  int get pairPage => _pairPage;
  bool get hasNextPairPage =>
      (_pairPage + 1) * NumberDiscovery.pairPageSize <= _houseTotal;
  NumberStrategy get strategy => _strategy;
  int get magicTotal => _magicTotal;
  StrategyExercise get exercise =>
      NumberDiscovery.exercise(_strategy, grade, _strategyRound, _magicTotal);
  int get storyRound => _storyRound;
  DiscoveryResult? get result => _result;

  void open(NumberStation station) {
    _station = station;
    _publish();
  }

  void chooseTableNumber(int number) {
    if (number < 1 || number > NumberDiscovery.tableMaximum) return;
    _tableNumber = number;
    _lineGoal = number;
    _linePosition = 0;
    _setNeighborGoal(number);
    notifyListeners();
  }

  void continueToNeighbors() {
    _setNeighborGoal(lineTarget);
    open(NumberStation.neighbors);
  }

  void setLinePosition(double position) {
    _linePosition = position.round().clamp(0, NumberDiscovery.tableMaximum);
    _publish();
  }

  void nextLine() {
    _lineGoal = null;
    _lineRound = (_lineRound + 1) % NumberDiscovery.lineTargets(grade).length;
    _linePosition = 0;
    _publish();
  }

  void nextNeighbor() {
    _neighborRound =
        (_neighborRound + 1) % NumberDiscovery.lineTargets(grade).length;
    _setNeighborGoal(null);
    notifyListeners();
  }

  void _setNeighborGoal(int? goal) {
    _neighborGoal = goal;
    _previousResult = null;
    _nextResult = null;
  }

  void checkNeighbor(int value, {required bool previous}) {
    final neighbors = NumberDiscovery.neighborTens(neighborTarget);
    final target = previous ? neighbors.previous : neighbors.next;
    final result = value == target
        ? DiscoveryResult.match
        : DiscoveryResult.retry;
    if (previous) {
      _previousResult = result;
    } else {
      _nextResult = result;
    }
    notifyListeners();
  }

  void chooseHouseTotal(int total) {
    if (total < 0 || total > houseMaximum) return;
    _houseTotal = total;
    _housePart = 0;
    _pairPage = 0;
    notifyListeners();
  }

  void chooseHousePart(int part) {
    if (part < 0 || part > houseTotal) return;
    _housePart = part;
    _pairPage = part ~/ NumberDiscovery.pairPageSize;
    notifyListeners();
  }

  void movePairPage(int direction) {
    _pairPage = (_pairPage + direction).clamp(
      0,
      _houseTotal ~/ NumberDiscovery.pairPageSize,
    );
    notifyListeners();
  }

  void chooseStrategy(NumberStrategy strategy) {
    _strategy = strategy;
    _strategyRound = 0;
    _publish();
  }

  void chooseMagicTotal(int total) {
    if (!NumberDiscovery.magicTotals.contains(total)) return;
    _magicTotal = total;
    _strategyRound = 0;
    _publish();
  }

  void nextStrategy() {
    final rounds = NumberDiscovery.strategyRoundCount(_strategy, _magicTotal);
    _strategyRound = (_strategyRound + 1) % rounds;
    _publish();
  }

  void nextStory() {
    _storyRound = 1 - _storyRound;
    _publish();
  }

  void clearResult({bool? previous}) {
    if (previous == null) {
      if (_result == null) return;
      _result = null;
    } else if (previous) {
      if (_previousResult == null) return;
      _previousResult = null;
    } else {
      if (_nextResult == null) return;
      _nextResult = null;
    }
    notifyListeners();
  }

  void check(int? value) {
    final answer = switch (_station) {
      NumberStation.line => lineTarget,
      NumberStation.strategies => exercise.answer,
      NumberStation.stories => NumberDiscovery.storyAnswer(grade, _storyRound),
      _ => null,
    };
    if (answer == null || value == null) return;
    _publish(value == answer ? DiscoveryResult.match : DiscoveryResult.retry);
  }

  void _publish([DiscoveryResult? result]) {
    _result = result;
    notifyListeners();
  }
}
