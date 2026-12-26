import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/controller/round_controller.dart';
import 'package:lernraum/model/learning_observation.dart';
import 'package:lernraum/model/round_task.dart';
import 'package:lernraum/model/text_preferences.dart';
import 'package:lernraum/view/display_typography.dart';
import 'package:lernraum/view/round_strings.dart';
import 'package:lernraum/view/rounds.dart';

final _asset = jsonDecode(
  File('assets/rounds.json').readAsStringSync(),
) as Map<String, dynamic>;
final _math = (_asset['math'] as List<Object?>).cast<Map<String, dynamic>>();
const _answers = {
  MathTopic.measurement: {
    1: [
      'Ein Bett',
      'Ein gefüllter Schulrucksack',
      'Mit einem Messbecher',
      '3 Euro',
      'Der Schulbeginn',
    ],
    2: ['Zentimeter', '100 cm', '3 Liter', '1 Stunde', '35 Cent'],
    3: ['240 cm', '2000 g', '4 Becher', '9:15 Uhr', '40 Cent'],
    4: ['3250 m', '6250 g', '3 Liter', '1 Stunde 25 Minuten', '6 Euro 50 Cent'],
  },
  MathTopic.geometry: {
    1: ['A', 'C', '4', 'Eine Kugel', 'Kreis'],
    2: ['C', 'An einen Quader', '6', 'H', '6'],
    3: ['18 m', '32 cm', '15 cm', 'C', '4'],
    4: ['9', '28 m²', '36 m', '6 cm', '12 m²'],
  },
  MathTopic.data: {
    1: ['Apfel', '4', 'Gelb', 'Malen und Lesen', '5'],
    2: ['8', '13', '4', 'Puzzle', '16'],
    3: ['12', '25', '8', '40', 'Tierpark'],
    4: ['110', '25', '40', '15', '20'],
  },
};

void main() {
  test(
    'Every grade has a full round with verified answers for each topic',
    () async {
      final controller = RoundController(
        preferredGrade: 1,
        kind: RoundKind.math,
        tasks: _math,
        onObservation: (_) async {},
        configuredRoundSize: _asset['mathRoundSize'] as int,
      );
      addTearDown(controller.dispose);
      for (final grade in [1, 2, 3, 4]) {
        controller.selectGrade(grade);
        final topicStart = grade <= 2 ? 4 : 2;
        expect(controller.numberOfRounds, topicStart + 3);
        expect(controller.roundTopic(topicStart - 1), isNull);
        for (final (index, topic) in MathTopic.values.indexed) {
          final round = topicStart + index;
          controller.selectRound(round);
          expect(controller.roundTopic(round), topic);
          expect(controller.length, 5);
          final answerPositions = <int>{};
          for (final answer in _answers[topic]![grade]!) {
            final task = controller.task! as TopicRoundTask;
            expect(task.topic, topic, reason: task.id);
            expect(task.grade, grade, reason: task.id);
            expect(task.choices[task.answerIndex], answer, reason: task.id);
            expect(task.hint, isNotEmpty, reason: task.id);
            expect(task.example, isNotEmpty, reason: task.id);
            expect(
              task.choices.indexed.where((choice) => task.matches(choice.$1)!),
              [(task.answerIndex, answer)],
              reason: task.id,
            );
            answerPositions.add(task.answerIndex);
            await controller.next();
          }
          expect(answerPositions, {0, 1, 2});
          expect(controller.finished, isTrue);
        }
      }
    },
  );

  test(
    'The task-specific example is optional and its use survives resume',
    () async {
      final events = <LearningObservation>[];
      Map<String, dynamic>? checkpoint;
      RoundController open() => RoundController(
        preferredGrade: 3,
        kind: RoundKind.math,
        tasks: _math,
        onObservation: (event) async => events.add(event),
        onCheckpoint: (value) => checkpoint = value,
        initialCheckpoint: checkpoint,
      );
      final controller = open()..selectRound(4);
      final task = controller.task! as TopicRoundTask;
      expect(task.topic, MathTopic.data);
      controller.selectChoice(9);
      await controller.submit();
      expect(events, isEmpty);
      controller.selectChoice((task.answerIndex + 1) % 3);
      await controller.submit();
      expect(controller.offersFoundation, isFalse);
      await controller.submit();
      expect(controller.offersFoundation, isTrue);
      await controller.useFoundation();
      expect(controller.helpVisible(RoundHelp.foundation), isTrue);
      controller.dispose();

      final resumed = open();
      addTearDown(resumed.dispose);
      expect(resumed.task!.id, task.id);
      expect(resumed.helpVisible(RoundHelp.foundation), isTrue);
      resumed.selectChoice(task.answerIndex);
      await resumed.submit();
      expect(events.last.correct, isTrue);
      expect(events.last.subject, 'mathematics');
      expect(events.last.competency, 'round.math.data');
      expect(events.last.representation, 'visual');
      expect(events.last.supported, isTrue);
      expect(events.last.helpKind, 'foundation');
      expect(events.map((event) => event.attemptId).toSet(), hasLength(1));
    },
  );

  testWidgets(
    'Named math rounds and diagram text fit a narrow screen with larger type',
    (tester) async {
      tester.view.physicalSize = const Size(320, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      const preferences = TextPreferences(size: 150, line: 160, letter: 12);
      final events = <LearningObservation>[];
      final theme = ThemeData();
      await tester.pumpWidget(
        MaterialApp(
          theme: theme.copyWith(
            textTheme: DisplayTypography.adjustTheme(
              theme.textTheme,
              preferences,
            ),
          ),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: DisplayTypography.scale(
                TextScaler.noScaling,
                preferences,
              ),
            ),
            child: child!,
          ),
          home: RoundPage(
            grade: 1,
            kind: RoundKind.math,
            tasks: _math,
            onObservation: (event) async => events.add(event),
          ),
        ),
      );
      await tester.tap(find.byTooltip('Runde ändern'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('round-choice-1-0')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Daten').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Daten').last);
      await tester.pumpAndSettle();
      final topic = _math.map((map) => map['id']).toList().indexOf('data-1-01');
      final task = TopicRoundTask.fromMap(_math[topic]);
      expect(find.text(task.question), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text(RoundStrings.showDiagramText),
        120,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(RoundStrings.showDiagramText));
      await tester.pumpAndSettle();
      expect(find.text('5 Kästchen'), findsOneWidget);
      final choice = find.byKey(
        ValueKey('practice-choice-${task.answerIndex}'),
      );
      await tester.scrollUntilVisible(
        choice,
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(choice);
      await tester.scrollUntilVisible(
        find.text(RoundStrings.check),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(RoundStrings.check));
      await tester.pumpAndSettle();
      expect(events.single.correct, isTrue);
      expect(tester.takeException(), isNull);
    },
  );
}
