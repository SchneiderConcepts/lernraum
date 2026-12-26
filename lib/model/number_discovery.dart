enum NumberStation {
  table,
  line,
  neighbors,
  house,
  strategies,
  everyday,
  stories,
}

enum NumberStrategy { friends, magic, doubleNumber, missing, inverse }

enum DiscoveryResult { match, retry }

typedef NumberPair = ({int first, int second});
typedef NeighborTens = ({int? previous, int next});

final class StrategyExercise {
  const StrategyExercise(this.strategy, this.first, this.second);

  final NumberStrategy strategy;
  final int first;
  final int second;

  int get total => first + second;

  int get answer => switch (strategy) {
    NumberStrategy.doubleNumber => total,
    NumberStrategy.inverse => first,
    _ => second,
  };

  String get equation => switch (strategy) {
    NumberStrategy.doubleNumber => '$first + $first = □',
    NumberStrategy.inverse => '$first + $second = $total\n$total − $second = □',
    NumberStrategy.missing => '□ + $first = $total',
    _ => '$first + □ = $total',
  };
}

abstract final class NumberDiscovery {
  static const tableMaximum = 100;
  static const magicTotals = [5, 10, 20];
  static const pairPageSize = 12;

  static int houseMaximum(int grade) => switch (grade) {
    1 => 10,
    2 => 20,
    3 => 100,
    _ => 1000,
  };

  static NumberPair pair(int total, int part) =>
      (first: part, second: total - part);

  static List<NumberPair> pairPage(int total, int page) => [
    for (
      var part = page * pairPageSize;
      part <= total && part < (page + 1) * pairPageSize;
      part++
    )
      pair(total, part),
  ];

  static NeighborTens neighborTens(int number) => (
    previous: number > 0 ? ((number - 1) ~/ 10) * 10 : null,
    next: (number ~/ 10 + 1) * 10,
  );

  static List<int> lineTargets(int grade) => switch (grade) {
    1 => const [8, 24, 50, 76],
    2 => const [27, 62, 95, 10],
    3 => const [48, 73, 16, 94],
    _ => const [67, 82, 39, 100],
  };

  static int? _complementTotal(NumberStrategy strategy, int magicTotal) =>
      switch (strategy) {
        NumberStrategy.friends => 10,
        NumberStrategy.magic => magicTotal,
        _ => null,
      };

  static int strategyRoundCount(NumberStrategy strategy, int magicTotal) {
    final total = _complementTotal(strategy, magicTotal);
    return total == null ? 3 : total + 1;
  }

  static StrategyExercise exercise(
    NumberStrategy strategy,
    int grade,
    int round,
    int magicTotal,
  ) {
    final total = _complementTotal(strategy, magicTotal);
    if (total != null) {
      // Start near the midpoint and alternate sides until both ends appear.
      final distance = (round + 1) ~/ 2;
      final first = total ~/ 2 + (round.isEven ? -distance : distance);
      return StrategyExercise(strategy, first, total - first);
    }

    final doubles = switch (grade) {
      1 => const [2, 4, 5],
      2 => const [7, 9, 15],
      3 => const [24, 37, 45],
      _ => const [125, 53, 185],
    };
    final first = doubles[round];
    final second = strategy == NumberStrategy.doubleNumber
        ? first
        : doubles[(round + 1) % doubles.length];
    return StrategyExercise(strategy, first, second);
  }

  static int storyAnswer(int grade, int round) => switch (grade) {
    3 => const [24, 38][round],
    _ => const [78, 26][round],
  };

  static ({String equation, int result}) ownStory(int grade) => grade == 3
      ? (equation: '42 − 17 = □', result: 25)
      : (equation: '5 × 18 − 7 = □', result: 83);
}
