import 'package:flutter/foundation.dart';

import '../model/break_game.dart';

enum BreakGameFeedback { found, same, matched, anotherNumber, complete }

final class BreakGamesController extends ChangeNotifier {
  BreakGamesController(int grade) : grade = BreakGameCatalog.level(grade);

  final int grade;
  BreakGameKind? _game;
  int _round = 0;
  BreakGameFeedback? _feedback;
  int? _selectedNumber;
  bool _rhythm = false;
  final _foundCells = <int>{};
  late BreakPicture _picture = BreakGameCatalog.pictureFor(grade, 0);

  BreakGameKind? get game => _game;
  int get round => _round;
  BreakGameFeedback? get feedback => _feedback;
  int? get selectedNumber => _selectedNumber;
  bool get rhythm => _rhythm;
  BreakPicture get picture => _picture;
  BreakNumberRound get number => BreakGameCatalog.numbersFor(grade)[_round];

  bool foundCell(int index) => _foundCells.contains(index);

  void open(BreakGameKind? game) {
    _game = game;
    _rhythm = false;
    _resetRound(0);
  }

  void chooseRhythm(bool rhythm) {
    if (_game != BreakGameKind.story || _rhythm == rhythm) return;
    _rhythm = rhythm;
    notifyListeners();
  }

  void next() {
    final count = switch (_game) {
      BreakGameKind.movement => BreakGameCatalog.movementRoundCount,
      BreakGameKind.numbers => BreakGameCatalog.numbersFor(grade).length,
      BreakGameKind.pictures => BreakGameCatalog.pictureRoundCount,
      BreakGameKind.story => BreakGameCatalog.storyRoundCount,
      null => 1,
    };
    _resetRound((_round + 1) % count);
  }

  void _resetRound(int round) {
    _round = round;
    if (_game == BreakGameKind.pictures) {
      _picture = BreakGameCatalog.pictureFor(grade, round);
    }
    _feedback = null;
    _selectedNumber = null;
    _foundCells.clear();
    notifyListeners();
  }

  void chooseNumber(int value) {
    if (_game != BreakGameKind.numbers || !number.choices.contains(value)) {
      return;
    }
    _selectedNumber = value;
    _feedback = value == number.answer
        ? BreakGameFeedback.matched
        : BreakGameFeedback.anotherNumber;
    notifyListeners();
  }

  void compareCell(int index) {
    if (_game != BreakGameKind.pictures ||
        index < 0 ||
        index >= picture.cells.length ||
        _foundCells.length == picture.differenceCount) {
      return;
    }
    if (picture.differsAt(index)) {
      _foundCells.add(index);
      _feedback = _foundCells.length == picture.differenceCount
          ? BreakGameFeedback.complete
          : BreakGameFeedback.found;
    } else {
      _feedback = BreakGameFeedback.same;
    }
    notifyListeners();
  }
}
