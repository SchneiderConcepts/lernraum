import 'practice_cursor.dart';

import 'package:flutter/foundation.dart';

import '../model/language_foundations.dart';
import '../model/language_foundations_content.dart';

enum FoundationPhase { study, choose, feedback }

class LanguageFoundationsController extends ChangeNotifier {
  LanguageFoundationsController(
    this.grade, {
    PracticeCursor? cursor,
    this.onSolved,
  }) : cursor = cursor ?? PracticeCursor(null, null);
  final PracticeCursor cursor;
  final VoidCallback? onSolved;
  int _completed = 0;
  String get _key => 'words-${_topic!.name}';
  FoundationTopic get following =>
      FoundationTopic.values[(_topic!.index + 1) %
          FoundationTopic.values.length];

  final int grade;
  FoundationTopic? _topic;
  List<FoundationExercise> _exercises = const [];
  int _index = 0;
  FoundationPhase _phase = FoundationPhase.study;
  int? _choice;
  bool? _correct;
  bool _cardsVisible = false;

  FoundationTopic? get topic => _topic;
  FoundationExercise? get exercise =>
      _exercises.isEmpty ? null : _exercises[_index];
  FoundationPhase get phase => _phase;
  int? get choice => _choice;
  bool? get correct => _correct;
  bool get cardsVisible => _cardsVisible;
  bool get canCheck => _phase == FoundationPhase.choose && _choice != null;
  bool get hasNext => _completed < 3 && _index + 1 < _exercises.length;

  void open(FoundationTopic topic) {
    _topic = topic;
    _exercises = LanguageFoundationsContent.forTopic(topic, grade);
    _completed = 0;
    _index = cursor.read(_key) % _exercises.length;
    _resetExercise();
  }

  void closeTopic() {
    _topic = null;
    _exercises = const [];
    _index = 0;
    _resetExercise();
  }

  void beginQuestion() {
    if (exercise == null || _phase != FoundationPhase.study) return;
    _phase = FoundationPhase.choose;
    notifyListeners();
  }

  void toggleCards() {
    if (exercise == null) return;
    _cardsVisible = !_cardsVisible;
    notifyListeners();
  }

  void select(int? choice) {
    if (_phase != FoundationPhase.choose ||
        choice == null ||
        exercise?.accepts(choice) != true) {
      return;
    }
    _choice = choice;
    notifyListeners();
  }

  void check() {
    if (!canCheck) return;
    _correct = exercise!.isCorrect(_choice!);
    _phase = FoundationPhase.feedback;
    if (_correct!) {
      _completed++;
      cursor.advance(_key, (_index + 1) % _exercises.length);
      onSolved?.call();
    }
    notifyListeners();
  }

  void retry() {
    if (_phase != FoundationPhase.feedback || _correct != false) return;
    _choice = null;
    _correct = null;
    _phase = FoundationPhase.choose;
    notifyListeners();
  }

  void next() {
    if (_phase != FoundationPhase.feedback || _correct != true) return;
    if (!hasNext) {
      open(following);
      return;
    }
    _index++;
    _resetExercise();
  }

  void _resetExercise() {
    _phase = _topic == FoundationTopic.syllables
        ? FoundationPhase.choose
        : FoundationPhase.study;
    _choice = null;
    _correct = null;
    _cardsVisible = _topic == FoundationTopic.syllables;
    notifyListeners();
  }
}
