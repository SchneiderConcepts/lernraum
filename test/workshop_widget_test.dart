import 'package:lernraum/view/storybook.dart';

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/model/learning_observation.dart';
import 'package:lernraum/view/workshops.dart';
import 'package:lernraum/view/number_house.dart';
import 'package:lernraum/view/workshop_strings.dart';

List<Map<String, dynamic>> _maps(Object? raw) =>
    (raw as List<Object?>).cast<Map<String, dynamic>>();

void main() {
  for (final kind in WorkshopKind.values) {
    testWidgets(
      '${kind.name} opens without configuration and collapses options on a narrow screen',
      (tester) async {
        tester.view.physicalSize = const Size(320, 740);
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final catalog =
            jsonDecode(File('assets/workshops.json').readAsStringSync()) as Map;
        await tester.pumpWidget(
          MaterialApp(
            home: WorkshopPage(
              grade: 1,
              kind: kind,
              tasks: _maps(catalog[kind.name]),
              onObservation: (_) async {},
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(StoryChoice<int>), findsNothing);
        expect(find.byType(StoryChoice<String>), findsNothing);
        final more = find.byTooltip(discoverMore);
        await tester.tap(more);
        await tester.pumpAndSettle();
        expect(find.byType(StoryChoice<int>), findsOneWidget);
        await tester.tap(more);
        await tester.pumpAndSettle();
        expect(find.byType(StoryChoice<int>), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }

  test('Exchange captions use singular Million and plain language', () {
    expect(
      WorkshopStrings.numberExchange(6, opening: false),
      '10 Hunderttausender ergeben 1 Million.',
    );
    expect(
      WorkshopStrings.numberExchange(6, opening: true),
      'Öffne 1 Million. Du erhältst 10 Hunderttausender.',
    );
  });

  testWidgets(
    'Dragging ten units bundles them, and buttons can open the same group',
    (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final catalog = jsonDecode(
        File('assets/workshops.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      await tester.pumpWidget(
        MaterialApp(
          home: WorkshopPage(
            grade: 1,
            kind: WorkshopKind.number,
            tasks: _maps(catalog['number']),
            initialCheckpoint: const {
              'version': 1,
              'task': 'bundle-20',
              'mode': 'practice',
            },
            onObservation: (_) async {},
          ),
        ),
      );
      final drag = find.byKey(const ValueKey('number-drag-bundle-0'));
      final target = find.byKey(const ValueKey('number-drop-1'));
      expect(drag, findsOneWidget);
      final start = tester.getCenter(drag);
      final end = tester.getCenter(target);
      final gesture = await tester.startGesture(start);
      await gesture.moveBy(const Offset(0, 25));
      await tester.pump();
      await gesture.moveTo(end);
      await tester.pumpAndSettle();
      await gesture.up();
      await tester.pumpAndSettle();
      expect(find.text('2 Zehnerschachteln'), findsOneWidget);
      expect(find.text('0 Einerwürfel'), findsOneWidget);
      expect(find.text('Gesamtwert 20'), findsOneWidget);
      expect(find.text('10 Einer ergeben 1 Zehner.'), findsOneWidget);
      await tester.ensureVisible(find.text('1 Zehner öffnen'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('1 Zehner öffnen'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.byKey(const ValueKey('number-box-0'))).data,
        '10 Einerwürfel',
      );
      expect(
        find.text('Öffne 1 Zehner. Du erhältst 10 Einer.'),
        findsOneWidget,
      );
      expect(
        tester.widget<Text>(find.byKey(const ValueKey('number-box-1'))).data,
        '1 Zehnerschachtel',
      );
    },
  );

  testWidgets(
    'The number house leaves one part open until the learner solves it',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final catalog = jsonDecode(
        File('assets/workshops.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      await tester.pumpWidget(
        MaterialApp(
          home: WorkshopPage(
            grade: 1,
            kind: WorkshopKind.number,
            tasks: _maps(catalog['number']),
            initialCheckpoint: const {
              'version': 1,
              'task': 'split-17',
              'mode': 'practice',
            },
            onObservation: (_) async {},
          ),
        ),
      );
      final house = find.byType(NumberHouse);
      final task = tester.widget<NumberHouse>(house).task;
      final answer = '${task.value - task.part!}';
      expect(
        find.descendant(of: house, matching: find.text('?')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: house, matching: find.text(answer)),
        findsNothing,
      );
      await tester.enterText(
        find.byKey(const ValueKey('number-answer')),
        answer,
      );
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: house, matching: find.text(answer)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: house, matching: find.text('?')),
        findsNothing,
      );
    },
  );

  testWidgets('Unsolved number tasks keep the answer out of the material', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final catalog = jsonDecode(
      File('assets/workshops.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    await tester.pumpWidget(
      MaterialApp(
        home: WorkshopPage(
          grade: 2,
          kind: WorkshopKind.number,
          tasks: _maps(catalog['number']),
          onObservation: (_) async {},
        ),
      ),
    );
    expect(find.byType(DropdownButtonFormField<int>), findsNothing);
    await tester.tap(find.text('Übung wechseln'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ausprobieren').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Üben').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Übung wechseln'));
    await tester.pumpAndSettle();
    expect(find.text('Zähle die Punkte.'), findsOneWidget);
    expect(find.byKey(const ValueKey('number-field')), findsOneWidget);
    expect(find.byKey(const ValueKey('number-total')), findsNothing);
    expect(find.text('Darstellung'), findsNothing);
    expect(find.text('Tipp öffnen'), findsNothing);
    await tester.tap(find.text('Hilf mir'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Eine volle Reihe hat 10 Punkte.'),
      findsOneWidget,
    );
    await tester.enterText(find.byKey(const ValueKey('number-answer')), '44');
    await tester.tap(find.text('Prüfen'));
    await tester.pumpAndSettle();
    expect(find.text('Gesamtwert 44'), findsOneWidget);

    await tester.tap(find.text('Übung wechseln'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mengen erkennen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Zahlen zerlegen').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Übung wechseln'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('number-equation')), findsNothing);
    expect(find.byKey(const ValueKey('number-answer')), findsOneWidget);
  });

  testWidgets(
    'Math can open an actual language task and return to the same draft',
    (tester) async {
      tester.view.physicalSize = const Size(900, 2000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final catalog = jsonDecode(
        File('assets/workshops.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      final observations = <LearningObservation>[];
      await tester.pumpWidget(
        MaterialApp(
          home: WorkshopPage(
            grade: 1,
            kind: WorkshopKind.number,
            tasks: _maps(catalog['number']),
            bridgeTasks: _maps(catalog['language']),
            links: _maps(catalog['workshopLinks']),
            onObservation: (observation) async => observations.add(observation),
          ),
        ),
      );
      expect(find.byType(DropdownButtonFormField<int>), findsNothing);
      await tester.tap(find.text('Übung wechseln'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ausprobieren').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Üben').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mengen erkennen'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Zahlen zerlegen').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Übung wechseln'));
      await tester.pumpAndSettle();

      final input = find.byKey(const ValueKey('number-answer'));
      await tester.enterText(input, '10');
      await tester.tap(find.text('Auftrag lesen und in Schritte teilen'));
      await tester.pumpAndSettle();
      expect(find.text('Sprachwerkstatt'), findsOneWidget);
      expect(find.text('Murmeln und Handlungsschritte'), findsWidgets);
      for (final id in ['tile-4', 'tile-2', 'tile-1']) {
        await tester.tap(find.byKey(ValueKey('language-tile-$id')));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text('Prüfen'));
      await tester.pumpAndSettle();
      expect(observations.single.subject, 'german');
      expect(observations.single.correct, isTrue);

      await tester.tap(find.text('Zurück zur Rechenaufgabe'));
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(input).controller?.text, '10');
      expect(find.text('Zahlenwerkstatt'), findsOneWidget);
      await tester.tap(find.text('Prüfen'));
      await tester.pumpAndSettle();
      expect(observations.map((observation) => observation.subject), [
        'german',
        'mathematics',
      ]);
      expect(observations.last.supported, isTrue);
      expect(observations.last.helpKind, 'bridge');
      expect(observations.last.correct, isTrue);
    },
  );
  testWidgets('Checking the tiles in exploration is private and reversible', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(680, 1140);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final catalog = jsonDecode(
      File('assets/workshops.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final observations = <LearningObservation>[];
    await tester.pumpWidget(
      MaterialApp(
        home: WorkshopPage(
          grade: 1,
          kind: WorkshopKind.language,
          tasks: _maps(catalog['language']),
          onObservation: (item) async => observations.add(item),
          onActivity: (item) async => observations.add(item),
        ),
      ),
    );
    final check = find.text('Prüfen');
    await tester.ensureVisible(check);
    await tester.tap(check);
    await tester.pumpAndSettle();
    expect(
      find.text('Ergänze deine Antwort und prüfe sie dann.'),
      findsOneWidget,
    );
    for (final tile in ['tile-3', 'tile-4', 'tile-1', 'tile-2']) {
      final piece = find.byKey(ValueKey('language-tile-$tile'));
      await tester.ensureVisible(piece);
      await tester.tap(piece);
      await tester.pumpAndSettle();
    }
    await tester.ensureVisible(check);
    await tester.tap(check);
    await tester.pumpAndSettle();
    expect(
      find.text('Du hast die passenden Wortbausteine gefunden.'),
      findsOneWidget,
    );
    expect(observations, isEmpty);
    final undo = find.text('Rückgängig');
    await tester.ensureVisible(undo);
    await tester.tap(undo);
    await tester.pumpAndSettle();
    expect(
      find.text('Du hast die passenden Wortbausteine gefunden.'),
      findsNothing,
    );
    expect(observations, isEmpty);
  });

  testWidgets('Ten visible cubes become one counting box and can be opened', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(680, 1140);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final catalog = jsonDecode(
      File('assets/workshops.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    await tester.pumpWidget(
      MaterialApp(
        home: WorkshopPage(
          grade: 1,
          kind: WorkshopKind.number,
          tasks: _maps(catalog['number']),
          onObservation: (_) async {},
        ),
      ),
    );
    for (var index = 0; index < 10; index++) {
      await tester.tap(find.text('Einen Einer dazugeben'));
      await tester.pumpAndSettle();
      expect(find.byKey(ValueKey('number-piece-0-$index')), findsOneWidget);
    }
    await tester.tap(find.text('10 Einer bündeln'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('number-piece-0-0')), findsNothing);
    expect(find.byKey(const ValueKey('number-piece-1-0')), findsOneWidget);
    expect(find.text('Gesamtwert 10'), findsOneWidget);
    await tester.ensureVisible(find.text('1 Zehner öffnen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1 Zehner öffnen'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('number-piece-0-9')), findsOneWidget);
    expect(find.byKey(const ValueKey('number-piece-1-0')), findsNothing);
    expect(find.text('Gesamtwert 10'), findsOneWidget);
  });
}
