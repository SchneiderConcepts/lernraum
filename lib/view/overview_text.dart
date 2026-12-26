import '../model/messages.dart';

abstract final class OverviewText {
  static String get archive =>
      Messages.text('Overview_archive', channel: MessageChannel.guardian);
  static String get back =>
      Messages.text('Overview_back', channel: MessageChannel.guardian);
  static String get archiveInfo =>
      Messages.text('Overview_archiveInfo', channel: MessageChannel.guardian);
  static String archiveName(Object n, Object date) => Messages.text(
    'Overview_archiveName',
    values: {'n': n, 'date': date},
    channel: MessageChannel.guardian,
  );
  static String get archiveFailed =>
      Messages.text('Overview_archiveFailed', channel: MessageChannel.guardian);
  static String get archiveEmpty =>
      Messages.text('Overview_archiveEmpty', channel: MessageChannel.guardian);
  static String get archiveHint =>
      Messages.text('Overview_archiveHint', channel: MessageChannel.guardian);
  static String get recovery =>
      Messages.text('Overview_recovery', channel: MessageChannel.guardian);
  static String get first =>
      Messages.text('Overview_first', channel: MessageChannel.guardian);
  static String get early =>
      Messages.text('Overview_early', channel: MessageChannel.guardian);
  static String get earlyInfo =>
      Messages.text('Overview_earlyInfo', channel: MessageChannel.guardian);
  static String get assisted =>
      Messages.text('Overview_assisted', channel: MessageChannel.guardian);
  static String get assistedInfo =>
      Messages.text('Overview_assistedInfo', channel: MessageChannel.guardian);
  static String get details =>
      Messages.text('Overview_details', channel: MessageChannel.guardian);
  static String counts(Object total, Object solo, Object help, Object wrong) =>
      Messages.text(
        'Overview_counts',
        values: {'total': total, 'solo': solo, 'help': help, 'wrong': wrong},
        channel: MessageChannel.guardian,
      );
  static String single(Object result) => Messages.text(
    'Overview_single',
    values: {'result': result},
    channel: MessageChannel.guardian,
  );
  static String get solo =>
      Messages.text('Overview_solo', channel: MessageChannel.guardian);
  static String get open =>
      Messages.text('Overview_open', channel: MessageChannel.guardian);
  static String get basis =>
      Messages.text('Overview_basis', channel: MessageChannel.guardian);
  static String get help =>
      Messages.text('Overview_help', channel: MessageChannel.guardian);
  static String get helpNote =>
      Messages.text('Overview_helpNote', channel: MessageChannel.guardian);
  static String helpNumbers(Object used, Object answered, Object correct) =>
      Messages.text(
        'Overview_helpNumbers',
        values: {'used': used, 'answered': answered, 'correct': correct},
        channel: MessageChannel.guardian,
      );
  static String get curriculum =>
      Messages.text('Overview_curriculum', channel: MessageChannel.guardian);
  static String goals(Object done, Object all) => Messages.text(
    'Overview_goals',
    values: {'done': done, 'all': all},
    channel: MessageChannel.guardian,
  );
  static String get patterns =>
      Messages.text('Overview_patterns', channel: MessageChannel.guardian);
  static String recent(Object date) => Messages.text(
    'Overview_recent',
    values: {'date': date},
    channel: MessageChannel.guardian,
  );
  static String get empty =>
      Messages.text('Overview_empty', channel: MessageChannel.guardian);
  static String get noOpen =>
      Messages.text('Overview_noOpen', channel: MessageChannel.guardian);
  static String get place =>
      Messages.text('Overview_place', channel: MessageChannel.guardian);
  static String get add =>
      Messages.text('Overview_add', channel: MessageChannel.guardian);
  static String get times =>
      Messages.text('Overview_times', channel: MessageChannel.guardian);
  static String get divide =>
      Messages.text('Overview_divide', channel: MessageChannel.guardian);
}
