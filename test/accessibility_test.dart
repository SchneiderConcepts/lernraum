import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/controller/app_controller.dart';
import 'package:lernraum/controller/guardian_controller.dart';
import 'package:lernraum/infrastructure/profile_store.dart';
import 'package:lernraum/infrastructure/report_vault.dart';
import 'package:lernraum/main.dart';
import 'package:lernraum/model/round_task.dart';
import 'package:lernraum/view/home_page.dart';
import 'package:lernraum/view/round_strings.dart';

void main() {
  testWidgets('OS high contrast and reduced motion update the app theme', (
    tester,
  ) async {
    final directory = Directory.systemTemp.createTempSync('system-display');
    addTearDown(() => directory.deleteSync(recursive: true));
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final vault = ReportVault(directory);
    final controller = AppController.synthetic(
      ProfileStore.synthetic(directory),
      vault.childWriter,
      [],
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      LernraumApp(
        controller: controller,
        guardian: () => GuardianController(vault),
        workshopData: const {},
        rounds: const {},
      ),
    );
    ThemeData current() => Theme.of(tester.element(find.byType(HomePage)));
    final initial = current();
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(highContrast: true, reduceMotion: true);
    await tester.pumpAndSettle();
    final selected = current();
    final expected = ColorScheme.fromSeed(
      seedColor: const Color(0xff146d59),
      brightness: selected.brightness,
      contrastLevel: 1,
    );
    expect(selected.colorScheme, expected);
    expect(selected.colorScheme, isNot(initial.colorScheme));
    expect(
      selected.expansionTileTheme.expansionAnimationStyle,
      AnimationStyle.noAnimation,
    );
    expect(
      selected
          .pageTransitionsTheme
          .builders[selected.platform]!
          .transitionDuration,
      Duration.zero,
    );
  });

  test(
    'arithmetic speech uses the visible task and leaves the result open',
    () {
      const task = MathRoundTask(
        id: 'division-example',
        grade: 4,
        competency: 'round.math.division',
        first: 12,
        second: 3,
        operation: ArithmeticOperation.division,
        instruction: 'Berechne die Division.',
        hint: 'Die richtige Zahl ist vier.',
        contexts: {'nature': 'Zwölf Nüsse werden auf drei Tiere verteilt.'},
      );
      expect(
        RoundStrings.arithmeticSpeech(task, null, includeEquation: true),
        'Berechne die Division. 12 geteilt durch 3. Wie lautet das Ergebnis?',
      );
      expect(
        RoundStrings.arithmeticSpeech(task, 'nature', includeEquation: false),
        task.contexts['nature'],
      );
    },
  );
}
