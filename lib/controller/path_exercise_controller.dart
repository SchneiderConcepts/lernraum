import 'package:flutter/foundation.dart';

import '../model/learning_observation.dart';
import '../model/learning_path.dart';

/// A guided mini-question is intentionally not an assessment. A new
/// application gets one recorded response, before displaying the explanation.
final class PathExerciseController extends ChangeNotifier {
  PathExerciseController({
    required this.question,
    this.route,
    this.source,
    this.reason,
    this.reflection,
    this.linkPrompt,
    this.record,
    this.onChecked,
  }) {
    options = question.options(attempt);
  }

  final LearningPath? source;
  final GuidedRoute? route;
  final PathQuestion question;
  final PathQuestion? reason;
  final String? reflection, linkPrompt;
  String? _initialChoice;
  String? get initialChoice => _initialChoice;
  PathQuestion get current => _initialChoice == null ? question : reason!;
  bool get needsReason => reason != null && _initialChoice == null;
  bool get reasonMatches => reason != null && _selection == reason!.answer;
  bool get mainAnswerMatches => _initialChoice == question.answer;
  final Future<void> Function(
    bool correct,
    String attempt,
    String? pattern,
    bool heard,
  )?
  record;
  final ValueChanged<bool>? onChecked;
  final String attempt = LearningObservation.newAttempt();
  late List<String> options;
  String? _selection;
  bool _heard = false;
  void hearReading() {
    if (source?.goal.reading == true && editable) _heard = true;
  }

  bool _busy = false, _disposed = false, _failed = false;
  bool? _correct;
  String? get selection => _selection;
  bool? get correct => _correct;
  bool get busy => _busy;
  bool get failed => _failed;
  bool get editable => !_busy && _correct == null && !_disposed;

  void select(String? choice) {
    if (!editable || !options.contains(choice)) return;
    _failed = false;
    _selection = choice;
    notifyListeners();
  }

  Future<void> check() async {
    if (!editable || _selection == null) return;
    if (needsReason) {
      _initialChoice = _selection;
      _selection = null;
      options = current.options(LearningObservation.newAttempt());
      notifyListeners();
      return;
    }
    final result =
        _selection == current.answer && (reason == null || mainAnswerMatches);
    _busy = true;
    _failed = false;
    notifyListeners();
    try {
      final pattern = result || reason == null
          ? null
          : mainAnswerMatches
          ? 'reason'
          : reasonMatches
          ? 'result'
          : 'result-and-reason';
      await record?.call(result, attempt, pattern, _heard);
      if (_disposed) return;
      _correct = result;
      onChecked?.call(result);
    } catch (_) {
      if (!_disposed) _failed = true;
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
