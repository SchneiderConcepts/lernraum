import '../controller/language_foundations_controller.dart';
import '../model/language_foundations.dart';
import '../model/messages.dart';

abstract final class LanguageFoundationsText {
  static String get open => Messages.text('LanguageFoundations_open');
  static String get title => Messages.text('LanguageFoundations_title');
  static String get topic => Messages.text('LanguageFoundations_topic');
  static String topicLabel(FoundationTopic topic) => switch (topic) {
    FoundationTopic.sounds => Messages.text('LanguageFoundations_sounds'),
    FoundationTopic.syllables => Messages.text('LanguageFoundations_syllables'),
    FoundationTopic.wordFamilies => Messages.text(
      'LanguageFoundations_wordFamilies',
    ),
    FoundationTopic.listening => Messages.text('LanguageFoundations_listening'),
  };

  static String stage(FoundationPhase phase) => switch (phase) {
    FoundationPhase.study => Messages.text('LanguageFoundations_study'),
    FoundationPhase.choose => Messages.text('LanguageFoundations_choose'),
    FoundationPhase.feedback => Messages.text('LanguageFoundations_feedback'),
  };

  static String get showCards => Messages.text('LanguageFoundations_showCards');
  static String get hideCards => Messages.text('LanguageFoundations_hideCards');
  static String get question => Messages.text('LanguageFoundations_question');
  static String get check => Messages.text('LanguageFoundations_check');
  static String get retry => Messages.text('LanguageFoundations_retry');
  static String get next => Messages.text('LanguageFoundations_next');
  static String get finish => Messages.text('LanguageFoundations_finish');
  static String get topics => Messages.text('LanguageFoundations_topics');
}
