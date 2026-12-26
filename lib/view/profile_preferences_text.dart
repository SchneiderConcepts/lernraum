import '../model/messages.dart';
import '../model/profile_preferences.dart';

abstract final class ProfilePreferencesText {
  static String get languages =>
      Messages.text('ProfilePreferencesText_languages');
  static String get scope => Messages.text('ProfilePreferencesText_scope');
  static String get deviceScope =>
      Messages.text('ProfilePreferencesText_deviceScope');
  static String get uiLanguage =>
      Messages.text('ProfilePreferencesText_uiLanguage');
  static String get helpLanguage =>
      Messages.text('ProfilePreferencesText_helpLanguage');
  static String get guardianLanguage =>
      Messages.text('ProfilePreferencesText_guardianLanguage');
  static String get teachingLanguage =>
      Messages.text('ProfilePreferencesText_teachingLanguage');
  static String get curriculum =>
      Messages.text('ProfilePreferencesText_curriculum');
  static String get austrianCurriculum =>
      Messages.text('ProfilePreferencesText_austrianCurriculum');
  static String get contrast =>
      Messages.text('ProfilePreferencesText_contrast');
  static String get motion => Messages.text('ProfilePreferencesText_motion');
  static String get paletteTitle =>
      Messages.text('ProfilePreferencesText_paletteTitle');
  static String get showCompanion =>
      Messages.text('ProfilePreferencesText_showCompanion');
  static String get companionTips =>
      Messages.text('ProfilePreferencesText_companionTips');
  static String get systemAccessibility =>
      Messages.text('ProfilePreferencesText_systemAccessibility');

  static String language(PreferenceLanguage language) => switch (language) {
    PreferenceLanguage.austrianGerman => Messages.text(
      'ProfilePreferencesText_language_austrianGerman',
    ),
    PreferenceLanguage.turkish => Messages.text(
      'ProfilePreferencesText_language_turkish',
    ),
  };

  static String palette(PreferencePalette palette) => switch (palette) {
    PreferencePalette.forest => Messages.text('ProfilePreferencesText_forest'),
    PreferencePalette.slateBlue => Messages.text(
      'ProfilePreferencesText_slateBlue',
    ),
    PreferencePalette.sand => Messages.text('ProfilePreferencesText_sand'),
    PreferencePalette.lavender => Messages.text(
      'ProfilePreferencesText_lavender',
    ),
  };
}
