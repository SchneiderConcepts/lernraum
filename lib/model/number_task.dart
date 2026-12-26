import 'dart:math' as math;

import 'number_board.dart';
import 'workshop_task.dart';

enum NumberActivity {
  quantity,
  decomposition,
  bundle,
  unbundle,
  place,
  build,
  predecessor,
  successor,
  compare,
  sequence,
  nextTen,
  nextHundred,
}

final class NumberTask implements WorkshopTask {
  const NumberTask({
    required this.id,
    required this.competency,
    required this.operation,
    required this.range,
    required this.value,
    this.part,
    this.transfer = false,
  });

  factory NumberTask.fromMap(Map<String, dynamic> map) {
    return NumberTask(
      id: map['id'] as String,
      competency: map['competency'] as String,
      operation: NumberActivity.values.byName(map['kind'] as String),
      range: map['range'] as int,
      value: map['value'] as int,
      part: map['part'] as int?,
      transfer: map['transfer'] == true,
    );
  }

  @override
  final String id;
  @override
  final String competency;
  @override
  final bool transfer;
  final NumberActivity operation;
  final int range;
  final int value;
  final int? part;

  @override
  String get activity => operation.name;

  bool get usesManualGrouping =>
      operation == NumberActivity.bundle ||
      operation == NumberActivity.unbundle;

  bool get usesVisibleMaterial =>
      operation == NumberActivity.quantity || editsBoard;

  List<int> get sequenceStart => [value, value + part!, value + 2 * part!];

  bool get editsBoard =>
      usesManualGrouping || operation == NumberActivity.build;

  NumberBoard initialBoard() {
    final board = NumberBoard.canonical(
      operation == NumberActivity.build ? 0 : value,
    );
    return operation == NumberActivity.bundle
        ? board.moved(NumberMove.unbundle, maximum: range, level: part! + 1)!
        : board;
  }

  bool? matches(String input, NumberBoard board) {
    if (operation == NumberActivity.build) return board.total == value;
    if (usesManualGrouping) {
      final original = initialBoard();
      final move = operation == NumberActivity.bundle
          ? NumberMove.bundle
          : NumberMove.unbundle;
      final expected = original.moved(move, maximum: range, level: part!);
      return expected != null && board.hasSameCounts(expected);
    }
    final answer = input.trim();
    if (!RegExp(r'^\d{1,7}$').hasMatch(answer)) return null;
    final parsed = int.parse(answer);
    if (parsed > range) return null;
    return switch (operation) {
      NumberActivity.quantity => value == parsed,
      NumberActivity.decomposition => value - part! == parsed,
      NumberActivity.place =>
        NumberBoard.canonical(value).countAt(part!) == parsed,
      NumberActivity.predecessor => value - 1 == parsed,
      NumberActivity.successor => value + 1 == parsed,
      NumberActivity.compare => math.max(value, part!) == parsed,
      NumberActivity.sequence => value + 3 * part! == parsed,
      NumberActivity.nextTen => (value ~/ 10 + 1) * 10 == parsed,
      NumberActivity.nextHundred => (value ~/ 100 + 1) * 100 == parsed,
      _ => null,
    };
  }
}
