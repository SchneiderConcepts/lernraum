import 'round_task.dart';

/// Describes observable coincidences. No cause or diagnosis is inferred.
abstract final class AnswerPattern {
  static String? value(int expected, int actual) {
    if (actual == expected || actual < 0 || expected < 0) return null;
    final digits = expected.toString();
    if (digits.length > 1 &&
        actual.toString() == digits.split('').reversed.join()) {
      return 'digit-reversal';
    }
    if (digits.contains('0') &&
        digits.replaceAll('0', '') == actual.toString()) {
      return 'zero-omitted';
    }
    if ((actual - expected).abs() == 1) return 'adjacent';
    if ((actual - expected).abs() == 10) return 'ten-apart';
    return null;
  }

  static String? arithmetic(MathRoundTask task, String raw) {
    final actual = int.tryParse(raw.trim());
    if (actual == null || actual == task.answer) return null;
    final a = task.first, b = task.second;
    if (task.isTwoDigitReversal(raw)) return 'digit-reversal';
    if (task.operation == ArithmeticOperation.subtraction &&
        a < 100 &&
        a % 10 < b % 10 &&
        actual == 10 * (a ~/ 10 - b ~/ 10) + b % 10 - a % 10) {
      return 'column-difference';
    }
    if (task.operation == ArithmeticOperation.addition &&
        a % 10 + b % 10 >= 10 &&
        actual == task.answer - 10) {
      return 'carry';
    }
    if ((task.operation != ArithmeticOperation.addition && actual == a + b) ||
        (task.operation != ArithmeticOperation.subtraction &&
            actual == a - b) ||
        (task.operation != ArithmeticOperation.multiplication &&
            actual == a * b) ||
        (task.operation != ArithmeticOperation.division &&
            b != 0 &&
            a % b == 0 &&
            actual == a ~/ b)) {
      return 'operation';
    }
    return value(task.answer, actual);
  }

  static String sequence(List<String> expected, List<String> observed) =>
      observed.isNotEmpty &&
          expected.length == observed.length &&
          observed.indexed.every(
            (p) => p.$2 == expected[expected.length - 1 - p.$1],
          )
      ? 'reverse-order'
      : 'sequence';
}
