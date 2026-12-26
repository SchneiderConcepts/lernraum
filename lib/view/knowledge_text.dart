import '../model/messages.dart';

abstract final class KnowledgeText {
  static String get title =>
      Messages.text('KnowledgeText_title', channel: MessageChannel.guardian);
  static String get error =>
      Messages.text('KnowledgeText_error', channel: MessageChannel.guardian);
  static String get approved =>
      Messages.text('KnowledgeText_approved', channel: MessageChannel.guardian);
  static String get pending =>
      Messages.text('KnowledgeText_pending', channel: MessageChannel.guardian);
  static String get scope =>
      Messages.text('KnowledgeText_scope', channel: MessageChannel.guardian);
  static String get knowledge => Messages.text(
    'KnowledgeText_knowledge',
    channel: MessageChannel.guardian,
  );
  static String get general =>
      Messages.text('KnowledgeText_general', channel: MessageChannel.guardian);
  static String get importTitle => Messages.text(
    'KnowledgeText_importTitle',
    channel: MessageChannel.guardian,
  );
  static String get importField => Messages.text(
    'KnowledgeText_importField',
    channel: MessageChannel.guardian,
  );
  static String get importAction => Messages.text(
    'KnowledgeText_importAction',
    channel: MessageChannel.guardian,
  );
  static String get importFailed => Messages.text(
    'KnowledgeText_importFailed',
    channel: MessageChannel.guardian,
  );
  static String get installed => Messages.text(
    'KnowledgeText_installed',
    channel: MessageChannel.guardian,
  );
  static String get sources =>
      Messages.text('KnowledgeText_sources', channel: MessageChannel.guardian);

  static String revision(int value) => Messages.text(
    'KnowledgeText_revision',
    values: {'value': value},
    channel: MessageChannel.guardian,
  );
  static String grades(List<int> values) => Messages.text(
    'KnowledgeText_grades',
    values: {'value': values.join(', ')},
    channel: MessageChannel.guardian,
  );
  static String accessed(String value) => Messages.text(
    'KnowledgeText_accessed',
    values: {'value': value},
    channel: MessageChannel.guardian,
  );
}
