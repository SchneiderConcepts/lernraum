import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/controller/workshop_controller.dart';
import 'package:lernraum/model/number_board.dart';
import 'package:lernraum/model/companion_identity.dart';
import 'package:lernraum/view/companion_portrait.dart';
import 'package:lernraum/view/companion_panel.dart';
import 'package:lernraum/view/workshops.dart';

void main() {
  testWidgets('Desktop centers the task independently of the help panel', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    const task = ValueKey('centered-lesson');
    for (final width in [1040.0, 1280.0, 1920.0]) {
      tester.view.physicalSize = Size(width, 820);
      for (final height in [0.0, 100.0, 600.0]) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: LessonFrame(
                lesson: const SizedBox(key: task, height: 280),
                guide: height == 0
                    ? null
                    : SizedBox(height: height, child: const Text('Guide')),
              ),
            ),
          ),
        );
        expect(tester.getCenter(find.byKey(task)), Offset(width / 2, 410));
        if (height > 0) {
          expect(
            tester.getRect(find.text('Guide')).right,
            lessThan(tester.getRect(find.byKey(task)).left),
          );
        }
      }
    }
  });

  testWidgets(
    'Each guide moves, reduced motion stays still and the rail switches sides',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      const lesson = Text('A');
      for (final animal in CompanionAnimal.values) {
        for (final still in [false, true]) {
          tester.view.physicalSize = Size(still ? 360 : 1000, 700);
          await tester.pumpWidget(
            MaterialApp(
              home: MediaQuery(
                data: MediaQueryData(disableAnimations: still),
                child: Scaffold(
                  body: LessonFrame(
                    lesson: lesson,
                    guide: CompanionPortrait(animal, animate: true),
                  ),
                ),
              ),
            ),
          );
          final portrait = find.byType(CompanionPortrait);
          final paint = find.descendant(
            of: portrait,
            matching: find.byType(CustomPaint),
          );
          final before = tester.widget<CustomPaint>(paint).painter;
          await tester.pump(const Duration(milliseconds: 330));
          expect(
            identical(tester.widget<CustomPaint>(paint).painter, before),
            still,
          );
          final icon = tester.getRect(portrait);
          final task = tester.getRect(find.text('A'));
          if (still) {
            expect(icon.bottom, lessThanOrEqualTo(task.top));
          } else {
            expect(icon.right, lessThanOrEqualTo(task.left));
          }
          await tester.pumpWidget(const SizedBox());
        }
      }
    },
  );
  test(
    'Exploring a bundle advances once without assessment, even after reopening',
    () {
      final data =
          jsonDecode(File('assets/workshops.json').readAsStringSync()) as Map;
      int count = 0;
      WorkshopController create([Map<String, dynamic>? draft]) =>
          WorkshopController(
            grade: 1,
            kind: WorkshopKind.number,
            tasks: (data['number'] as List).cast<Map<String, dynamic>>(),
            onObservation: (_) async => fail('Unexpected assessment'),
            onExplored: () => count++,
            checkpoint: draft,
          );
      final board = create();
      for (int i = 0; i < 10; i++) {
        board.moveUnits(NumberMove.add);
      }
      expect(count, 0);
      board.moveUnits(NumberMove.bundle);
      expect(count, 1);
      final restored = create(board.checkpoint);
      restored.moveUnits(NumberMove.unbundle, level: 1);
      restored.moveUnits(NumberMove.bundle);
      expect(count, 1);
      board.dispose();
      restored.dispose();
    },
  );
}
