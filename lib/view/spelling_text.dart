import '../model/messages.dart';
import '../model/spelling_notebook.dart';
import '../model/spelling_practice.dart';

abstract final class SpellingText {
  static String get open => Messages.text('SpellingText_open');
  static String get notebook => Messages.text('SpellingText_notebook');
  static String get exercises => Messages.text('SpellingText_exercises');
  static String get rules => Messages.text('SpellingText_rules');
  static String get entries => Messages.text('SpellingText_entries');
  static String get empty => Messages.text('SpellingText_empty');
  static String get full => Messages.text('SpellingText_full');
  static String get addReminder => Messages.text('SpellingText_addReminder');
  static String get addWord => Messages.text('SpellingText_addWord');
  static String get edit => Messages.text('SpellingText_edit');
  static String get remove => Messages.text('SpellingText_remove');
  static String get removeQuestion =>
      Messages.text('SpellingText_removeQuestion');
  static String get save => Messages.text('SpellingText_save');
  static String get cancel => Messages.text('SpellingText_cancel');
  static String get changeError => Messages.text('SpellingText_changeError');
  static String get invalidReminder =>
      Messages.text('SpellingText_invalidReminder');
  static String get invalidWord => Messages.text('SpellingText_invalidWord');
  static String get personalWordsEmpty =>
      Messages.text('SpellingText_personalWordsEmpty');
  static String get answer => Messages.text('SpellingText_answer');
  static String get compare => Messages.text('SpellingText_compare');
  static String get correct => Messages.text('SpellingText_correct');
  static String get retry => Messages.text('SpellingText_retry');
  static String get attempt => Messages.text('SpellingText_attempt');
  static String get solution => Messages.text('SpellingText_solution');
  static String get showSolution => Messages.text('SpellingText_showSolution');
  static String get hide => Messages.text('SpellingText_hide');
  static String get reveal => Messages.text('SpellingText_reveal');
  static String get next => Messages.text('SpellingText_next');
  static String get covered => Messages.text('SpellingText_covered');
  static String get gap =>
      Messages.text('SpellingText_gap', channel: MessageChannel.instruction);

  static const ruleKeys = [
    'SpellingText_ruleCk',
    'SpellingText_ruleTz',
    'SpellingText_ruleConsonantCkTz',
    'SpellingText_ruleDouble',
    'SpellingText_ruleCase',
  ];

  static String rule(String key) =>
      Messages.text(key, channel: MessageChannel.help);

  static String difference(SpellingDifference difference) {
    final key = switch (difference.kind) {
      SpellingDifferenceKind.character => 'SpellingText_hintCharacter',
      SpellingDifferenceKind.capitalization =>
        'SpellingText_hintCapitalization',
      SpellingDifferenceKind.doubleConsonant => 'SpellingText_hintDouble',
    };
    return Messages.text(
      key,
      values: {'position': difference.position},
      channel: MessageChannel.help,
    );
  }

  static String entryKind(SpellingEntryKind kind) => switch (kind) {
    SpellingEntryKind.reminder => Messages.text('SpellingText_reminder'),
    SpellingEntryKind.word => Messages.text('SpellingText_word'),
  };

  static String mode(SpellingMode mode) => switch (mode) {
    SpellingMode.copy => Messages.text('SpellingText_copy'),
    SpellingMode.missingLetters => Messages.text('SpellingText_missingLetters'),
    SpellingMode.doubleConsonants => Messages.text(
      'SpellingText_doubleConsonants',
    ),
    SpellingMode.capitalization => Messages.text('SpellingText_capitalization'),
    SpellingMode.ownWords => Messages.text('SpellingText_ownWords'),
  };

  static String instruction(SpellingMode mode) => switch (mode) {
    SpellingMode.copy || SpellingMode.ownWords => Messages.text(
      'SpellingText_copyInstruction',
      channel: MessageChannel.help,
    ),
    SpellingMode.missingLetters ||
    SpellingMode.doubleConsonants => Messages.text(
      'SpellingText_gapInstruction',
      channel: MessageChannel.help,
    ),
    SpellingMode.capitalization => Messages.text(
      'SpellingText_capitalizationInstruction',
      channel: MessageChannel.help,
    ),
  };
}
