import '../controller/workshop_controller.dart';
import '../model/messages.dart';
import '../model/number_task.dart';
import '../model/workshop_task.dart';

abstract final class WorkshopStrings {
  static String get mode => Messages.text('WorkshopStrings_mode');
  static String get numberRange => Messages.text('WorkshopStrings_numberRange');
  static String get grade => Messages.text('WorkshopStrings_grade');
  static String get task => Messages.text('WorkshopStrings_task');
  static String get representation =>
      Messages.text('WorkshopStrings_representation');
  static String get empty => Messages.text('WorkshopStrings_empty');
  static String get pause => Messages.text('WorkshopStrings_pause');
  static String get pauseTitle => Messages.text('WorkshopStrings_pauseTitle');
  static String get pauseBody => Messages.text('WorkshopStrings_pauseBody');
  static String get resume => Messages.text('WorkshopStrings_resume');
  static String get automatic => Messages.text('WorkshopStrings_automatic');
  static String get add => Messages.text('WorkshopStrings_add');
  static String get remove => Messages.text('WorkshopStrings_remove');
  static String get redo => Messages.text('WorkshopStrings_redo');
  static String get skip => Messages.text('WorkshopStrings_skip');
  static String get undo => Messages.text('WorkshopStrings_undo');
  static String get total => Messages.text('WorkshopStrings_total');
  static String get quantity => Messages.text('WorkshopStrings_quantity');
  static String get value => Messages.text('WorkshopStrings_value');
  static String get digit => Messages.text('WorkshopStrings_digit');
  static String get place => Messages.text('WorkshopStrings_place');
  static String get point => Messages.text('WorkshopStrings_point');
  static String get emptyPoint => Messages.text('WorkshopStrings_emptyPoint');
  static String get answer => Messages.text('WorkshopStrings_answer');
  static String get showHint =>
      Messages.text('WorkshopStrings_showHint', channel: MessageChannel.help);
  static String get hideHint =>
      Messages.text('WorkshopStrings_hideHint', channel: MessageChannel.help);
  static String get showExample => Messages.text(
    'WorkshopStrings_showExample',
    channel: MessageChannel.help,
  );
  static String get check => Messages.text('WorkshopStrings_check');
  static String get retry => Messages.text('WorkshopStrings_retry');
  static String get availableTiles =>
      Messages.text('WorkshopStrings_availableTiles');
  static String get answerTiles => Messages.text('WorkshopStrings_answerTiles');
  static String get pickTile => Messages.text('WorkshopStrings_pickTile');
  static String get clearTiles => Messages.text('WorkshopStrings_clearTiles');
  static String get readable => Messages.text('WorkshopStrings_readable');
  static String get stepCheck => Messages.text('WorkshopStrings_stepCheck');
  static String get optionalFoundation =>
      Messages.text('WorkshopStrings_optionalFoundation');
  static String get foundationPrompt => Messages.text(
    'WorkshopStrings_foundationPrompt',
    channel: MessageChannel.help,
  );
  static String get returnToTask =>
      Messages.text('WorkshopStrings_returnToTask');
  static String get bridgePrompt =>
      Messages.text('WorkshopStrings_bridgePrompt');
  static String get bridgeOpen => Messages.text('WorkshopStrings_bridgeOpen');
  static String get bridgeReturn =>
      Messages.text('WorkshopStrings_bridgeReturn');
  static String get bridgeIntro => Messages.text('WorkshopStrings_bridgeIntro');
  static const _materialKeys = [
    'WorkshopStrings_materials',
    'WorkshopStrings_materials_2',
    'WorkshopStrings_materials_3',
    'WorkshopStrings_materials_4',
    'WorkshopStrings_materials_5',
    'WorkshopStrings_materials_6',
    'WorkshopStrings_materials_7',
  ];

  static const _pluralMaterialKeys = [
    'WorkshopStrings_materials',
    'WorkshopStrings_materialsPlural_2',
    'WorkshopStrings_materialsPlural_3',
    'WorkshopStrings_materialsPlural_4',
    'WorkshopStrings_materialsPlural_5',
    'WorkshopStrings_materialsPlural_6',
    'WorkshopStrings_materialsPlural_7',
  ];

  static String _material(
    int level, {
    bool plural = false,
    MessageChannel channel = MessageChannel.ui,
  }) => Messages.text(
    (plural ? _pluralMaterialKeys : _materialKeys)[level],
    channel: channel,
  );

  static String materialCount(
    int level,
    int count, {
    MessageChannel channel = MessageChannel.ui,
  }) => '$count ${_material(level, plural: count != 1, channel: channel)}';

  static const _placeKeys = [
    'WorkshopStrings_places',
    'WorkshopStrings_places_2',
    'WorkshopStrings_places_3',
    'WorkshopStrings_places_4',
    'WorkshopStrings_places_5',
    'WorkshopStrings_places_6',
    'WorkshopStrings_places_7',
  ];

  static List<String> get places =>
      _placeKeys.map((key) => Messages.text(key)).toList();

  static String _instructionPlace(int level) =>
      Messages.text(_placeKeys[level], channel: MessageChannel.instruction);

  static List<String> get bundle => [
    Messages.text('WorkshopStrings_bundle'),
    Messages.text('WorkshopStrings_bundle_2'),
    Messages.text('WorkshopStrings_bundle_3'),
    Messages.text('WorkshopStrings_bundle_4'),
    Messages.text('WorkshopStrings_bundle_5'),
    Messages.text('WorkshopStrings_bundle_6'),
  ];
  static List<String> get unbundle => [
    '',
    Messages.text('WorkshopStrings_unbundle'),
    Messages.text('WorkshopStrings_unbundle_2'),
    Messages.text('WorkshopStrings_unbundle_3'),
    Messages.text('WorkshopStrings_unbundle_4'),
    Messages.text('WorkshopStrings_unbundle_5'),
    Messages.text('WorkshopStrings_unbundle_6'),
  ];

  static String title(WorkshopKind kind) => switch (kind) {
    WorkshopKind.number => Messages.text('WorkshopStrings_title_number'),
    WorkshopKind.language => Messages.text('WorkshopStrings_title_language'),
  };

  static String modeLabel(WorkshopMode mode) => switch (mode) {
    WorkshopMode.exploration => Messages.text(
      'WorkshopStrings_modeLabel_exploration',
    ),
    WorkshopMode.guided => Messages.text('WorkshopStrings_modeLabel_guided'),
    WorkshopMode.practice => Messages.text(
      'WorkshopStrings_modeLabel_practice',
    ),
    WorkshopMode.assessment => Messages.text(
      'WorkshopStrings_modeLabel_assessment',
    ),
  };

  static String modeDescription(WorkshopMode mode, WorkshopKind kind) =>
      switch (mode) {
        WorkshopMode.exploration =>
          kind == WorkshopKind.language
              ? Messages.text('WorkshopStrings_modeDescription_exploration')
              : Messages.text('WorkshopStrings_modeDescription_exploration_2'),
        WorkshopMode.guided => Messages.text(
          'WorkshopStrings_modeDescription_guided',
        ),
        WorkshopMode.practice => Messages.text(
          'WorkshopStrings_modeDescription_practice',
        ),
        WorkshopMode.assessment => Messages.text(
          'WorkshopStrings_modeDescription_assessment',
        ),
      };

  static String representationLabel(NumberRepresentation representation) =>
      switch (representation) {
        NumberRepresentation.boxes => Messages.text(
          'WorkshopStrings_representationLabel_boxes',
        ),
        NumberRepresentation.field => Messages.text(
          'WorkshopStrings_representationLabel_field',
        ),
        NumberRepresentation.line => Messages.text(
          'WorkshopStrings_representationLabel_line',
        ),
        NumberRepresentation.placeTable => Messages.text(
          'WorkshopStrings_representationLabel_placeTable',
        ),
        NumberRepresentation.symbolic => Messages.text(
          'WorkshopStrings_representationLabel_symbolic',
        ),
        NumberRepresentation.dienes => Messages.text(
          'WorkshopStrings_representationLabel_dienes',
        ),
      };

  static String numberTaskLabel(NumberTask task) => switch (task.operation) {
    NumberActivity.quantity => Messages.text(
      'WorkshopStrings_numberTaskLabel_quantity',
    ),
    NumberActivity.decomposition => Messages.text(
      'WorkshopStrings_numberTaskLabel_decomposition',
    ),
    NumberActivity.bundle => Messages.text(
      'WorkshopStrings_numberTaskLabel_bundle',
    ),
    NumberActivity.unbundle => Messages.text(
      'WorkshopStrings_numberTaskLabel_unbundle',
    ),
    NumberActivity.place => Messages.text(
      'WorkshopStrings_numberTaskLabel_place',
    ),
    NumberActivity.build => Messages.text(
      'WorkshopStrings_numberTaskLabel_build',
    ),
    NumberActivity.predecessor => Messages.text(
      'WorkshopStrings_numberTaskLabel_predecessor',
    ),
    NumberActivity.successor => Messages.text(
      'WorkshopStrings_numberTaskLabel_successor',
    ),
    NumberActivity.compare => Messages.text(
      'WorkshopStrings_numberTaskLabel_compare',
    ),
    NumberActivity.sequence => Messages.text(
      'WorkshopStrings_numberTaskLabel_sequence',
    ),
    NumberActivity.nextTen => Messages.text(
      'WorkshopStrings_numberTaskLabel_nextTen',
    ),
    NumberActivity.nextHundred => Messages.text(
      'WorkshopStrings_numberTaskLabel_nextHundred',
    ),
  };

  static String numberPrompt(NumberTask task) => switch (task.operation) {
    NumberActivity.quantity => Messages.text(
      'WorkshopStrings_numberPrompt_quantity',
      channel: MessageChannel.instruction,
    ),
    NumberActivity.decomposition => Messages.text(
      'WorkshopStrings_numberPrompt_decomposition',
      values: {'value': task.value, 'part': task.part},
      channel: MessageChannel.instruction,
    ),
    NumberActivity.bundle => Messages.text(
      'WorkshopStrings_numberPrompt_bundle',
      values: {'value': _instructionPlace(task.part!)},
      channel: MessageChannel.instruction,
    ),
    NumberActivity.unbundle => Messages.text(
      'WorkshopStrings_numberPrompt_unbundle',
      values: {
        'value': _material(task.part!, channel: MessageChannel.instruction),
      },
      channel: MessageChannel.instruction,
    ),
    NumberActivity.place => Messages.text(
      'WorkshopStrings_numberPrompt_place',
      values: {'value': task.value, 'value2': _instructionPlace(task.part!)},
      channel: MessageChannel.instruction,
    ),
    NumberActivity.build => Messages.text(
      'WorkshopStrings_numberPrompt_build',
      values: {'value': task.value},
      channel: MessageChannel.instruction,
    ),
    NumberActivity.predecessor => Messages.text(
      'WorkshopStrings_numberPrompt_predecessor',
      values: {'value': task.value},
      channel: MessageChannel.instruction,
    ),
    NumberActivity.successor => Messages.text(
      'WorkshopStrings_numberPrompt_successor',
      values: {'value': task.value},
      channel: MessageChannel.instruction,
    ),
    NumberActivity.compare => Messages.text(
      'WorkshopStrings_numberPrompt_compare',
      values: {'value': task.value, 'part': task.part},
      channel: MessageChannel.instruction,
    ),
    NumberActivity.sequence => Messages.text(
      'WorkshopStrings_numberPrompt_sequence',
      values: {'value': task.sequenceStart.join(', ')},
      channel: MessageChannel.instruction,
    ),
    NumberActivity.nextTen => Messages.text(
      'WorkshopStrings_numberPrompt_nextTen',
      values: {'value': task.value},
      channel: MessageChannel.instruction,
    ),
    NumberActivity.nextHundred => Messages.text(
      'WorkshopStrings_numberPrompt_nextHundred',
      values: {'value': task.value},
      channel: MessageChannel.instruction,
    ),
  };

  static String numberHelp(
    NumberActivity operation, {
    required bool example,
    required int dotsPerRow,
    int? part,
  }) {
    return switch ((operation, example)) {
      (NumberActivity.quantity, false) => Messages.text(
        'WorkshopStrings_numberHelp_quantity_false',
        values: {'dotsPerRow': dotsPerRow},
        channel: MessageChannel.help,
      ),
      (NumberActivity.quantity, true) =>
        dotsPerRow == 10
            ? Messages.text(
                'WorkshopStrings_numberHelp_quantity_true',
                channel: MessageChannel.instruction,
              )
            : Messages.text(
                'WorkshopStrings_numberHelp_quantity_true_2',
                channel: MessageChannel.instruction,
              ),
      (NumberActivity.decomposition, false) => Messages.text(
        'WorkshopStrings_numberHelp_decomposition_false',
        channel: MessageChannel.help,
      ),
      (NumberActivity.decomposition, true) => Messages.text(
        'WorkshopStrings_numberHelp_decomposition_true',
        channel: MessageChannel.instruction,
      ),
      (NumberActivity.bundle, false) => Messages.text(
        'WorkshopStrings_numberHelp_bundle_false',
        channel: MessageChannel.help,
      ),
      (NumberActivity.bundle, true) => Messages.text(
        'WorkshopStrings_numberHelp_bundle_true',
        values: {
          'value': materialCount(
            part ?? 0,
            10,
            channel: MessageChannel.instruction,
          ),
          'value2': _material(
            (part ?? 0) + 1,
            channel: MessageChannel.instruction,
          ),
        },
        channel: MessageChannel.instruction,
      ),
      (NumberActivity.unbundle, false) => Messages.text(
        'WorkshopStrings_numberHelp_unbundle_false',
        channel: MessageChannel.help,
      ),
      (NumberActivity.unbundle, true) => Messages.text(
        'WorkshopStrings_numberHelp_unbundle_true',
        values: {
          'value': _material(part ?? 1, channel: MessageChannel.instruction),
          'value2': materialCount(
            (part ?? 1) - 1,
            10,
            channel: MessageChannel.instruction,
          ),
        },
        channel: MessageChannel.instruction,
      ),
      (NumberActivity.place, false) => Messages.text(
        'WorkshopStrings_numberHelp_place_false',
        channel: MessageChannel.help,
      ),
      (NumberActivity.place, true) => Messages.text(
        'WorkshopStrings_numberHelp_place_true',
        channel: MessageChannel.instruction,
      ),
      (NumberActivity.build, false) => Messages.text(
        'WorkshopStrings_numberHelp_build_false',
        channel: MessageChannel.help,
      ),
      (NumberActivity.build, true) => Messages.text(
        'WorkshopStrings_numberHelp_build_true',
        channel: MessageChannel.instruction,
      ),
      (NumberActivity.predecessor, false) => Messages.text(
        'WorkshopStrings_numberHelp_predecessor_false',
        channel: MessageChannel.help,
      ),
      (NumberActivity.predecessor, true) => Messages.text(
        'WorkshopStrings_numberHelp_predecessor_true',
        channel: MessageChannel.instruction,
      ),
      (NumberActivity.successor, false) => Messages.text(
        'WorkshopStrings_numberHelp_successor_false',
        channel: MessageChannel.help,
      ),
      (NumberActivity.successor, true) => Messages.text(
        'WorkshopStrings_numberHelp_successor_true',
        channel: MessageChannel.instruction,
      ),
      (NumberActivity.compare, false) => Messages.text(
        'WorkshopStrings_numberHelp_compare_false',
        channel: MessageChannel.help,
      ),
      (NumberActivity.compare, true) => Messages.text(
        'WorkshopStrings_numberHelp_compare_true',
        channel: MessageChannel.instruction,
      ),
      (NumberActivity.sequence, false) => Messages.text(
        'WorkshopStrings_numberHelp_sequence_false',
        channel: MessageChannel.help,
      ),
      (NumberActivity.sequence, true) => Messages.text(
        'WorkshopStrings_numberHelp_sequence_true',
        channel: MessageChannel.instruction,
      ),
      (NumberActivity.nextTen, false) => Messages.text(
        'WorkshopStrings_numberHelp_nextTen_false',
        channel: MessageChannel.help,
      ),
      (NumberActivity.nextTen, true) => Messages.text(
        'WorkshopStrings_numberHelp_nextTen_true',
        channel: MessageChannel.instruction,
      ),
      (NumberActivity.nextHundred, false) => Messages.text(
        'WorkshopStrings_numberHelp_nextHundred_false',
        channel: MessageChannel.help,
      ),
      (NumberActivity.nextHundred, true) => Messages.text(
        'WorkshopStrings_numberHelp_nextHundred_true',
        channel: MessageChannel.instruction,
      ),
    };
  }

  static String feedback(WorkshopFeedback status) => switch (status) {
    WorkshopFeedback.incomplete => Messages.text(
      'WorkshopStrings_feedback_incomplete',
    ),
    WorkshopFeedback.correct => Messages.text(
      'WorkshopStrings_feedback_correct',
    ),
    WorkshopFeedback.incorrect => Messages.text(
      'WorkshopStrings_feedback_incorrect',
    ),
    WorkshopFeedback.notSaved => Messages.text(
      'WorkshopStrings_feedback_notSaved',
    ),
  };

  static String numberScope(int maximum) => maximum == 1000000
      ? Messages.text('WorkshopStrings_numberScope')
      : Messages.text(
          'WorkshopStrings_numberScope_2',
          values: {'maximum': maximum},
        );
  static String get numberDrag => Messages.text('WorkshopStrings_numberDrag');
  static String numberExchange(int tier, {required bool opening}) {
    final smaller = places[tier - 1];
    final larger = tier == places.length - 1
        ? Messages.text('WorkshopStrings_larger')
        : places[tier];
    return opening
        ? Messages.text(
            'WorkshopStrings_numberExchange',
            values: {'larger': larger, 'smaller': smaller},
          )
        : Messages.text(
            'WorkshopStrings_numberExchange_2',
            values: {'smaller': smaller, 'larger': larger},
          );
  }

  static String gradeScope(int grade) =>
      Messages.text('WorkshopStrings_gradeScope', values: {'grade': grade});
  static String get noDienesBlocks =>
      Messages.text('WorkshopStrings_noDienesBlocks');
  static String numberHouseLabel(int total, int first, int? second) =>
      second == null
      ? Messages.text(
          'WorkshopStrings_numberHouseLabel',
          values: {'total': total, 'first': first},
        )
      : Messages.text(
          'WorkshopStrings_numberHouseLabel_2',
          values: {'total': total, 'first': first, 'second': second},
        );
  static String boardTotal(int amount) => '$total $amount';
  static String morePieces(int count) =>
      Messages.text('WorkshopStrings_morePieces', values: {'count': count});
  static String fieldTitle(int capacity) => Messages.text(
    'WorkshopStrings_fieldTitle',
    values: {'capacity': capacity},
  );
  static String completedFields(int count) => Messages.text(
    'WorkshopStrings_completedFields',
    values: {'count': count},
  );
  static String fieldRow(int row, String cells) => Messages.text(
    'WorkshopStrings_fieldRow',
    values: {'row': row, 'cells': cells},
  );
  static String linePosition(int value) =>
      Messages.text('WorkshopStrings_linePosition', values: {'value': value});
  static String orderedStep(int step) =>
      Messages.text('WorkshopStrings_orderedStep', values: {'step': step});
  static String addTile(String text) =>
      Messages.text('WorkshopStrings_addTile', values: {'text': text});
  static String removeTile(String text) =>
      Messages.text('WorkshopStrings_removeTile', values: {'text': text});
  static String previousTile(String text) =>
      Messages.text('WorkshopStrings_previousTile', values: {'text': text});
  static String nextTile(String text) =>
      Messages.text('WorkshopStrings_nextTile', values: {'text': text});
}
