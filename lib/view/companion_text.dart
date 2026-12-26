import '../model/companion_identity.dart';
import '../model/messages.dart';
import '../services/learning_companion.dart';

abstract final class CompanionText {
  static String get open => Messages.text('CompanionText_open');
  static String get close => Messages.text('CompanionText_close');
  static String get openTips => Messages.text('CompanionText_openTips');
  static String get closeTips => Messages.text('CompanionText_closeTips');
  static String get localTip =>
      Messages.text('CompanionText_localTip', channel: MessageChannel.help);
  static String get personalize => Messages.text('CompanionText_personalize');
  static String get introduction => Messages.text('CompanionText_introduction');
  static String get chooseAnimal => Messages.text('CompanionText_chooseAnimal');
  static String get chooseName => Messages.text('CompanionText_chooseName');
  static String get reset => Messages.text('CompanionText_reset');
  static String get saveError => Messages.text('CompanionText_saveError');
  static String animal(CompanionAnimal animal) => switch (animal) {
    CompanionAnimal.fox => Messages.text(
      'CompanionText_animal_fox',
      channel: MessageChannel.help,
    ),
    CompanionAnimal.owl => Messages.text(
      'CompanionText_animal_owl',
      channel: MessageChannel.help,
    ),
    CompanionAnimal.rabbit => Messages.text(
      'CompanionText_animal_rabbit',
      channel: MessageChannel.help,
    ),
    CompanionAnimal.turtle => Messages.text(
      'CompanionText_animal_turtle',
      channel: MessageChannel.help,
    ),
  };
  static String name(CompanionName name) => switch (name) {
    CompanionName.schnips => Messages.text(
      'CompanionText_name_schnips',
      channel: MessageChannel.help,
    ),
    CompanionName.knopf => Messages.text(
      'CompanionText_name_knopf',
      channel: MessageChannel.help,
    ),
    CompanionName.krumsel => Messages.text(
      'CompanionText_name_krumsel',
      channel: MessageChannel.help,
    ),
    CompanionName.wusel => Messages.text(
      'CompanionText_name_wusel',
      channel: MessageChannel.help,
    ),
    CompanionName.floeckchen => Messages.text(
      'CompanionText_name_floeckchen',
      channel: MessageChannel.help,
    ),
    CompanionName.purzel => Messages.text(
      'CompanionText_name_purzel',
      channel: MessageChannel.help,
    ),
    CompanionName.pupsgesicht => Messages.text(
      'CompanionText_name_pupsgesicht',
      channel: MessageChannel.help,
    ),
    CompanionName.kicherknopf => Messages.text(
      'CompanionText_name_kicherknopf',
      channel: MessageChannel.help,
    ),
  };
  static String identity(CompanionIdentity identity) =>
      '${name(identity.name)} · ${animal(identity.animal)}';
  static String get hint =>
      Messages.text('CompanionText_hint', channel: MessageChannel.help);
  static String get plan =>
      Messages.text('CompanionText_plan', channel: MessageChannel.help);
  static String get check =>
      Messages.text('CompanionText_check', channel: MessageChannel.help);
  static String get next =>
      Messages.text('CompanionText_next', channel: MessageChannel.help);
  static String get back =>
      Messages.text('CompanionText_back', channel: MessageChannel.help);
  static String get ready =>
      Messages.text('CompanionText_ready', channel: MessageChannel.help);
  static List<String> get earlyPlan => [
    Messages.text('CompanionText_earlyPlan', channel: MessageChannel.help),
    Messages.text('CompanionText_earlyPlan_2', channel: MessageChannel.help),
    Messages.text('CompanionText_earlyPlan_3', channel: MessageChannel.help),
  ];
  static List<String> get reflectionPlan => [
    Messages.text('CompanionText_reflectionPlan', channel: MessageChannel.help),
    Messages.text(
      'CompanionText_reflectionPlan_2',
      channel: MessageChannel.help,
    ),
    Messages.text(
      'CompanionText_reflectionPlan_3',
      channel: MessageChannel.help,
    ),
  ];
  static String get reviewIdea =>
      Messages.text('CompanionText_reviewIdea', channel: MessageChannel.help);
  static String get example =>
      Messages.text('CompanionText_example', channel: MessageChannel.help);
  static String get pauseQuestion => Messages.text(
    'CompanionText_pauseQuestion',
    channel: MessageChannel.help,
  );
  static String get pausePlan =>
      Messages.text('CompanionText_pausePlan', channel: MessageChannel.help);
  static String get choseStep =>
      Messages.text('CompanionText_choseStep', channel: MessageChannel.help);
  static String get privacyQuestion => Messages.text(
    'CompanionText_privacyQuestion',
    channel: MessageChannel.help,
  );
  static String get trustedPerson => Messages.text(
    'CompanionText_trustedPerson',
    channel: MessageChannel.help,
  );
  static String get label => Messages.text('CompanionText_label');
  static String prompt(Strategy strategy) => switch (strategy) {
    Strategy.inspect => Messages.text(
      'CompanionText_prompt_inspect',
      channel: MessageChannel.help,
    ),
    Strategy.compare => Messages.text(
      'CompanionText_prompt_compare',
      channel: MessageChannel.help,
    ),
    Strategy.breakDown => Messages.text(
      'CompanionText_prompt_breakDown',
      channel: MessageChannel.help,
    ),
    Strategy.explain => Messages.text(
      'CompanionText_prompt_explain',
      channel: MessageChannel.help,
    ),
    Strategy.pause => Messages.text(
      'CompanionText_prompt_pause',
      channel: MessageChannel.help,
    ),
  };
  static String success(String activity) => switch (activity) {
    'quantity' => Messages.text(
      'CompanionText_success_quantity',
      channel: MessageChannel.help,
    ),
    'bundle' || 'unbundle' => Messages.text(
      'CompanionText_success_bundle_unbundle',
      channel: MessageChannel.help,
    ),
    'place' => Messages.text(
      'CompanionText_success_place',
      channel: MessageChannel.help,
    ),
    'decomposition' => Messages.text(
      'CompanionText_success_decomposition',
      channel: MessageChannel.help,
    ),
    'words' || 'letters' || 'syllables' => Messages.text(
      'CompanionText_success_words_letters_syllables',
      channel: MessageChannel.help,
    ),
    'sentences' => Messages.text(
      'CompanionText_success_sentences',
      channel: MessageChannel.help,
    ),
    'instructions' => Messages.text(
      'CompanionText_success_instructions',
      channel: MessageChannel.help,
    ),
    'reading' || 'stories' => Messages.text(
      'CompanionText_success_reading_stories',
      channel: MessageChannel.help,
    ),
    'spelling' => Messages.text(
      'CompanionText_success_spelling',
      channel: MessageChannel.help,
    ),
    _ => Messages.text('CompanionText_success'),
  };
  static String get story => Messages.text('CompanionText_story');
  static String get writing => Messages.text('CompanionText_writing');
  static String get review => Messages.text('CompanionText_review');
  static String get discuss => Messages.text('CompanionText_discuss');
}
