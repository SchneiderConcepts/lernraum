import '../controller/round_controller.dart';
import '../model/messages.dart';
import '../model/round_task.dart';

abstract final class RoundStrings {
  static String get practiceTopics =>
      Messages.text('RoundStrings_practiceTopics');
  static String practiceSuggestion(String topic) => Messages.text(
    'RoundStrings_practiceSuggestion',
    values: {'topic': topic},
  );
  static String get grade => Messages.text('RoundStrings_grade');
  static String get round => Messages.text('RoundStrings_round');
  static String get theme => Messages.text('RoundStrings_theme');
  static String get neutral => Messages.text('RoundStrings_neutral');
  static String get pause => Messages.text('RoundStrings_pause');
  static String get pauseTitle => Messages.text('RoundStrings_pauseTitle');
  static String get pauseBody => Messages.text('RoundStrings_pauseBody');
  static String get resume => Messages.text('RoundStrings_resume');
  static String get answer => Messages.text('RoundStrings_answer');
  static String get check => Messages.text('RoundStrings_check');
  static String get finish => Messages.text('RoundStrings_finish');
  static String get skip => Messages.text('RoundStrings_skip');
  static String get next => Messages.text('RoundStrings_next');
  static String get another => Messages.text('RoundStrings_another');
  static String get repeat => Messages.text('RoundStrings_repeat');
  static String get triedAgain => Messages.text('RoundStrings_triedAgain');
  static String get pauseChosen => Messages.text('RoundStrings_pauseChosen');
  static String get checkedQuestion =>
      Messages.text('RoundStrings_checkedQuestion');
  static String get checkedDisplay =>
      Messages.text('RoundStrings_checkedDisplay');
  static String solvedEquation(MathRoundTask task) => Messages.text(
    'RoundStrings_solvedEquation',
    values: {
      'first': task.first,
      'symbol': task.operation.symbol,
      'second': task.second,
      'answer': task.answer,
    },
  );
  static String solvedInRound(RoundKind kind, int count) => switch ((
    kind,
    count,
  )) {
    (RoundKind.math, 1) => Messages.text('RoundStrings_solvedInRound_math_1'),
    (RoundKind.math, _) => Messages.text(
      'RoundStrings_solvedInRound_math',
      values: {'count': count},
    ),
    (RoundKind.reading, 1) => Messages.text(
      'RoundStrings_solvedInRound_reading_1',
    ),
    (RoundKind.reading, _) => Messages.text(
      'RoundStrings_solvedInRound_reading',
      values: {'count': count},
    ),
  };
  static String get finished => Messages.text('RoundStrings_finished');
  static String get empty => Messages.text('RoundStrings_empty');
  static String get hint =>
      Messages.text('RoundStrings_hint', channel: MessageChannel.help);
  static String get closeHint =>
      Messages.text('RoundStrings_closeHint', channel: MessageChannel.help);
  static String get picture =>
      Messages.text('RoundStrings_picture', channel: MessageChannel.help);
  static String get closePicture =>
      Messages.text('RoundStrings_closePicture', channel: MessageChannel.help);
  static String get helpSaveFailed => Messages.text(
    'RoundStrings_helpSaveFailed',
    channel: MessageChannel.help,
  );
  static String get foundationPrompt => Messages.text(
    'RoundStrings_foundationPrompt',
    channel: MessageChannel.help,
  );
  static String foundation(RoundKind kind) => switch (kind) {
    RoundKind.math => Messages.text('RoundStrings_foundation_math'),
    RoundKind.reading => Messages.text('RoundStrings_foundation_reading'),
  };
  static String get enlarge => Messages.text('RoundStrings_enlarge');
  static String get crossedOut => Messages.text('RoundStrings_crossedOut');
  static String get ones => Messages.text('RoundStrings_ones');
  static String get tens => Messages.text('RoundStrings_tens');
  static String get start => Messages.text('RoundStrings_start');
  static String get add => Messages.text('RoundStrings_add');
  static String get dots => Messages.text('RoundStrings_dots');
  static String get tenStrip =>
      Messages.text('RoundStrings_tenStrip', channel: MessageChannel.help);
  static String get oneCircle =>
      Messages.text('RoundStrings_oneCircle', channel: MessageChannel.help);
  static String get subtraction => Messages.text('RoundStrings_subtraction');
  static String get addition => Messages.text('RoundStrings_addition');

  static Map<String, String> get themes => {
    'nature': Messages.text('RoundStrings_themes_nature'),
    'pets': Messages.text('RoundStrings_themes_pets'),
    'horses': Messages.text('RoundStrings_themes_horses'),
    'unicorns': Messages.text('RoundStrings_themes_unicorns'),
    'fantasy': Messages.text('RoundStrings_themes_fantasy'),
    'music': Messages.text('RoundStrings_themes_music'),
    'baking': Messages.text('RoundStrings_themes_baking'),
    'fashion': Messages.text('RoundStrings_themes_fashion'),
    'art': Messages.text('RoundStrings_themes_art'),
    'space': Messages.text('RoundStrings_themes_space'),
    'dinosaurs': Messages.text('RoundStrings_themes_dinosaurs'),
    'vehicles': Messages.text('RoundStrings_themes_vehicles'),
  };

  static String title(RoundKind kind) => switch (kind) {
    RoundKind.math => Messages.text('RoundStrings_title_math'),
    RoundKind.reading => Messages.text('RoundStrings_title_reading'),
  };

  static String gradeOption(int value) =>
      Messages.text('RoundStrings_gradeOption', values: {'value': value});
  static String roundOption(int number, [MathTopic? topic]) => switch (topic) {
    MathTopic.measurement => Messages.text(
      'RoundStrings_roundOption_measurement',
    ),
    MathTopic.geometry => Messages.text('RoundStrings_roundOption_geometry'),
    MathTopic.data => Messages.text('RoundStrings_roundOption_data'),
    null => Messages.text(
      'RoundStrings_roundOption_null',
      values: {'value': number + 1},
    ),
  };
  static String get example =>
      Messages.text('RoundStrings_example', channel: MessageChannel.help);
  static String get showDiagramText =>
      Messages.text('RoundStrings_showDiagramText');
  static String get hideDiagramText =>
      Messages.text('RoundStrings_hideDiagramText');
  static String chartMarks(
    int count, {
    MessageChannel channel = MessageChannel.ui,
  }) => count == 1
      ? Messages.text('RoundStrings_chartMarks', channel: channel)
      : Messages.text(
          'RoundStrings_chartMarks_2',
          values: {'count': count},
          channel: channel,
        );
  static String figureLetter(int index) => String.fromCharCode(65 + index);
  static String shapeDescription(RoundShape shape) => switch (shape) {
    RoundShape.circle => Messages.text('RoundStrings_shapeDescription_circle'),
    RoundShape.triangle => Messages.text(
      'RoundStrings_shapeDescription_triangle',
    ),
    RoundShape.square => Messages.text('RoundStrings_shapeDescription_square'),
    RoundShape.rectangle => Messages.text(
      'RoundStrings_shapeDescription_rectangle',
    ),
  };
  static String gridRow(int index, String row) => Messages.text(
    'RoundStrings_gridRow',
    values: {
      'value': index + 1,
      'value2': row
          .split('')
          .map(
            (cell) => cell == '1'
                ? Messages.text('RoundStrings_gridRow_2')
                : Messages.text('RoundStrings_gridRow_3'),
          )
          .join(', '),
    },
  );
  static String progress(RoundKind kind, int position, int length) =>
      Messages.text(
        'RoundStrings_progress',
        values: {
          'value': kind == RoundKind.math
              ? Messages.text('RoundStrings_progress_2')
              : Messages.text('RoundStrings_progress_3'),
          'value2': position + 1,
          'length': length,
        },
      );
  static String feedback(RoundFeedback result) => switch (result) {
    RoundFeedback.incomplete => Messages.text(
      'RoundStrings_feedback_incomplete',
    ),
    RoundFeedback.correct => Messages.text('RoundStrings_feedback_correct'),
    RoundFeedback.tryAgain => Messages.text('RoundStrings_feedback_tryAgain'),
    RoundFeedback.notSaved => Messages.text('RoundStrings_feedback_notSaved'),
  };
  static String equation(int first, String symbol, int second) =>
      '$first $symbol $second = ?';
  static String spokenEquation(
    MathRoundTask task, {
    MessageChannel channel = MessageChannel.ui,
  }) {
    final operator = switch (task.operation) {
      ArithmeticOperation.addition => Messages.text(
        'RoundStrings_operator_addition',
        channel: channel,
      ),
      ArithmeticOperation.subtraction => Messages.text(
        'RoundStrings_operator_subtraction',
        channel: channel,
      ),
      ArithmeticOperation.multiplication => Messages.text(
        'RoundStrings_operator_multiplication',
        channel: channel,
      ),
      ArithmeticOperation.division => Messages.text(
        'RoundStrings_operator_division',
        channel: channel,
      ),
    };
    return '${task.first} $operator ${task.second}';
  }

  static String arithmeticSpeech(
    MathRoundTask task,
    String? theme, {
    required bool includeEquation,
  }) => [
    task.taskCopy(theme),
    if (includeEquation)
      Messages.text(
        'RoundStrings_arithmeticSpeech',
        values: {
          'value': spokenEquation(task, channel: MessageChannel.instruction),
        },
        channel: MessageChannel.instruction,
      ),
  ].join(' ');

  static String topicSpeech(TopicRoundTask task) => [
    task.question,
    if (task.display case DataDisplay(
      :final heading,
      :final rows,
      :final unitsPerMark,
    )) ...[
      heading,
      for (final (label, amount) in rows)
        '${operandGroup(label, unitsPerMark == null ? amount : chartMarks(amount, channel: MessageChannel.instruction))}.',
    ],
    Messages.text(
      'RoundStrings_topicSpeech',
      values: {'value': task.choices.join(', ')},
      channel: MessageChannel.instruction,
    ),
  ].join(' ');

  static String operandGroup(String label, Object amount) => '$label: $amount';
  static String dotsSemantics(int count, int removed) =>
      '$count $dots${removed > 0 ? ', $removed $crossedOut' : ''}';
  static String blocksSemantics(int count, String name, int removed) =>
      '$count $name${removed > 0 ? ', $removed $crossedOut' : ''}';
  static String get jumps => Messages.text('RoundStrings_jumps');
  static String splittingTimes(int factor) => Messages.text(
    'RoundStrings_splittingTimes',
    values: {'factor': factor},
    channel: MessageChannel.help,
  );
  static String splittingShare(int divisor) => Messages.text(
    'RoundStrings_splittingShare',
    values: {'divisor': divisor},
    channel: MessageChannel.help,
  );
  static const unknown = '?';
  static String jumpLabel(int from, String sign, int distance, int? to) =>
      Messages.text(
        'RoundStrings_jumpLabel',
        values: {
          'start': start,
          'from': from,
          'sign': sign,
          'distance': distance,
          'value': to ?? Messages.text('RoundStrings_jumpLabel_2'),
        },
      );
  static String groupLabel(int part, String operator, int factor) =>
      '$part $operator $factor = $unknown';
  static String multiplicationHelp(int first, int second) => Messages.text(
    'RoundStrings_multiplicationHelp',
    values: {'first': first, 'second': second},
    channel: MessageChannel.help,
  );
  static String divisionHelp(int first, int second) => Messages.text(
    'RoundStrings_divisionHelp',
    values: {'first': first, 'second': second},
    channel: MessageChannel.help,
  );
}
