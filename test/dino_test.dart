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
    app = AppController(
      ProfileStore(dir),
      _Writer(),
      profiles,
      companionSettings: Checkpoints(dir),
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
      final saved = Checkpoints(dir);
      await saved.load();
      expect(Dino.read(saved.read('a', 'dino')).done, 32767);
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
