import 'messages.dart';
import 'learning_path.dart';

abstract final class AnswerPatternText {
  static String? observation(String? key) => switch (key) {
    'column-difference' => Messages.text(
      'Pattern_column_difference',
      channel: MessageChannel.guardian,
    ),
    'carry' => Messages.text('Pattern_carry', channel: MessageChannel.guardian),
    'operation' => Messages.text(
      'Pattern_operation',
      channel: MessageChannel.guardian,
    ),
    'digit-reversal' => Messages.text(
      'Pattern_digit_reversal',
      channel: MessageChannel.guardian,
    ),
    'zero-omitted' => Messages.text(
      'Pattern_zero_omitted',
      channel: MessageChannel.guardian,
    ),
    'adjacent' => Messages.text(
      'Pattern_adjacent',
      channel: MessageChannel.guardian,
    ),
    'ten-apart' => Messages.text(
      'Pattern_ten_apart',
      channel: MessageChannel.guardian,
    ),
    'reverse-order' => Messages.text(
      'Pattern_reverse_order',
      channel: MessageChannel.guardian,
    ),
    'sequence' => Messages.text(
      'Pattern_sequence',
      channel: MessageChannel.guardian,
    ),
    'reason' => Messages.text(
      'Pattern_reason',
      channel: MessageChannel.guardian,
    ),
    'result' => Messages.text(
      'Pattern_result',
      channel: MessageChannel.guardian,
    ),
    'result-and-reason' => Messages.text(
      'Pattern_result_and_reason',
      channel: MessageChannel.guardian,
    ),
    _ => null,
  };
  static PathQuestion? probe(String? key) => switch (key) {
    'column-difference' => PathQuestion.fromList([
      Messages.text(
        'Pattern_column_differenceAsk',
        channel: MessageChannel.instruction,
      ),
      Messages.text(
        'Pattern_column_differenceRight',
        channel: MessageChannel.instruction,
      ),
      Messages.text(
        'Pattern_column_differenceWrong',
        channel: MessageChannel.instruction,
      ),
      Messages.text(
        'Pattern_column_differenceExplain',
        channel: MessageChannel.instruction,
      ),
    ]),
    'carry' => PathQuestion.fromList([
      Messages.text('Pattern_carryAsk', channel: MessageChannel.instruction),
      Messages.text('Pattern_carryRight', channel: MessageChannel.instruction),
      Messages.text('Pattern_carryWrong', channel: MessageChannel.instruction),
      Messages.text(
        'Pattern_carryExplain',
        channel: MessageChannel.instruction,
      ),
    ]),
    'operation' => PathQuestion.fromList([
      Messages.text(
        'Pattern_operationAsk',
        channel: MessageChannel.instruction,
      ),
      Messages.text(
        'Pattern_operationRight',
        channel: MessageChannel.instruction,
      ),
      Messages.text(
        'Pattern_operationWrong',
        channel: MessageChannel.instruction,
      ),
      Messages.text(
        'Pattern_operationExplain',
        channel: MessageChannel.instruction,
      ),
    ]),
    'digit-reversal' => PathQuestion.fromList([
      Messages.text(
        'Pattern_digit_reversalAsk',
        channel: MessageChannel.instruction,
      ),
      Messages.text(
        'Pattern_digit_reversalRight',
        channel: MessageChannel.instruction,
      ),
      Messages.text(
        'Pattern_digit_reversalWrong',
        channel: MessageChannel.instruction,
      ),
      Messages.text(
        'Pattern_digit_reversalExplain',
        channel: MessageChannel.instruction,
      ),
    ]),
    'zero-omitted' => PathQuestion.fromList([
      Messages.text(
        'Pattern_zero_omittedAsk',
        channel: MessageChannel.instruction,
      ),
      Messages.text(
        'Pattern_zero_omittedRight',
        channel: MessageChannel.instruction,
      ),
      Messages.text(
        'Pattern_zero_omittedWrong',
        channel: MessageChannel.instruction,
      ),
      Messages.text(
        'Pattern_zero_omittedExplain',
        channel: MessageChannel.instruction,
      ),
    ]),
    'adjacent' => PathQuestion.fromList([
      Messages.text('Pattern_adjacentAsk', channel: MessageChannel.instruction),
      Messages.text(
        'Pattern_adjacentRight',
        channel: MessageChannel.instruction,
      ),
      Messages.text(
        'Pattern_adjacentWrong',
        channel: MessageChannel.instruction,
      ),
      Messages.text(
        'Pattern_adjacentExplain',
        channel: MessageChannel.instruction,
      ),
    ]),
    'ten-apart' => PathQuestion.fromList([
      Messages.text(
        'Pattern_ten_apartAsk',
        channel: MessageChannel.instruction,
      ),
      Messages.text(
        'Pattern_ten_apartRight',
        channel: MessageChannel.instruction,
      ),
      Messages.text(
        'Pattern_ten_apartWrong',
        channel: MessageChannel.instruction,
      ),
      Messages.text(
        'Pattern_ten_apartExplain',
        channel: MessageChannel.instruction,
      ),
    ]),
    _ => null,
  };
}
