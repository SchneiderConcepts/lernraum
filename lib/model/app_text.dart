import 'messages.dart';

abstract final class AppText {
  static String get name => Messages.text('AppText_name');
  static String get display => Messages.text('AppText_display');
  static String get deviceTheme => Messages.text('AppText_deviceTheme');
  static String get lightTheme => Messages.text('AppText_lightTheme');
  static String get darkTheme => Messages.text('AppText_darkTheme');
  static String get displaySaveError =>
      Messages.text('AppText_displaySaveError');
  static String get textDisplayMenu => Messages.text('AppText_textDisplayMenu');
  static String get textDisplay => Messages.text('AppText_textDisplay');
  static String get textPreview => Messages.text('AppText_textPreview');
  static String get textSample => Messages.text('AppText_textSample');
  static String get textSize => Messages.text('AppText_textSize');
  static String get lineSpacing => Messages.text('AppText_lineSpacing');
  static String get letterSpacing => Messages.text('AppText_letterSpacing');
  static String get resetTextDisplay =>
      Messages.text('AppText_resetTextDisplay');
  static String textPercent(int value) =>
      Messages.ui == 'tr_TR' ? '%$value' : '$value %';
  static String letterPercent(int value) => '+${textPercent(value)}';
  static String get curriculum => Messages.text('AppText_curriculum');
  static String get mathCurriculum => Messages.text('AppText_mathCurriculum');
  static String get germanCurriculum =>
      Messages.text('AppText_germanCurriculum');
  static String get practice => Messages.text('AppText_practice');
  static String get mathRound => Messages.text('AppText_mathRound');
  static String get readingRound => Messages.text('AppText_readingRound');
  static String get workshops => Messages.text('AppText_workshops');
  static String get noReport => Messages.text('AppText_noReport');
  static String get draftError => Messages.text('AppText_draftError');
  static String get approve =>
      Messages.text('AppText_approve', channel: MessageChannel.guardian);
  static String get approvalError =>
      Messages.text('AppText_approvalError', channel: MessageChannel.guardian);
  static String get home => Messages.text('AppText_home');
  static String get profiles => Messages.text('AppText_profiles');
  static String get addProfile => Messages.text('AppText_addProfile');
  static String get profileName => Messages.text('AppText_profileName');
  static String get grade => Messages.text('AppText_grade');
  static String get cancel => Messages.text('AppText_cancel');
  static String get save => Messages.text('AppText_save');
  static String get loadError => Messages.text('AppText_loadError');
  static String get saveError => Messages.text('AppText_saveError');
  static String get number => Messages.text('AppText_number');
  static String get language => Messages.text('AppText_language');
  static String get instructions => Messages.text('AppText_instructions');
  static String get guardian => Messages.text('AppText_guardian');
  static String get privacyTitle => Messages.text('AppText_privacyTitle');
  static String get privacy => Messages.text('AppText_privacy');
  static String get enroll =>
      Messages.text('AppText_enroll', channel: MessageChannel.guardian);
  static String get enrollmentNotice => Messages.text(
    'AppText_enrollmentNotice',
    channel: MessageChannel.guardian,
  );
  static String get keepCode =>
      Messages.text('AppText_keepCode', channel: MessageChannel.guardian);
  static String get codeLabel =>
      Messages.text('AppText_codeLabel', channel: MessageChannel.guardian);
  static String get confirmCode =>
      Messages.text('AppText_confirmCode', channel: MessageChannel.guardian);
  static String get wrongConfirmation => Messages.text(
    'AppText_wrongConfirmation',
    channel: MessageChannel.guardian,
  );
  static String get unlock =>
      Messages.text('AppText_unlock', channel: MessageChannel.guardian);
  static String get lock =>
      Messages.text('AppText_lock', channel: MessageChannel.guardian);
  static String get denied =>
      Messages.text('AppText_denied', channel: MessageChannel.guardian);
  static String get noProfile =>
      Messages.text('AppText_noProfile', channel: MessageChannel.guardian);
  static String get noObservations =>
      Messages.text('AppText_noObservations', channel: MessageChannel.guardian);
  static String get observations =>
      Messages.text('AppText_observations', channel: MessageChannel.guardian);
  static String get reportIntro =>
      Messages.text('AppText_reportIntro', channel: MessageChannel.guardian);
  static String get supported =>
      Messages.text('AppText_supported', channel: MessageChannel.guardian);
  static String get correct =>
      Messages.text('AppText_correct', channel: MessageChannel.guardian);
  static String get needsPractice =>
      Messages.text('AppText_needsPractice', channel: MessageChannel.guardian);
  static String get math => Messages.text('AppText_math');
  static String get german => Messages.text('AppText_german');
  static String get guardianTitle =>
      Messages.text('AppText_guardian', channel: MessageChannel.guardian);
  static String get guardianCancel =>
      Messages.text('AppText_cancel', channel: MessageChannel.guardian);
  static String get guardianProfiles =>
      Messages.text('AppText_profiles', channel: MessageChannel.guardian);
  static String get guardianMath =>
      Messages.text('AppText_math', channel: MessageChannel.guardian);
  static String get guardianGerman =>
      Messages.text('AppText_german', channel: MessageChannel.guardian);

  static String gradeNumber(
    int value, {
    MessageChannel channel = MessageChannel.ui,
  }) => Messages.text(
    'AppText_gradeNumber',
    values: {'value': value},
    channel: channel,
  );
  static String profileLabel(
    String name,
    int grade,
    int? number, {
    MessageChannel channel = MessageChannel.ui,
  }) => [
    name,
    gradeNumber(grade, channel: channel),
    if (number != null)
      Messages.text(
        'AppText_profileLabel',
        values: {'number': number},
        channel: channel,
      ),
  ].join(' · ');
}
