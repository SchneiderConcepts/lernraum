final class LearningSession {
  LearningSession(int grade, {int minutes = 0, this.pause = breakLength})
    : _limit = learningLimit(grade, minutes);
  Duration pause;

  static const breakLength = Duration(minutes: 10);

  static Duration learningLimit(int grade, [int minutes = 0]) {
    final maximum = Duration(
      minutes: switch (grade) {
        1 => 10,
        2 => 30,
        3 => 45,
        4 => 50,
        _ => throw ArgumentError.value(grade, 'grade'),
      },
    );

    return minutes >= 5 && minutes < maximum.inMinutes
        ? Duration(minutes: minutes)
        : maximum;
  }

  Duration _limit;
  Duration get limit => _limit;

  void changeGrade(int grade, DateTime now, {int minutes = 0}) {
    final used = limit - _learningRemaining;
    _limit = learningLimit(grade, minutes);
    if (_breakEndsAt != null) return;
    _learningRemaining = limit;
    recordLearning(used, now);
  }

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
    _breakEndsAt = now.add(pause);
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
