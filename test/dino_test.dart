import 'package:lernraum/view/companion_panel.dart';
import 'package:lernraum/view/trail_progress.dart';

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/controller/app_controller.dart';
import 'package:lernraum/infrastructure/checkpoints.dart';
import 'package:lernraum/infrastructure/profile_store.dart';
import 'package:lernraum/model/dino.dart';
import 'package:lernraum/model/learner_profile.dart';
import 'package:lernraum/model/learning_observation.dart';
import 'package:lernraum/services/observation_writer.dart';
import 'package:lernraum/view/home_page.dart';
import 'package:lernraum/view/dino_path.dart';
import 'package:lernraum/model/learning_world.dart';

class _Writer implements ObservationWriter {
  @override
  Future<void> record(String id, LearningObservation observation) async {}
}

void main() {
  late Directory dir;
  late AppController app;
  const profiles = [
    LearnerProfile(id: 'a', name: 'A', grade: 1),
    LearnerProfile(id: 'b', name: 'B', grade: 1),
  ];
  setUp(() {
    dir = Directory.systemTemp.createTempSync('dino-path');
    app = AppController.synthetic(
      ProfileStore.synthetic(dir),
      _Writer(),
      profiles,
      companionSettings: Checkpoints.synthetic(dir),
    );
  });
  tearDown(() {
    app.dispose();
    dir.deleteSync(recursive: true);
  });
  test(
    'Progress survives restart, isolates profiles and ignores repeat attempts',
    () async {
      const event = LearningObservation(
        subject: 'math',
        taskId: 'a',
        competency: 'test',
        correct: true,
        supported: true,
        mode: 'practice',
        attemptId: 'trial',
      );
      await app.saveObservation('a', event);
      await app.saveObservation('a', event);
      expect(app.dinoFor('a').steps, 1);
      for (int i = 0; i < 15; i++) {
        await app.finishDino('a', i);
        await app.finishDino('a', i);
        expect(app.dinoFor('a').stage, ((i + 2) ~/ 3).clamp(0, 5));
      }
      expect(app.dinoFor('b').steps, 0);
      final saved = Checkpoints.synthetic(dir);
      await saved.load();
      expect(Dino.read(saved.read('a', 'dino')).done, 32767);
    },
  );
  test('A different world starts a fresh path only after completion', () async {
    Future<void> change(String theme) => app.designWorld(
      'a',
      interest: theme,
      decoration: WorldDecoration.tree,
      quiet: false,
    );
    await app.finishDino('a', 0);
    await change('music');
    expect(app.dinoFor('a').steps, 1);
    for (var i = 1; i < 15; i++) {
      await app.finishDino('a', i);
    }
    await change('music');
    expect(app.dinoFor('a').steps, 15);
    await change('space');
    expect(app.dinoFor('a').steps, 0);
    await app.finishDino('a', 3);
    await change('music');
    expect(app.dinoFor('a').done, 32767);
    final settings = Checkpoints.synthetic(dir);
    await settings.load();
    final restored = AppController.synthetic(
      ProfileStore.synthetic(dir),
      _Writer(),
      profiles,
      companionSettings: settings,
    );
    addTearDown(restored.dispose);
    expect(restored.dinoFor('a').steps, 15);
    await restored.designWorld(
      'a',
      interest: 'space',
      decoration: WorldDecoration.tree,
      quiet: false,
    );
    expect(restored.dinoFor('a').steps, 1);
    expect(restored.dinoFor('a').solved(3), isTrue);
    expect(restored.dinoFor('b').steps, 0);
  });

  testWidgets(
    'Path stays visible during work and shows the next picture target',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: CompanionScope(
            controller: app,
            api: null,
            child: const Scaffold(body: Column(children: [TrailProgress()])),
          ),
        ),
      );
      expect(find.text('0/15'), findsOneWidget);
      await tester.runAsync(() => app.finishDino('a', 0));
      await tester.pumpAndSettle();
      expect(find.text('1/15'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('trail-progress')));
      await tester.pumpAndSettle();
      expect(
        find.text('Noch 2 Schritte bis zum nächsten Bild.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Zurück zur Aufgabe'));
      await tester.pumpAndSettle();
      expect(find.text('1/15'), findsOneWidget);
    },
  );
  testWidgets('Reading unlocked pages never solves adventure tasks', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1024, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.runAsync(() async {
      for (var i = 0; i < 6; i++) {
        app.exploreForDino('a');
      }
      await app.finishDino('a', 0);
    });
    final before = app.dinoFor('a').toMap();
    await tester.pumpWidget(MaterialApp(home: DinoPath(app, 'a', null)));
    await tester.pumpAndSettle();
    expect(find.text('Bilder freigeschaltet: 2 von 5'), findsOneWidget);
    expect(find.text('Abenteueraufgaben gelöst: 1 von 15'), findsOneWidget);
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.text('Weiter'));
      await tester.pumpAndSettle();
    }
    expect(find.text('Weiter'), findsNothing);
    await tester.tap(find.text('Zurück'));
    await tester.pumpAndSettle();
    expect(app.dinoFor('a').toMap(), before);
  });

  testWidgets(
    'The subtraction example crosses out two buttons and waits for checking',
    (tester) async {
      await tester.runAsync(
        () => app.designWorld(
          'a',
          interest: 'fashion',
          decoration: WorldDecoration.kite,
          quiet: false,
        ),
      );
      await tester.pumpWidget(MaterialApp(home: DinoPath(app, 'a', 2)));
      await tester.pumpAndSettle();
      expect(find.textContaining('fünf Knöpfen'), findsOneWidget);
      expect(find.byIcon(Icons.close), findsNWidgets(2));
      await tester.tap(find.text('7'));
      await tester.pumpAndSettle();
      expect(find.text('Noch nicht ganz.'), findsNothing);
      await tester.ensureVisible(find.text('Prüfen'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Prüfen'));
      await tester.pumpAndSettle();
      expect(find.text('Noch nicht ganz.'), findsOneWidget);
      expect(app.dinoFor('a').steps, 0);
    },
  );

  testWidgets('Open map, ask for help and finish first activity', (
    tester,
  ) async {
    await tester.runAsync(
      () => app.designWorld(
        'a',
        interest: 'dinosaurs',
        decoration: WorldDecoration.tree,
        quiet: false,
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HomePage(
            controller: app,
            openWorkshop: (_, _) {},
            openRound: (_, _) {},
            openGuardian: () {},
          ),
        ),
      ),
    );
    Future<void> tap(String text) async {
      final item = find.text(text);
      await tester.ensureVisible(item);
      await tester.pumpAndSettle();
      await tester.tap(item);
      await tester.pumpAndSettle();
    }

    expect(find.text('Mein Dino-Pfad'), findsNothing);
    expect(find.text('Mathematik üben'), findsOneWidget);
    await tap('Spuren zählen');
    await tap('Tipp');
    expect(find.text('Zähl zuerst links, dann rechts.'), findsOneWidget);
    await tap('5');
    expect(app.dinoFor('a').steps, 0);
    await tap('Prüfen');
    for (var i = 0; i < 60 && app.dinoFor('a').steps == 0; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pumpAndSettle();
    }
    expect(app.dinoFor('a').steps, 1);
    expect(find.text('Gut gemacht!'), findsOneWidget);
  });
}
