import 'number_task.dart';

enum TrailKind { house, line, compare, series, story }

/// Each area has its own cursor so a manual change never resets other areas.
final class TrailTask {
  TrailTask(this.kind, this.grade, this.index);
  static const size = 12;
  final TrailKind kind;
  final int grade, index;
  int get unit => [1, 5, 50, 5000][grade - 1];
  int get left => (2 + index) * unit;
  int get right => (2 + (index * 3) % 5) * unit;
  bool get takeAway => index.isOdd;
  int get seriesStep => index.isOdd ? -unit : unit;
  int get start => (index % 3) * 5 * unit;
  int get mark => 1 + index % 4;
  int get interval => unit;
  bool get larger => index.isEven;
  int get other =>
      left + (index % 3 == 0 ? -1 : 1) * (1 + 2 * (index % 2)) * unit;
  int get answer => switch (kind) {
    TrailKind.house => right,
    TrailKind.line => start + mark * interval,
    TrailKind.compare => larger == (left > other) ? left : other,
    TrailKind.series => left + 3 * seriesStep,
    TrailKind.story => takeAway ? left : left + right,
  };
  NumberTask get house => NumberTask(
    id: 'house-$grade-$index',
    competency: 'decomposition',
    operation: NumberActivity.decomposition,
    range: [20, 100, 1000, 1000000][grade - 1],
    value: left + right,
    part: left,
  );
  List<int> get options {
    final offsets = switch ((kind.index + index ~/ 2) % 3) {
      0 => answer == 0 ? [1, 2] : [-1, 1],
      1 => [1, 2],
      _ => answer >= 2 * unit ? [-2, -1] : [1, 2],
    };
    final picks = kind == TrailKind.compare
        ? [left, other]
        : [answer, for (final offset in offsets) answer + offset * unit];
    final shift = (index + kind.index) % picks.length;
    return [...picks.skip(shift), ...picks.take(shift)];
  }
}
