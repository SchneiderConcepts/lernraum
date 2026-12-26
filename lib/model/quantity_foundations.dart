enum QuantityActivity { split, compare, regroup }

enum QuantityComparison { moreA, equal, moreB }

enum QuantityResult {
  below,
  above,
  splitOk,
  compareRetry,
  compareLast,
  compareOk,
  packRetry,
  packOk,
}

/// The same number of beads is preserved by every transformation.
/// Each pair can be taken from the two trays just once.
final class QuantityChallenge {
  const QuantityChallenge._(
    this.total,
    this.target,
    this.left,
    this.right,
    this.group,
    this.alternative,
    this.step,
  );

  static const _sets = [
    [
      (6, 2, 4, 3, 2, 3),
      (8, 5, 3, 5, 3, 2),
      (5, 1, 4, 4, 2, 5),
      (9, 4, 6, 3, 3, 2),
      (10, 7, 5, 5, 5, 2),
      (7, 3, 2, 6, 2, 3),
    ],
    [
      (14, 8, 7, 9, 5, 2),
      (17, 12, 12, 8, 3, 5),
      (15, 6, 10, 10, 5, 3),
      (20, 13, 9, 11, 5, 4),
      (16, 9, 12, 12, 4, 5),
      (19, 11, 13, 9, 5, 3),
    ],
    [
      (27, 16, 16, 16, 5, 3),
      (32, 24, 17, 23, 8, 5),
      (24, 13, 21, 14, 6, 4),
      (29, 21, 17, 17, 5, 4),
      (35, 18, 12, 24, 7, 5),
      (36, 22, 23, 19, 6, 9),
    ],
    [
      (42, 27, 29, 24, 7, 6),
      (55, 37, 32, 32, 10, 5),
      (48, 34, 26, 34, 8, 6),
      (56, 31, 33, 23, 7, 10),
      (60, 44, 27, 27, 10, 6),
      (53, 38, 29, 31, 9, 5),
    ],
  ];

  factory QuantityChallenge.forGrade(int grade, int variation) {
    final level = grade.clamp(1, 4);
    final choices = _sets[level - 1];
    final (total, target, left, right, group, alternative) =
        choices[variation % choices.length];
    return QuantityChallenge._(
      total,
      target,
      left,
      right,
      group,
      alternative,
      switch (level) {
        1 => 2,
        2 => 5,
        _ => 10,
      },
    );
  }

  final int total, target, left, right, group, alternative, step;

  QuantityComparison get comparison => left > right
      ? QuantityComparison.moreA
      : left < right
      ? QuantityComparison.moreB
      : QuantityComparison.equal;

  int limit(QuantityActivity activity, bool alternativeSize) =>
      switch (activity) {
        QuantityActivity.split => total,
        QuantityActivity.compare => left < right ? left : right,
        QuantityActivity.regroup =>
          total ~/ (alternativeSize ? alternative : group),
      };

  QuantityResult evaluate(
    QuantityActivity activity,
    int moved,
    bool alternativeSize,
    QuantityComparison? choice,
  ) {
    return switch (activity) {
      QuantityActivity.split =>
        moved < target
            ? QuantityResult.below
            : moved > target
            ? QuantityResult.above
            : QuantityResult.splitOk,
      QuantityActivity.compare =>
        choice == comparison
            ? QuantityResult.compareOk
            : moved == limit(activity, alternativeSize)
            ? QuantityResult.compareLast
            : QuantityResult.compareRetry,
      QuantityActivity.regroup =>
        moved == limit(activity, alternativeSize)
            ? QuantityResult.packOk
            : QuantityResult.packRetry,
    };
  }
}

/// One row per visible group. Five beads form a line inside a larger group.
List<int> beadGroups(int count, int size) => [
  for (var i = 0; i < count ~/ size; i++) size,
  if (count % size != 0) count % size,
];
