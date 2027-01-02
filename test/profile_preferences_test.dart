import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/controller/app_controller.dart';
import 'package:lernraum/controller/guardian_controller.dart';
import 'package:lernraum/infrastructure/checkpoints.dart';
import 'package:lernraum/infrastructure/profile_store.dart';
import 'package:lernraum/infrastructure/report_vault.dart';
import 'package:lernraum/infrastructure/transfer.dart';
import 'package:lernraum/main.dart';
import 'package:lernraum/model/app_text.dart';
import 'package:lernraum/model/help_translations.dart';
import 'package:lernraum/model/learner_profile.dart';
import 'package:lernraum/model/messages.dart';
import 'package:lernraum/model/profile_personalization.dart';
import 'package:lernraum/model/profile_preferences.dart';
import 'package:lernraum/model/text_preferences.dart';
import 'package:lernraum/view/companion_portrait.dart';
import 'package:lernraum/view/guardian_page.dart';
import 'package:lernraum/view/home_page.dart';
import 'package:lernraum/view/profile_preferences_text.dart';
import 'package:lernraum/view/world_text.dart';

const _turkish = PreferenceLanguage.turkish;
const _german = PreferenceLanguage.austrianGerman;
const _child = LearnerProfile(id: 'child-test', name: 'Fanni', grade: 4);
const _other = LearnerProfile(id: 'other-test', name: 'Mika', grade: 1);

void main() {
  test('Device defaults, profile settings, encrypted transfer and deletion stay separate', () async {
    final directory = await Directory.systemTemp.createTemp(
      'profile-preferences',
    );
    addTearDown(() => directory.delete(recursive: true));
    final vault = ReportVault(directory);
    final store = ProfileStore.synthetic(directory);
    final settings = Checkpoints.synthetic(directory);
    final app = AppController.synthetic(
      store,
      vault.childWriter,
      [],
      companionSettings: settings,
    );
    addTearDown(app.dispose);

    const device = ProfilePreferences(ui: _turkish, guardian: _german);
    await app.savePreferences(null, device);
    await app.createProfile('Fanni', 4);
    final child = app.selected!;
    expect(app.preferencesFor(child.id).ui, _turkish);

    const personalized = ProfilePreferences(
      ui: _german,
      help: _turkish,
      guardian: _turkish,
      theme: PreferenceTheme.dark,
      palette: PreferencePalette.lavender,
      text: TextPreferences(size: 125, line: 135, letter: 3),
      highContrast: true,
      reduceMotion: true,
      showCompanion: false,
    );
    await app.savePreferences(child.id, personalized);
    await app.createProfile('Mika', 1);
    expect(app.preferencesFor(app.selected!.id).toMap(), device.toMap());

    final payload = await Transfer.seal(
      child,
      const [],
      personalization: app.personalizationFor(child.id),
    );
    final opened = await Transfer.open(payload.payload, payload.code);
    await app.createProfile(
      'Wieder da',
      4,
      (id) => app.restorePersonalization(id, opened.personalization!),
    );
    final imported = app.selected!;
    expect(app.preferencesFor(imported.id).toMap(), personalized.toMap());

    await app.removeProfile(child.id, () async {});
    expect(settings.read(child.id, 'appearance'), isNull);
    expect(settings.read('app', 'appearance'), device.toMap());
    final restarted = Checkpoints.synthetic(directory);
    await restarted.load();
    final restored = AppController.synthetic(
      store,
      vault.childWriter,
      await store.read(),
      companionSettings: restarted,
    );
    addTearDown(restored.dispose);
    expect(restored.preferencesFor(imported.id).toMap(), personalized.toMap());
    expect(restored.preferencesFor(null).guardian, _german);
  });

  test('Imported preferences validate languages and setting ranges', () {
    final valid = ProfilePreferences.defaultValues.toMap();
    expect(
      () => ProfilePersonalization.fromTransfer({
        'appearance': {...valid, 'guardianLanguage': 'unknown'},
      }),
      throwsFormatException,
    );
    expect(
      () => ProfilePersonalization.fromTransfer({
        'appearance': {...valid, 'lineSpacing': 290},
      }),
      throwsFormatException,
    );
    expect(ProfilePersonalization.fromTransfer({}).preferences, isNull);
  });

  test(
    'Existing and malformed local appearance settings have safe defaults',
    () {
      final old = ProfilePreferences.defaultValues.toMap()
        ..remove('palette')
        ..remove('showCompanion');
      final imported = ProfilePreferences.fromTransfer(old);
      expect(imported.palette, PreferencePalette.forest);
      expect(imported.showCompanion, isTrue);
      final malformed = {...old, 'palette': 'invalid', 'showCompanion': 'no'};
      final local = ProfilePreferences.fromMap(malformed);
      expect(local.palette, PreferencePalette.forest);
      expect(local.showCompanion, isTrue);
      expect(
        () => ProfilePreferences.fromTransfer({...old, 'palette': 'invalid'}),
        throwsFormatException,
      );
      expect(
        () => ProfilePreferences.fromTransfer({...old, 'showCompanion': null}),
        throwsFormatException,
      );
    },
  );

  testWidgets('Profiles apply independent palettes and companion visibility', (
    tester,
  ) async {
    final directory = Directory.systemTemp.createTempSync(
      'profile-palette-widget',
    );
    addTearDown(() => directory.deleteSync(recursive: true));
    addTearDown(
      () => Messages.configure(ui: 'de_AT', guardian: 'de_AT', help: 'de_AT'),
    );
    final vault = ReportVault(directory);
    final settings = Checkpoints.synthetic(directory);
    final app = AppController.synthetic(
      ProfileStore.synthetic(directory),
      vault.childWriter,
      [_child, _other],
      companionSettings: settings,
    );
    addTearDown(app.dispose);
    await tester.pumpWidget(
      LernraumApp(
        controller: app,
        guardian: () => GuardianController(vault),
        workshopData: const {},
        rounds: const {},
      ),
    );
    await tester.pumpAndSettle();
    ColorScheme homeColors() =>
        Theme.of(tester.element(find.byType(HomePage))).colorScheme;
    final initial = homeColors();
    expect(find.byType(CompanionPortrait), findsOneWidget);
    await tester.tap(find.byTooltip(AppText.textDisplayMenu));
    await tester.pumpAndSettle();
    final lavender = find.text(
      ProfilePreferencesText.palette(PreferencePalette.lavender),
    );
    final companionSetting = find.text(ProfilePreferencesText.showCompanion);
    Future<void> tapSetting(Finder setting) async {
      await tester.scrollUntilVisible(setting, 180);
      await tester.pumpAndSettle();
      await tester.ensureVisible(setting);
      await tester.pumpAndSettle();
      await tester.tap(setting);
      await tester.pumpAndSettle();
    }

    await tapSetting(lavender);
    await tapSetting(companionSetting);
    for (
      var attempt = 0;
      attempt < 50 &&
          settings.read(_child.id, 'appearance')?['showCompanion'] != false;
      attempt++
    ) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump();
    }
    expect(settings.read(_child.id, 'appearance')?['showCompanion'], isFalse);
    expect(app.preferencesFor(_child.id).palette, PreferencePalette.lavender);
    expect(app.preferencesFor(_child.id).showCompanion, isFalse);
    final profileColors = Theme.of(tester.element(lavender)).colorScheme;
    expect(profileColors.primary, isNot(initial.primary));
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(homeColors(), profileColors);
    expect(find.byType(CompanionPortrait), findsNothing);
    await tester.tap(find.text(WorldText.open));
    await tester.pumpAndSettle();
    expect(find.byType(CompanionPortrait), findsNothing);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    app.select(_other);
    await tester.pumpAndSettle();
    expect(homeColors(), initial);
    expect(find.byType(CompanionPortrait), findsOneWidget);
    app.select(_child);
    await tester.pumpAndSettle();
    expect(homeColors(), profileColors);
    expect(find.byType(CompanionPortrait), findsNothing);
  });

  test('Offline hints follow explanation language and safely fall back individually', () {
    addTearDown(() {
      Messages.configure(ui: 'de_AT', guardian: 'de_AT', help: 'de_AT');
      HelpTranslations.loadTurkish(null);
    });
    HelpTranslations.loadTurkish({
      'D1.02.2': 'İkinci cümleyi oku.',
      'round.math': 42,
    });
    Messages.configure(ui: 'tr_TR', guardian: 'tr_TR', help: 'de_AT');
    expect(
      HelpTranslations.text('D1.02.2', 'Lies den zweiten Satz.'),
      'Lies den zweiten Satz.',
    );
    Messages.configure(ui: 'de_AT', guardian: 'de_AT', help: 'tr_TR');
    expect(
      HelpTranslations.text('D1.02.2', 'Lies den zweiten Satz.'),
      'İkinci cümleyi oku.',
    );
    expect(HelpTranslations.text('round.math', 'Tipp'), 'Tipp');
  });

  testWidgets(
    'Switching profiles updates child display and independent guardian locale',
    (tester) async {
      final directory = Directory.systemTemp.createTempSync(
        'profile-locale-widget',
      );
      addTearDown(() => directory.deleteSync(recursive: true));
      addTearDown(
        () => Messages.configure(ui: 'de_AT', guardian: 'de_AT', help: 'de_AT'),
      );
      final vault = ReportVault(directory);
      final app = AppController.synthetic(
        ProfileStore.synthetic(directory),
        vault.childWriter,
        [_child, _other],
      );
      addTearDown(app.dispose);
      await app.savePreferences(
        _child.id,
        const ProfilePreferences(
          ui: _turkish,
          guardian: _german,
          help: _turkish,
          text: TextPreferences(size: 125),
          highContrast: true,
          reduceMotion: true,
        ),
      );
      await app.savePreferences(
        _other.id,
        const ProfilePreferences(
          ui: _german,
          guardian: _turkish,
          help: _german,
        ),
      );

      await tester.pumpWidget(
        LernraumApp(
          controller: app,
          guardian: () => GuardianController(vault),
          workshopData: const {
            'graph': {'competencies': []},
            'number': [],
            'language': [],
          },
          rounds: const {'labels': {}, 'math': [], 'reading': []},
        ),
      );
      await tester.pumpAndSettle();
      BuildContext home() => tester.element(find.byType(HomePage));
      expect(Localizations.localeOf(home()), const Locale('tr', 'TR'));
      expect(MediaQuery.textScalerOf(home()).scale(16), 20);
      expect(MediaQuery.of(home()).highContrast, isTrue);
      expect(MediaQuery.of(home()).disableAnimations, isTrue);
      expect(Messages.help, 'tr_TR');

      app.select(_other);
      await tester.pumpAndSettle();
      expect(Localizations.localeOf(home()), const Locale('de', 'AT'));
      expect(MediaQuery.textScalerOf(home()).scale(16), 16);
      expect(MediaQuery.of(home()).highContrast, isFalse);
      expect(Messages.help, 'de_AT');
      tester.widget<HomePage>(find.byType(HomePage)).openGuardian();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(
        Localizations.localeOf(tester.element(find.byType(GuardianPage))),
        const Locale('tr', 'TR'),
      );
    },
  );
}
