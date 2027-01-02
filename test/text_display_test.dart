import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/controller/app_controller.dart';
import 'package:lernraum/controller/guardian_controller.dart';
import 'package:lernraum/infrastructure/checkpoints.dart';
import 'package:lernraum/infrastructure/profile_store.dart';
import 'package:lernraum/infrastructure/report_vault.dart';
import 'package:lernraum/main.dart';
import 'package:lernraum/model/app_text.dart';
import 'package:lernraum/model/learner_profile.dart';
import 'package:lernraum/model/profile_preferences.dart';
import 'package:lernraum/model/text_preferences.dart';
import 'package:lernraum/view/display_typography.dart';

final class _NonlinearScaler extends TextScaler {
  const _NonlinearScaler();

  @override
  double scale(double fontSize) => fontSize + 10;

  @override
  double get textScaleFactor => scale(14) / 14;
}

void main() {
  test('Existing and malformed appearance settings use safe text defaults', () {
    expect(
      TextPreferences.fromJson({'theme': 'dark'}).toJson(),
      TextPreferences.defaultValues.toJson(),
    );
    expect(
      TextPreferences.fromJson({
        'textSize': '150',
        'lineSpacing': 1000,
        'letterSpacing': -1,
      }).toJson(),
      TextPreferences.defaultValues.toJson(),
    );
  });

  test('Text scaling preserves different device adjustments by font size', () {
    const device = _NonlinearScaler();
    final scaler = DisplayTypography.scale(
      device,
      const TextPreferences(size: 125),
    );
    expect(scaler.scale(10), 25);
    expect(scaler.scale(30), 50);
    expect(DisplayTypography.scale(device, const TextPreferences()), device);
  });

  testWidgets(
    'Text preferences preview, survive restart, and reset on mobile',
    (tester) async {
      tester.view.physicalSize = const Size(320, 600);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final root = Directory.systemTemp.createTempSync('text-preferences');
      addTearDown(() => root.deleteSync(recursive: true));
      final vault = ReportVault(root);
      final controller = AppController.synthetic(
        ProfileStore.synthetic(root),
        vault.childWriter,
        [const LearnerProfile(id: 'demo', name: 'Wolke', grade: 1)],
      );
      addTearDown(controller.dispose);

      final settings = Checkpoints.synthetic(root);
      await tester.runAsync(
        () => settings.save('app', 'appearance', {'theme': 'dark'}),
      );

      Widget app(Checkpoints store) => LernraumApp(
        controller: controller,
        guardian: () => GuardianController(vault),
        workshopData: const {},
        rounds: const {},
        settings: store,
      );

      Future<void> openTextDisplay() async {
        await tester.tap(find.byTooltip(AppText.display));
        await tester.pumpAndSettle();
        await tester.tap(find.text(AppText.textDisplayMenu));
        await tester.pumpAndSettle();
      }

      Future<void> setSlider(String label, double value) async {
        final slider = find.byKey(ValueKey(label));
        await tester.scrollUntilVisible(slider, 200);
        await tester.runAsync(() async {
          tester.widget<Slider>(slider).onChanged!(value);
          await Future<void>.delayed(Duration.zero);
          // Wait for the serialized preference write.
          await settings.save('test', 'sync', null);
        });
        await tester.pumpAndSettle();
      }

      await tester.pumpWidget(app(settings));
      await openTextDisplay();
      final sample = find.text(AppText.textSample);
      await tester.scrollUntilVisible(sample, 140);
      final original = tester.widget<Text>(sample).style!;

      await setSlider(AppText.textSize, 150);
      await setSlider(AppText.lineSpacing, 160);
      await setSlider(AppText.letterSpacing, 12);
      await tester.scrollUntilVisible(sample, -220);
      final adjusted = tester.widget<Text>(sample).style!;
      expect(adjusted.height, closeTo(original.height! * 1.6, .001));
      expect(
        adjusted.letterSpacing,
        closeTo(original.letterSpacing! + original.fontSize! * .12, .001),
      );
      expect(MediaQuery.textScalerOf(tester.element(sample)).scale(16), 48);
      expect(tester.takeException(), isNull);

      final restored = (await tester.runAsync(() async {
        final store = Checkpoints.synthetic(root);
        await store.load();
        return store;
      }))!;
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(app(restored));
      expect(find.byType(Scrollable), findsNothing);
      expect(find.text(AppText.home).hitTestable(), findsOneWidget);
      await tester.pumpAndSettle();
      final home = tester.element(find.text(AppText.home));
      expect(MediaQuery.textScalerOf(home).scale(16), 48);
      expect(Theme.of(home).brightness, Brightness.dark);
      await openTextDisplay();
      expect(tester.takeException(), isNull);
      final reset = find.text(AppText.resetTextDisplay);
      await tester.scrollUntilVisible(reset, 220);
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await tester.tap(reset);
        await Future<void>.delayed(Duration.zero);
        await restored.save('test', 'sync', null);
      });
      await tester.pumpAndSettle();
      expect(
        restored.read('demo', 'appearance'),
        const ProfilePreferences(theme: PreferenceTheme.dark).toMap(),
      );
      expect(restored.read('app', 'appearance'), {'theme': 'dark'});
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byType(Scrollable), findsNothing);
      expect(find.text(AppText.home).hitTestable(), findsOneWidget);
      await tester.pumpAndSettle();
      expect(
        MediaQuery.textScalerOf(tester.element(find.text(AppText.home)))
            .scale(16),
        32,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
