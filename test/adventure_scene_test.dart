import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/model/learning_world.dart';
import 'package:lernraum/model/messages.dart';
import 'package:lernraum/view/adventure_art.dart';
import 'package:lernraum/view/adventure_scene.dart';
import 'package:lernraum/view/round_strings.dart';

void main() {
  test('All worlds have artwork, arithmetic, story frames and activities', () {
    final data =
        jsonDecode(File('assets/rounds.json').readAsStringSync()) as Map;
    expect(LearningWorld.interests, hasLength(12));
    expect(RoundStrings.themes, data['themes']);
    expect(RoundStrings.themes.keys.toSet(), LearningWorld.interests);
    for (final id in LearningWorld.interests) {
      expect(sceneId(id), id);
      expect(File(sceneAsset(id)).lengthSync(), greaterThan(10000));
      for (final task in [...data['math'], ...data['mathPractice']]) {
        if (task['contexts'] != null) expect(task['contexts'][id], isNotEmpty);
      }
      for (int i = 0; i < 6; i++) {
        expect(stageText(id, i), isNotEmpty);
      }
      if (id == 'dinosaurs') continue;
      for (int i = 0; i < 15; i++) {
        final q = Messages.text('SceneTask_${id}_$i').split('|');
        expect(q, hasLength(5));
        expect(q.sublist(1, 4).toSet(), hasLength(3));
        expect(q.join().contains('Dino'), isFalse);
      }
    }
  });
  testWidgets(
    'Gallery returns the chosen world and the scene opens its four landmarks',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1240, 880);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      String? selected;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (ctx) => TextButton(
                onPressed: () async {
                  selected = await chooseScene(ctx, null);
                },
                child: const Text('choose'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('choose'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(RoundStrings.themes['music']!));
      await tester.pumpAndSettle();
      expect(selected, 'music');
      int? active;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AdventureScene(
              interest: selected,
              stations: [
                for (int i = 0; i < 5; i++) (i, 'go$i', () => active = i),
              ],
              story: () => active = 5,
              task: () => active = 6,
              stage: const StoryPicture('music', 1),
              steps: 3,
              next: 0,
            ),
          ),
        ),
      );
      for (final (target, index) in [
        (const Offset(220, 200), 0),
        (const Offset(1000, 200), 3),
        (const Offset(620, 130), 4),
        (const Offset(620, 510), 5),
      ]) {
        await tester.tapAt(target);
        expect(active, index);
      }
      await tester.tap(find.text('Noten zählen'));
      expect(active, 6);
    },
  );
}
