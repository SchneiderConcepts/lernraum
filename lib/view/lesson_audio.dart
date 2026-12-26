import '../model/curriculum.dart';
import '../model/messages.dart';

/// The offline voice reads German instruction copy regardless of menu language.
abstract final class LessonAudio {
  static String _say(String key) =>
      Messages.text(key, channel: MessageChannel.instruction);
  static String get prompt => _say('Listen_prompt');
  static String get focus => _say('Listen_focus');
  static String action(CurriculumTaskKind kind) => switch (kind) {
    CurriculumTaskKind.order => _say('Listen_sort'),
    CurriculumTaskKind.number => _say('Listen_number'),
    _ => _say('Listen_choose'),
  };
  static String feedback(bool success, bool incomplete, [String? detail]) => [
    if (success)
      _say('Listen_answer')
    else if (incomplete)
      _say('Listen_incomplete')
    else
      _say('Listen_retry'),
    if (detail != null) detail,
  ].join(' ');
}
