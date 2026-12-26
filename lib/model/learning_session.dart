final class LearningSession {
  LearningSession(int grade) : limit = learningLimit(grade);

  static const breakLength = Duration(minutes: 10);

  static Duration learningLimit(int grade) => Duration(
    minutes: switch (grade) {
      1 => 10,
      2 => 30,
      3 => 45,
      4 => 50,
      _ => throw ArgumentError.value(grade, 'grade'),
    },
  );

  final Duration limit;
  late Duration _learningRemaining = limit;
  DateTime? _breakEndsAt;

  Duration get learningRemaining => _learningRemaining;

  void recordLearning(Duration elapsed, DateTime now) {
    if (_breakEndsAt != null) return;
    if (elapsed < _learningRemaining) {
      _learningRemaining -= elapsed;
      return;
    }
    _learningRemaining = Duration.zero;
    _breakEndsAt = now.add(breakLength);
  }

  Duration? breakRemaining(DateTime now) {
    final endsAt = _breakEndsAt;
    if (endsAt == null) return null;
    final remaining = endsAt.difference(now);
    return remaining.isNegative ? Duration.zero : remaining;
  }

  bool resume(DateTime now) {
    if (breakRemaining(now) != Duration.zero) return false;
    _breakEndsAt = null;
    _learningRemaining = limit;
    return true;
  }
}
