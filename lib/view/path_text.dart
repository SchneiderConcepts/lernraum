import '../model/messages.dart';

abstract final class PathText {
  static String get learn => Messages.text('PathText_learn');
  static String get explain => Messages.text('PathText_explain');
  static String get transfer => Messages.text('PathText_transfer');
  static String get transferReview => Messages.text('PathText_transferReview');
  static String get apply => Messages.text('PathText_apply');
  static String get reflect => Messages.text('PathText_reflect');
  static String get foundation => Messages.text('PathText_foundation');
  static String get swap => Messages.text('PathText_swap');
  static String get tip =>
      Messages.text('PathText_tip', channel: MessageChannel.help);
  static String get switchTip =>
      Messages.text('PathText_switchTip', channel: MessageChannel.help);
  static String get recall => Messages.text('PathText_recall');
  static String get recommend => Messages.text('PathText_recommend');
  static String get practise => Messages.text('PathText_practise');
  static String get returnTask => Messages.text('PathText_returnTask');
  static String get check => Messages.text('PathText_check');
  static String get correct => Messages.text('PathText_correct');
  static String get wrong => Messages.text('PathText_wrong');
  static String get think =>
      Messages.text('PathText_think', channel: MessageChannel.help);
  static String get more => Messages.text('PathText_more');
  static String get repeat => Messages.text('PathText_repeat');
  static String get link => Messages.text('PathText_link');
  static String get practiceLink => Messages.text('PathText_practiceLink');
  static String get tryStep => Messages.text('PathText_tryStep');
  static String get chooseReason => Messages.text('PathText_chooseReason');
  static String get reason => Messages.text('PathText_reason');
  static String get original => Messages.text('PathText_original');
  static String get answerFits => Messages.text('PathText_answerFits');
  static String get reasonFits => Messages.text('PathText_reasonFits');
  static String get saveIssue => Messages.text('PathText_saveIssue');
  static String get reportLabel =>
      Messages.text('PathText_apply', channel: MessageChannel.guardian);
}
