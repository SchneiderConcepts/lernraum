import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/controller/practice_cursor.dart';
import 'package:lernraum/controller/round_controller.dart';
import 'package:lernraum/model/number_trail.dart';
import 'package:lernraum/model/round_task.dart';
import 'package:lernraum/view/language_foundations_page.dart';
import 'package:lernraum/view/number_house.dart';
import 'package:lernraum/view/number_trail_page.dart';

void main() {
  test('Every grade has 60 distinct and solvable number activities', () {
    for (var grade = 1; grade <= 4; grade++) {
      final seen = <Object>{};
      for (final kind in TrailKind.values) {
        for (int i = 0; i < TrailTask.size; i++) {
          final t = TrailTask(kind, grade, i);
          final expected = switch (kind) {
            TrailKind.house => t.house.value - t.house.part!,
            TrailKind.line => t.start + t.mark * t.unit,
            TrailKind.series => t.left + (i.isOdd ? -3 : 3) * t.unit,
            TrailKind.compare => t.options.reduce(
              (a, b) => (a > b) == t.larger ? a : b,
            ),
            TrailKind.story => t.takeAway ? t.left : t.left + t.right,
          };
          expect(t.answer, expected);
          expect(
            t.options.toSet(),
            hasLength(kind == TrailKind.compare ? 2 : 3),
          );
          expect(t.options, contains(expected));
          expect(t.options, everyElement(inInclusiveRange(0, t.house.range)));
          expect(
            seen.add(switch (kind) {
              TrailKind.line => (kind, t.start, t.mark),
              TrailKind.compare => (
                kind,
                t.larger,
                t.options.reduce((a, b) => a < b ? a : b),
                t.options.reduce((a, b) => a > b ? a : b),
              ),
              _ => (kind, t.left, t.right),
            }),
            isTrue,
          );
        }
      }
      expect(seen, hasLength(60));
    }
  });
  testWidgets(
    'House, correction, line and next area are reachable on a phone',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final cursor = PracticeCursor(null, null);
      var solved = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: NumberTrailPage(
            grade: 1,
            initial: TrailKind.house,
            cursor: cursor,
            onSolved: () => solved++,
          ),
        ),
      );
      Future<void> tap(Finder f) async {
        expect(f.hitTestable(), findsOneWidget);
        await tester.tap(f);
        await tester.pumpAndSettle();
      }

      expect(find.byType(NumberHouse), findsOneWidget);
      await tap(find.widgetWithText(FilledButton, '1'));
      expect(find.textContaining('Noch nicht ganz'), findsOneWidget);
      expect(solved, 0);
      await tap(find.widgetWithText(FilledButton, '2'));
      expect(solved, 1);
      expect(cursor.read('numbers-house'), 1);
      await tap(find.text('Weiter mit Zahlenstrahl'));
      expect(find.text('?'), findsOneWidget);
      await tap(find.widgetWithText(FilledButton, '1'));
      await tap(find.text('Weiter mit Vergleichen'));
      expect(cursor.read('numbers-line'), 1);
      expect(solved, 2);
    },
  );
  testWidgets(
    'Syllable card is visible immediately and gives direct feedback',
    (t) async {
      await t.pumpWidget(
        const MaterialApp(home: LanguageFoundationsPage(grade: 1)),
      );
      await t.tap(
        find.byKey(const ValueKey('language-foundations-topic-syllables')),
      );
      await t.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('language-foundations-cards')),
        findsNothing,
      );
      expect(find.text('Kiwi'), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('language-foundations-option-2')));
      await t.pumpAndSettle();
      expect(find.text('Richtig!').hitTestable(), findsOneWidget);
    },
  );
  test('Closing after success resumes with a new reading round', () async {
    final data = jsonDecode(File('assets/rounds.json').readAsStringSync());
    final list = (data['reading'] as List).cast<Map<String, dynamic>>();
    Map<String, dynamic>? draft;
    RoundController open() => RoundController(
      preferredGrade: 1,
      kind: RoundKind.reading,
      tasks: list,
      configuredRoundSize: 3,
      onObservation: (_) async {},
      initialCheckpoint: draft,
      onCheckpoint: (v) => draft = v,
    );
    final seen = <String>{};
    for (int i = 0; i < 18; i++) {
      final c = open();
      final id = c.task!.id;
      expect(seen.add(id), isTrue);
      c.selectChoice(
        list.singleWhere((t) => t['id'] == id)['answerIndex'] as int,
      );
      await c.submit();
      expect(c.solved, isTrue);
      c.dispose();
    }
  });
}
