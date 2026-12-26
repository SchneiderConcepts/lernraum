enum NumberMove { add, remove, bundle, unbundle }

final class NumberBoard {
  static const _legacyPlaces = 4;
  static const weights = [1, 10, 100, 1000, 10000, 100000, 1000000];
  static const maximumValue = 1000000;
  static const gradeRanges = {1: 20, 2: 100, 3: 1000, 4: maximumValue};
  static const base = 10;

  static int fieldColumns(int maximum) => maximum >= 20 ? 10 : 5;

  NumberBoard._(List<int> values)
    : counts = List<int>.unmodifiable(
        values.length > _legacyPlaces &&
                values.skip(_legacyPlaces).every((count) => count == 0)
            ? values.take(_legacyPlaces)
            : values,
      );

  factory NumberBoard.canonical(int amount) {
    if (amount < 0 || amount > maximumValue) {
      throw RangeError.range(amount, 0, maximumValue);
    }
    return NumberBoard._(
      weights.map((weight) => (amount ~/ weight) % base).toList(),
    );
  }

  static NumberBoard? restore(List raw, {required int maximum}) {
    if ((raw.length != _legacyPlaces && raw.length != weights.length) ||
        raw.any((value) => value is! int || value < 0 || value > maximum)) {
      return null;
    }
    final board = NumberBoard._(raw.cast<int>());
    return board.total <= maximum ? board : null;
  }

  final List<int> counts;

  int countAt(int level) => counts.elementAtOrNull(level) ?? 0;

  int get total => Iterable<int>.generate(
    counts.length,
    (index) => counts[index] * weights[index],
  ).fold(0, (total, value) => total + value);

  List<int> get digits => NumberBoard.canonical(total).counts;

  List<int> get operands => [
    for (final (index, digit) in digits.indexed.toList().reversed)
      if (digit > 0) digit * weights[index],
  ];

  NumberBoard? moved(
    NumberMove move, {
    required int maximum,
    int level = 0,
    bool automatic = false,
  }) {
    if (maximum < 1 || maximum > maximumValue || total > maximum) return null;
    final next = weights.indexed.map((entry) => countAt(entry.$1)).toList();
    switch (move) {
      case NumberMove.add:
        if (total == maximum) return null;
        next[0]++;
        if (automatic) {
          for (var index = 0; index < weights.length - 1; index++) {
            next[index + 1] += next[index] ~/ base;
            next[index] %= base;
          }
        }
      case NumberMove.remove:
        if (next[0] == 0) return null;
        next[0]--;
      case NumberMove.bundle:
        if (level < 0 || level >= weights.length - 1 || next[level] < base) {
          return null;
        }
        next[level] -= base;
        next[level + 1]++;
      case NumberMove.unbundle:
        if (level < 1 || level >= weights.length || next[level] == 0) {
          return null;
        }
        next[level]--;
        next[level - 1] += base;
    }
    return NumberBoard._(next);
  }

  bool hasSameCounts(NumberBoard other) => weights.indexed.every(
    (entry) => other.countAt(entry.$1) == countAt(entry.$1),
  );
}
