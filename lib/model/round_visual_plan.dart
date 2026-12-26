import 'round_task.dart';

typedef RoundJump = ({int from, int delta, int? to});

List<int> _decimalParts(int number) {
  final parts = <int>[];
  var scale = 1;
  for (var remainder = number; remainder > 0; remainder ~/= 10) {
    final digit = remainder % 10;
    if (digit != 0) parts.add(digit * scale);
    scale *= 10;
  }
  return parts.isEmpty ? [0] : parts.reversed.toList();
}

List<RoundJump> roundAdditiveJumps(MathRoundTask task) {
  final sign = task.operation == ArithmeticOperation.subtraction ? -1 : 1;
  final parts = _decimalParts(task.second);
  var from = task.first;
  final jumps = <RoundJump>[];
  for (final (index, part) in parts.indexed) {
    final delta = sign * part;
    final to = from + delta;
    jumps.add((
      from: from,
      delta: delta,
      to: index == parts.length - 1 ? null : to,
    ));
    from = to;
  }
  return jumps;
}

List<int> roundGroupingParts(MathRoundTask task) {
  if (task.operation == ArithmeticOperation.division) {
    return _decimalParts(task.answer)
        .map((part) => part * task.second)
        .toList();
  }
  return _decimalParts(task.first);
}
