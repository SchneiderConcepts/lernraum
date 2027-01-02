import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/controller/app_controller.dart';
import 'package:lernraum/infrastructure/checkpoints.dart';
import 'package:lernraum/infrastructure/profile_store.dart';
import 'package:lernraum/model/companion_identity.dart';
import 'package:lernraum/model/learner_profile.dart';
import 'package:lernraum/model/learning_observation.dart';
import 'package:lernraum/model/profile_preferences.dart';
import 'package:lernraum/services/observation_writer.dart';
import 'package:lernraum/view/companion_panel.dart';
import 'package:lernraum/view/companion_portrait.dart';
import 'package:lernraum/view/companion_text.dart';
import 'package:lernraum/view/home_page.dart';

class _Writer implements ObservationWriter {
  @override
  Future<void> record(String profileId, LearningObservation observation) async {
    fail('Companion preferences must not produce an observation');
  }
}

void main() {
  const first = LearnerProfile(id: 'first', name: 'Stern', grade: 1);
  const second = LearnerProfile(id: 'second', name: 'Kiesel', grade: 2);
  late Directory root;
  late Checkpoints settings;

  AppController createController(Checkpoints settings) =>
      AppController.synthetic(ProfileStore.synthetic(root), _Writer(), [
        first,
        second,
      ], companionSettings: settings);

  setUp(() async {
    root = await Directory.systemTemp.createTemp('lernraum-companion-');
    settings = Checkpoints.synthetic(root);
  });

  tearDown(() => root.delete(recursive: true));

  test('saves, reloads and removes companion choices by profile', () async {
    final controller = createController(settings);
    expect(controller.companionFor(first.id), isNull);
    await Future.wait([
      controller.saveCompanion(
        first.id,
        const CompanionIdentity(CompanionAnimal.fox, CompanionName.knopf),
      ),
      controller.saveCompanion(
        second.id,
        const CompanionIdentity(CompanionAnimal.turtle, CompanionName.purzel),
      ),
    ]);
    final reloaded = Checkpoints.synthetic(root);
    await reloaded.load();
    final restored = createController(reloaded);
    expect(restored.companionFor(first.id)?.animal, CompanionAnimal.fox);
    expect(restored.companionFor(second.id)?.name, CompanionName.purzel);

    await restored.saveCompanion(first.id, null);
    final afterReset = Checkpoints.synthetic(root);
    await afterReset.load();
    expect(createController(afterReset).companionFor(first.id), isNull);
    expect(
      createController(afterReset).companionFor(second.id)?.animal,
      CompanionAnimal.turtle,
    );
    expect(
      CompanionIdentity.fromMap({'animal': 'unknown', 'name': 'knopf'}),
      isNull,
    );
  });

  testWidgets(
    'companion design stays on the home page and help stays in exercises',
    (tester) async {
      tester.view.physicalSize = const Size(393, 750);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final controller = createController(settings);
      await tester.pumpWidget(
        MaterialApp(
          home: HomePage(
            controller: controller,
            openWorkshop: (_, _) {},
            openRound: (_, _) {},
            openGuardian: () {},
          ),
        ),
      );
      final design = find.byKey(const ValueKey('companion-design'));
      await tester.ensureVisible(design);
      await tester.tap(design);
      await tester.pumpAndSettle();
      final dialog = find.byType(AlertDialog);
      expect(
        find.descendant(of: dialog, matching: find.byType(CompanionPortrait)),
        findsNWidgets(4),
      );
      expect(
        tester
            .widget<FilledButton>(
              find.descendant(of: dialog, matching: find.byType(FilledButton)),
            )
            .onPressed,
        isNull,
      );
      await tester.tap(find.text('Eule'));
      await tester.ensureVisible(find.text('Wusel'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Wusel'));
      await tester.pump();
      await tester.runAsync(() async {
        final saved = controller.onceChanged();
        await tester.tap(find.text('Speichern'));
        await saved.timeout(const Duration(seconds: 5));
      });
      await tester.pumpAndSettle();
      expect(find.text('Wusel · Eule'), findsOneWidget);
      expect(design, findsOneWidget);

      var helpOpens = 0;
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) =>
              CompanionScope(api: null, controller: controller, child: child!),
          home: Scaffold(
            body: CompanionPanel(
              activity: 'quantity',
              hint: 'Schau auf die Punkte.',
              onHelp: () => helpOpens++,
            ),
          ),
        ),
      );
      void expectHelpOnly() {
        expect(design, findsNothing);
        expect(find.byTooltip(CompanionText.personalize), findsNothing);
        expect(find.byIcon(Icons.tune), findsNothing);
      }

      expectHelpOnly();
      expect(find.text('Wusel · Eule'), findsOneWidget);
      expect(helpOpens, 0);
      await tester.tap(find.text(CompanionText.open));
      await tester.pumpAndSettle();
      expect(find.text('Schau auf die Punkte.'), findsOneWidget);
      expect(helpOpens, 1);
      expectHelpOnly();
      controller.select(second);
      await tester.pumpAndSettle();
      expectHelpOnly();
      expect(find.text('Wusel · Eule'), findsNothing);
      expect(find.text('Schau auf die Punkte.'), findsNothing);
      controller.select(first);
      await tester.pumpAndSettle();
      expect(find.text('Wusel · Eule'), findsOneWidget);

      await tester.runAsync(
        () => controller.savePreferences(
          first.id,
          const ProfilePreferences(showCompanion: false),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(CompanionPortrait), findsNothing);
      expect(find.text('Wusel · Eule'), findsNothing);
      await tester.tap(find.text(CompanionText.openTips));
      await tester.pumpAndSettle();
      expect(find.text('Schau auf die Punkte.'), findsOneWidget);
      expect(find.text(CompanionText.plan), findsOneWidget);
      expect(find.text(CompanionText.closeTips), findsOneWidget);
      expect(helpOpens, 2);

      await tester.runAsync(
        () => controller.savePreferences(
          first.id,
          ProfilePreferences.defaultValues,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Wusel · Eule'), findsOneWidget);
      expect(find.text('Schau auf die Punkte.'), findsNothing);
    },
  );
}

extension on AppController {
  Future<void> onceChanged() {
    final changed = Completer<void>();
    void listener() {
      removeListener(listener);
      changed.complete();
    }

    addListener(listener);
    return changed.future;
  }
}
