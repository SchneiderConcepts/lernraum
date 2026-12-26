import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/model/learning_observation.dart';
import 'package:lernraum/view/rounds.dart';
import 'package:lernraum/view/round_math_visual.dart';

void main() {
  testWidgets('Picture help and round settings preserve the entered answer', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1160, 820);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final catalog =
        jsonDecode(File('assets/rounds.json').readAsStringSync()) as Map;
    await tester.pumpWidget(
      MaterialApp(
        home: RoundPage(
          grade: 1,
          kind: RoundKind.math,
          interestId: 'nature',
          tasks: (catalog['math'] as List).cast<Map<String, dynamic>>(),
          onObservation: (_) async {},
        ),
      ),
    );
    final field = find.byKey(const ValueKey('practice-answer'));
    expect(field.hitTestable(), findsOneWidget);
    expect(find.text('Prüfen').hitTestable(), findsOneWidget);
    expect(find.text('Bildhilfe öffnen'), findsNothing);
    expect(find.text('Aufgabe überspringen'), findsNothing);
    await tester.enterText(field, '7');
    await tester.tap(find.text('Hilf mir'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bildhilfe öffnen'));
    await tester.pumpAndSettle();
    expect(find.byType(RoundMathVisual), findsOneWidget);
    for (int i = 0; i < 2; i++) {
      await tester.tap(find.text('Runde ändern'));
      await tester.pumpAndSettle();
      expect(
        find.text('Aufgabe überspringen'),
        i == 0 ? findsOneWidget : findsNothing,
      );
    }
    expect(tester.widget<TextField>(field).controller!.text, '7');
  });

  testWidgets(
    'A child opens a reading hint, pauses and solves the original text',
    (tester) async {
      tester.view.physicalSize = const Size(680, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final catalog = jsonDecode(
        File('assets/rounds.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      final data = (catalog['reading'] as List<Object?>)
          .cast<Map<String, dynamic>>();
      final events = <LearningObservation>[];
      await tester.pumpWidget(
        MaterialApp(
          home: RoundPage(
            grade: 1,
            kind: RoundKind.reading,
            tasks: data,
            onObservation: (item) async => events.add(item),
          ),
        ),
      );
      expect(find.text('Was legt Mila in ihre Dose?'), findsOneWidget);
      expect(find.text('Text größer und mit mehr Abstand'), findsNothing);
      await tester.tap(find.text('Runde ändern'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Text größer und mit mehr Abstand'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Runde ändern'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hilf mir'));
      await tester.pumpAndSettle();
      expect(
        find.text('Lies den ersten Satz noch einmal. Was hat Mila?'),
        findsOneWidget,
      );
      await tester.tap(find.text('Pause machen'));
      await tester.pumpAndSettle();
      expect(find.text('Zeit für eine Pause'), findsOneWidget);
      await tester.tap(find.text('Zur Aufgabe zurück'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Einen Apfel'));
      await tester.tap(find.text('Prüfen'));
      await tester.pumpAndSettle();
      expect(
        find.text('Du hast die passende Antwort auf die Textfrage gefunden.'),
        findsOneWidget,
      );
      expect(events.map((item) => item.event), ['help', 'pause', 'answer']);
      expect(events.last.subject, 'german');
      expect(events.last.correct, isTrue);
      expect(events.last.supported, isTrue);

      await tester.tap(find.text('Nächste Aufgabe'));
      await tester.pumpAndSettle();
      expect(find.text('Wohin rollt der Ball?'), findsOneWidget);
    },
  );
}
