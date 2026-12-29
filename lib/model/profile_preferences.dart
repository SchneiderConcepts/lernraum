import 'text_preferences.dart';

enum PreferenceLanguage {
  austrianGerman('de_AT'),
  turkish('tr_TR');

  const PreferenceLanguage(this.tag);
  final String tag;

  static PreferenceLanguage? parse(Object? source) =>
      values.where((language) => language.tag == source).firstOrNull;
}

enum PreferenceTheme { system, light, dark }

enum NarrationMode {
  firstGrade,
  always,
  manual;

  bool startsFor(int? grade) =>
      this == always || (this == firstGrade && grade == 1);
}

enum PreferencePalette {
  forest,
  slateBlue,
  sand,
  lavender;

  static PreferencePalette? parse(Object? raw) =>
      values.where((value) => value.name == raw).firstOrNull;
}

final class ProfilePreferences {
  const ProfilePreferences({
    this.ui = PreferenceLanguage.austrianGerman,
    this.help = PreferenceLanguage.austrianGerman,
    this.guardian = PreferenceLanguage.austrianGerman,
    this.theme = PreferenceTheme.system,
    this.palette = PreferencePalette.forest,
    this.text = TextPreferences.defaultValues,
    this.highContrast = false,
    this.reduceMotion = false,
    this.narration = NarrationMode.firstGrade,
    this.preferPiper = true,
    this.focusSteps = false,
    this.blockMinutes = 0,
    this.pauseMinutes = 10,
    this.showCompanion = true,
  });

  static const defaultValues = ProfilePreferences();
  static const teachingLanguage = PreferenceLanguage.austrianGerman;
  static const curriculumCountry = 'AT';

  final PreferenceLanguage ui, help, guardian;
  final PreferenceTheme theme;
  final PreferencePalette palette;
  final TextPreferences text;
  final bool highContrast, reduceMotion;
  final NarrationMode narration;
  final bool preferPiper;
  final bool focusSteps;
  // Zero uses the grade limit. Shorter blocks never extend that limit.
  static const blocks = [0, 5, 10, 15, 20, 25, 30, 45];
  static const pauses = [5, 10, 15, 20];
  final int blockMinutes, pauseMinutes;

  static int _minutes(Object? raw, List<int> choices, int fallback) =>
      raw is int && choices.contains(raw) ? raw : fallback;
  final bool showCompanion;

  factory ProfilePreferences.fromMap(Map<String, dynamic>? map) {
    return ProfilePreferences(
      ui: PreferenceLanguage.parse(map?['uiLanguage']) ?? teachingLanguage,
      help: PreferenceLanguage.parse(map?['helpLanguage']) ?? teachingLanguage,
      guardian:
          PreferenceLanguage.parse(map?['guardianLanguage']) ??
          teachingLanguage,
      theme: _parseTheme(map?['theme']) ?? PreferenceTheme.system,
      palette:
          PreferencePalette.parse(map?['palette']) ?? PreferencePalette.forest,
      text: TextPreferences.fromJson(map),
      highContrast: map?['highContrast'] == true,
      reduceMotion: map?['reduceMotion'] == true,
      narration: _parseNarration(map?['narration']) ?? NarrationMode.firstGrade,
      preferPiper: map?['preferPiper'] != false,
      blockMinutes: _minutes(map?['blockMinutes'], blocks, 0),
      pauseMinutes: _minutes(map?['pauseMinutes'], pauses, 10),
      focusSteps: map?['focusSteps'] == true,
      showCompanion: map?['showCompanion'] != false,
    );
  }

  factory ProfilePreferences.fromTransfer(Map<String, dynamic> map) {
    final parsed = ProfilePreferences.fromMap(map);
    if (map['version'] != 1 ||
        map['highContrast'] is! bool ||
        map['reduceMotion'] is! bool ||
        (map.containsKey('narration') &&
            _parseNarration(map['narration']) == null) ||
        (map.containsKey('preferPiper') && map['preferPiper'] is! bool) ||
        (map.containsKey('blockMinutes') &&
            (map['blockMinutes'] is! int ||
                map['blockMinutes'] != parsed.blockMinutes)) ||
        (map.containsKey('pauseMinutes') &&
            (map['pauseMinutes'] is! int ||
                map['pauseMinutes'] != parsed.pauseMinutes)) ||
        (map.containsKey('focusSteps') && map['focusSteps'] is! bool) ||
        (map.containsKey('showCompanion') && map['showCompanion'] is! bool) ||
        (map.containsKey('palette') &&
            PreferencePalette.parse(map['palette']) == null) ||
        PreferenceLanguage.parse(map['uiLanguage']) == null ||
        PreferenceLanguage.parse(map['helpLanguage']) == null ||
        PreferenceLanguage.parse(map['guardianLanguage']) == null ||
        _parseTheme(map['theme']) == null ||
        parsed.text.toJson().entries.any(
          (entry) => map[entry.key] is! int || map[entry.key] != entry.value,
        )) {
      throw const FormatException('Invalid transferred profile preferences');
    }
    return parsed;
  }

  static PreferenceTheme? _parseTheme(Object? raw) =>
      PreferenceTheme.values.where((value) => value.name == raw).firstOrNull;

  static NarrationMode? _parseNarration(Object? raw) =>
      NarrationMode.values.where((value) => value.name == raw).firstOrNull;

  ProfilePreferences copyWith({
    PreferenceLanguage? ui,
    PreferenceLanguage? help,
    PreferenceLanguage? guardian,
    PreferenceTheme? theme,
    PreferencePalette? palette,
    TextPreferences? text,
    bool? highContrast,
    bool? reduceMotion,
    NarrationMode? narration,
    bool? preferPiper,
    int? blockMinutes,
    int? pauseMinutes,
    bool? focusSteps,
    bool? showCompanion,
  }) => ProfilePreferences(
    ui: ui ?? this.ui,
    help: help ?? this.help,
    guardian: guardian ?? this.guardian,
    theme: theme ?? this.theme,
    palette: palette ?? this.palette,
    text: text ?? this.text,
    highContrast: highContrast ?? this.highContrast,
    reduceMotion: reduceMotion ?? this.reduceMotion,
    narration: narration ?? this.narration,
    preferPiper: preferPiper ?? this.preferPiper,
    blockMinutes: blockMinutes ?? this.blockMinutes,
    pauseMinutes: pauseMinutes ?? this.pauseMinutes,
    focusSteps: focusSteps ?? this.focusSteps,
    showCompanion: showCompanion ?? this.showCompanion,
  );

  Map<String, dynamic> toMap() => {
    'version': 1,
    'uiLanguage': ui.tag,
    'helpLanguage': help.tag,
    'guardianLanguage': guardian.tag,
    'theme': theme.name,
    'palette': palette.name,
    ...text.toJson(),
    'highContrast': highContrast,
    'reduceMotion': reduceMotion,
    'narration': narration.name,
    'preferPiper': preferPiper,
    'blockMinutes': blockMinutes,
    'pauseMinutes': pauseMinutes,
    'focusSteps': focusSteps,
    'showCompanion': showCompanion,
  };
}
