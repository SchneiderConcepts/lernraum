import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/controller/round_controller.dart';
import 'package:lernraum/model/learning_observation.dart';
import 'package:lernraum/model/round_task.dart';

final data = jsonDecode(
  File('assets/rounds.json').readAsStringSync(),
) as Map<String, dynamic>;

List<Map<String, dynamic>> maps(String kind) =>
    (data[kind] as List<Object?>).cast<Map<String, dynamic>>();

void main() {
  test(
    'All four grades contain selectable rounds with explicit report labels',
    () {
      final catalog = <RoundTask>[
        ...maps('math')
            .where((map) => map.containsKey('op'))
            .map(MathRoundTask.fromMap),
        ...maps('math')
            .where((map) => map.containsKey('topic'))
            .map(TopicRoundTask.fromMap),
        ...maps('reading').map(ReadingRoundTask.fromMap),
      ];
      expect(catalog.length, 168);
      final labels = data['labels'] as Map<String, dynamic>;
      for (final task in catalog) {
        expect(labels[task.competency], isA<String>());
      }
      for (final kind in RoundKind.values) {
        final rounds = RoundController(
          preferredGrade: 4,
          kind: kind,
          tasks: maps(kind.name),
          onObservation: (_) async {},
        );
        addTearDown(rounds.dispose);
        expect(rounds.grades, [1, 2, 3, 4]);
        expect(rounds.numberOfRounds, kind == RoundKind.math ? 5 : 4);
        rounds.selectGrade(1);
        expect(rounds.numberOfRounds, kind == RoundKind.math ? 7 : 4);
        expect(rounds.length, kind.defaultSize);
      }
    },
  );

  test(
    'Resuming a task preserves attributed help without exposing its answer',
    () async {
      final events = <LearningObservation>[];
      Map<String, dynamic>? checkpoint;
      RoundController open() => RoundController(
        preferredGrade: 1,
        kind: RoundKind.math,
        tasks: maps('math'),
        onObservation: (item) async => events.add(item),
        initialCheckpoint: checkpoint,
        onCheckpoint: (value) => checkpoint = value,
      );
      final first = open();
      await first.toggleHelp(RoundHelp.hint);
      await first.toggleHelp(RoundHelp.hint);
      await first.toggleHelp(RoundHelp.hint);
      await first.toggleHelp(RoundHelp.visual);
      expect(events.map((event) => event.helpKind), ['hint', 'visual']);
      await first.setPaused(true);
      first.dispose();

      final resumed = open();
      addTearDown(resumed.dispose);
      await resumed.toggleHelp(RoundHelp.hint);
      await resumed.submit(numberAnswer: '7');
      expect(events.map((event) => event.event), [
        'help',
        'help',
        'pause',
        'answer',
      ]);
      expect(events.last.correct, isTrue);
      expect(events.last.supported, isTrue);
      expect(events.last.representation, 'visual');
      expect(events.map((event) => event.attemptId).toSet(), hasLength(1));
      expect(
        checkpoint!.keys,
        isNot(contains(anyOf('answer', 'correct', 'solved'))),
      );

      await resumed.next();
      await resumed.submit(numberAnswer: '5');
      expect(events.last.taskId, 'g1-02');
      expect(events.last.attemptId, isNot(events.first.attemptId));
      expect(events.last.supported, isFalse);
    },
  );

  test(
    'Only a two-digit reversal marker is recorded, never the entered number',
    () async {
      final events = <LearningObservation>[];
      final round = RoundController(
        preferredGrade: 2,
        kind: RoundKind.math,
        tasks: maps('math'),
        onObservation: (item) async => events.add(item),
      );
      addTearDown(round.dispose);
      await round.next();
      await round.next();
      await round.next();
      expect(round.task?.id, 'g2-04');
      await round.submit(numberAnswer: '25');
      await round.submit(numberAnswer: '52');
      expect(events.where((event) => event.event == 'skip'), hasLength(3));
      final reversed = events.firstWhere((event) => event.event == 'answer');
      expect(reversed.errorPattern, 'digit-reversal');
      expect(events.last.correct, isTrue);
      expect(events.last.errorPattern, isNull);
      expect(jsonEncode(reversed.toJson()), isNot(contains('"25"')));
    },
  );

  test('Reading selections are validated and child navigation creates no scored event', () async {
    final events = <LearningObservation>[];
    final round = RoundController(
      preferredGrade: 1,
      kind: RoundKind.reading,
      tasks: maps('reading'),
      onObservation: (item) async => events.add(item),
    );
    addTearDown(round.dispose);
    await round.submit();
    round.selectChoice(90);
    await round.submit();
    await round.toggleHelp(RoundHelp.visual);
    expect(events, isEmpty);
    round.selectChoice(0);
    await round.submit();
    await round.toggleHelp(RoundHelp.hint);
    await round.setPaused(true);
    round.selectChoice(1);
    expect(round.choice, 0);
    await round.setPaused(false);
    round.selectChoice(1);
    await round.submit();
    expect(events.map((event) => event.event), [
      'answer',
      'help',
      'pause',
      'answer',
    ]);
    expect(events.last.correct, isTrue);
    expect(events.last.supported, isTrue);
    expect(events.last.representation, 'text');
    await round.next();
    expect(round.position, 1);
    expect(round.choice, isNull);
  });
  test('Opening a suggested foundation is optional and attributed to later answers', () async {
    final events = <LearningObservation>[];
    final round = RoundController(
      preferredGrade: 1,
      kind: RoundKind.math,
      tasks: maps('math'),
      onObservation: (item) async => events.add(item),
    );
    addTearDown(round.dispose);
    await round.submit(numberAnswer: '6');
    expect(round.offersFoundation, isFalse);
    await round.submit(numberAnswer: '8');
    expect(round.offersFoundation, isTrue);
    expect(events, hasLength(2));
    await round.useFoundation();
    expect(events.last.helpKind, 'foundation');
    expect(events.last.event, 'help');
    await round.submit(numberAnswer: '7');
    expect(events.last.correct, isTrue);
    expect(events.last.supported, isTrue);
    expect(events.last.attemptId, events.first.attemptId);
  });
}
