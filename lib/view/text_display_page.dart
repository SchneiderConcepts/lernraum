import 'storybook.dart';
import 'day_plan.dart';

import 'package:flutter/material.dart';

import '../model/app_text.dart';
import '../model/messages.dart';
import '../model/text_preferences.dart';
import '../model/profile_preferences.dart';
import 'profile_preferences_text.dart';
import 'read_aloud.dart';
import 'learning_layout.dart';
import 'learning_palette.dart';

class TextDisplayPage extends StatelessWidget {
  const TextDisplayPage({
    required this.preferences,
    required this.profileScope,
    required this.onChanged,
    super.key,
  });

  final ProfilePreferences preferences;
  final bool profileScope;
  final ValueChanged<ProfilePreferences> onChanged;

  @override
  Widget build(BuildContext context) {
    final text = preferences.text;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const ForestCanopy(),
        title: Text(AppText.display),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  profileScope
                      ? ProfilePreferencesText.scope
                      : ProfilePreferencesText.deviceScope,
                ),
                const SizedBox(height: 12),
                LearningSurface(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        ProfilePreferencesText.languages,
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      _LanguageSetting(
                        label: ProfilePreferencesText.uiLanguage,
                        value: preferences.ui,
                        onChanged: (value) =>
                            onChanged(preferences.copyWith(ui: value)),
                      ),
                      const SizedBox(height: 12),
                      _LanguageSetting(
                        label: ProfilePreferencesText.helpLanguage,
                        value: preferences.help,
                        onChanged: (value) =>
                            onChanged(preferences.copyWith(help: value)),
                      ),
                      const SizedBox(height: 12),
                      _LanguageSetting(
                        label: ProfilePreferencesText.guardianLanguage,
                        value: preferences.guardian,
                        onChanged: (value) =>
                            onChanged(preferences.copyWith(guardian: value)),
                      ),
                      const SizedBox(height: 12),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(ProfilePreferencesText.teachingLanguage),
                        subtitle: Text(
                          ProfilePreferencesText.language(
                            ProfilePreferences.teachingLanguage,
                          ),
                        ),
                      ),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(ProfilePreferencesText.curriculum),
                        subtitle: Text(
                          ProfilePreferencesText.austrianCurriculum,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                Semantics(
                  header: true,
                  child: Text(
                    AppText.textDisplay,
                    style: theme.textTheme.headlineSmall,
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            AppText.textPreview,
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          AppText.textSample,
                          style: theme.textTheme.bodyLarge,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _TextSetting(
                  label: AppText.textSize,
                  value: text.size,
                  min: 100,
                  max: TextPreferences.maxSize,
                  step: 5,
                  format: AppText.textPercent,
                  onChanged: (value) => onChanged(
                    preferences.copyWith(text: text.copyWith(size: value)),
                  ),
                ),
                _TextSetting(
                  label: AppText.lineSpacing,
                  value: text.line,
                  min: 100,
                  max: TextPreferences.maxLine,
                  step: 5,
                  format: AppText.textPercent,
                  onChanged: (value) => onChanged(
                    preferences.copyWith(text: text.copyWith(line: value)),
                  ),
                ),
                _TextSetting(
                  label: AppText.letterSpacing,
                  value: text.letter,
                  min: 0,
                  max: TextPreferences.maxLetter,
                  step: 1,
                  format: AppText.letterPercent,
                  onChanged: (value) => onChanged(
                    preferences.copyWith(text: text.copyWith(letter: value)),
                  ),
                ),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: OutlinedButton(
                    onPressed: () => onChanged(
                      preferences.copyWith(text: TextPreferences.defaultValues),
                    ),
                    child: Text(AppText.resetTextDisplay),
                  ),
                ),
                const SizedBox(height: 16),
                LearningSurface(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(ProfilePreferencesText.contrast),
                        value: preferences.highContrast,
                        onChanged: (value) => onChanged(
                          preferences.copyWith(highContrast: value),
                        ),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(ProfilePreferencesText.motion),
                        value: preferences.reduceMotion,
                        onChanged: (value) => onChanged(
                          preferences.copyWith(reduceMotion: value),
                        ),
                      ),
                      Text(ProfilePreferencesText.systemAccessibility),
                      const SizedBox(height: 12),
                      SwitchListTile(
                        key: const ValueKey('focus-steps'),
                        contentPadding: EdgeInsets.zero,
                        title: Text(Messages.text('FocusSteps_title')),
                        subtitle: Text(Messages.text('FocusSteps_description')),
                        value: preferences.focusSteps,
                        onChanged: (enabled) => onChanged(
                          preferences.copyWith(focusSteps: enabled),
                        ),
                      ),
                      if (profileScope) TimePreferences(preferences, onChanged),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                LearningSurface(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          Messages.text('SpeechText_listenTitle'),
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          for (final mode in NarrationMode.values)
                            ChoiceChip(
                              key: ValueKey(mode),
                              label: Text(
                                Messages.text(switch (mode) {
                                  NarrationMode.firstGrade =>
                                    'SpeechText_gradeOne',
                                  NarrationMode.always =>
                                    'SpeechText_allGrades',
                                  NarrationMode.manual => 'SpeechText_onDemand',
                                }),
                              ),
                              selected: preferences.narration == mode,
                              onSelected: (selected) {
                                if (selected) {
                                  onChanged(
                                    preferences.copyWith(narration: mode),
                                  );
                                }
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(Messages.text('SpeechText_listenDetails')),
                      const SizedBox(height: 12),
                      VoicePreview(
                        preferences: preferences,
                        onChanged: onChanged,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                LearningSurface(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          ProfilePreferencesText.paletteTitle,
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 10,
                        runSpacing: 4,
                        children: [
                          for (final palette in PreferencePalette.values)
                            ChoiceChip(
                              avatar: CircleAvatar(
                                backgroundColor: palette.seed,
                                radius: 8,
                              ),
                              label: Text(
                                ProfilePreferencesText.palette(palette),
                                softWrap: true,
                              ),
                              selected: palette == preferences.palette,
                              showCheckmark: true,
                              onSelected: (selected) {
                                if (selected) {
                                  onChanged(
                                    preferences.copyWith(palette: palette),
                                  );
                                }
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(ProfilePreferencesText.showCompanion),
                        subtitle: Text(ProfilePreferencesText.companionTips),
                        value: preferences.showCompanion,
                        onChanged: (value) => onChanged(
                          preferences.copyWith(showCompanion: value),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LanguageSetting extends StatelessWidget {
  const _LanguageSetting({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final PreferenceLanguage value;
  final ValueChanged<PreferenceLanguage> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Semantics(
        header: true,
        child: Text(label, style: Theme.of(context).textTheme.titleMedium),
      ),
      const SizedBox(height: 4),
      Wrap(
        spacing: 10,
        runSpacing: 4,
        children: [
          for (final language in PreferenceLanguage.values)
            Semantics(
              label: label,
              child: ChoiceChip(
                key: ValueKey((label, language)),
                label: Text(
                  ProfilePreferencesText.language(language),
                  softWrap: true,
                ),
                selected: value == language,
                showCheckmark: true,
                onSelected: (selected) {
                  if (selected) onChanged(language);
                },
              ),
            ),
        ],
      ),
    ],
  );
}

class _TextSetting extends StatelessWidget {
  const _TextSetting({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.step,
    required this.format,
    required this.onChanged,
  });

  final String label;
  final int value, min, max, step;
  final String Function(int) format;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ExcludeSemantics(child: Text('$label · ${format(value)}')),
      MergeSemantics(
        child: Semantics(
          label: label,
          child: Slider(
            key: ValueKey(label),
            value: value.toDouble(),
            min: min.toDouble(),
            max: max.toDouble(),
            divisions: (max - min) ~/ step,
            semanticFormatterCallback: (value) => format(value.round()),
            onChanged: (value) => onChanged(value.round()),
          ),
        ),
      ),
    ],
  );
}
