import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:lernraum/model/answer_pattern.dart';
import 'package:lernraum/model/answer_pattern_text.dart';
import 'package:lernraum/model/round_task.dart';
import 'package:lernraum/model/learning_world.dart';
import 'package:lernraum/model/profile_preferences.dart';
import 'package:lernraum/view/read_aloud.dart';
import 'package:lernraum/view/curriculum_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/controller/curriculum_controller.dart';
import 'package:lernraum/model/curriculum.dart';
import 'package:lernraum/model/learning_observation.dart';
import 'package:lernraum/model/learning_path.dart';
import 'package:lernraum/model/learning_progress.dart';

dynamic data(String file) =>
    jsonDecode(File('assets/$file.json').readAsStringSync());
final rules = ProgressRules.fromMap(data('workshops')['rules'] as Map);
final catalogs = {
  for (final s in CurriculumSubject.values)
    s: CurriculumCatalog.fromList(
      s,
      data('curriculum/${s.name}') as List,
      practice: data('practice/${s.name}') as Map<String, dynamic>,
    ),
};
final paths = {
  for (final e in catalogs.entries)
    ...LearningPath.load(
      e.value,
      data('paths/${e.key.name}') as Map<String, dynamic>,
    ),
};
final links = PathLinks.fromMap(
  paths,
  data('paths/links') as Map<String, dynamic>,
  bridges: data('paths/bridges') as Map<String, dynamic>,
);

void solve(CurriculumController c) {
  final t = c.task!;
  if (t.kind == CurriculumTaskKind.order) {
    for (final tile in t.sequence) {
      c.toggleTile(tile);
    }
  } else {
    c.setInput(t.answer!);
  }
}

void main() {
  test('Detect observable arithmetic differences and only propose questions for errors', () {
    String? probe(
      int a,
      int b,
      ArithmeticOperation operation,
      String response,
    ) => AnswerPattern.arithmetic(
      MathRoundTask(
        id: 'test',
        grade: 2,
        competency: 'test',
        first: a,
        second: b,
        operation: operation,
        instruction: '',
        hint: '',
        contexts: const {},
      ),
      response,
    );
    const minus = ArithmeticOperation.subtraction;
    const plus = ArithmeticOperation.addition;
    expect(probe(52, 18, minus, '46'), 'column-difference');
    expect(probe(52, 18, minus, '43'), 'digit-reversal');
    expect(probe(52, 18, minus, '70'), 'operation');
    expect(probe(25, 18, plus, '33'), 'carry');
    expect(probe(25, 18, plus, '43'), isNull);
    expect(probe(25, 18, plus, ''), isNull);
    expect(AnswerPattern.value(103, 13), 'zero-omitted');
    expect(AnswerPattern.value(27, 28), 'adjacent');
    expect(AnswerPattern.value(27, 37), 'ten-apart');
    expect(AnswerPattern.sequence(['a', 'b'], ['b', 'a']), 'reverse-order');
    for (final tag in [
      'column-difference',
      'digit-reversal',
      'operation',
      'carry',
    ]) {
      expect(AnswerPatternText.observation(tag), isNotEmpty);
      expect(AnswerPatternText.probe(tag), isNotNull);
    }
    expect(AnswerPatternText.probe(null), isNull);
  });
  testWidgets(
    'A first grader can reveal and hear choices separately without a duplicate prompt',
    (tester) async {
      final catalog = catalogs[CurriculumSubject.german]!;
      final events = <LearningObservation>[];
      final c = CurriculumController(
        catalog,
        1,
        startGoal: catalog.goals.first,
        onObservation: (e) async => events.add(e),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: SpeechScope(
            grade: 1,
            preferences: ProfilePreferences.defaultValues.copyWith(
              focusSteps: true,
              narration: NarrationMode.manual,
            ),
            child: CurriculumPage(controller: c, focused: true),
          ),
        ),
      );
      List<ReadAloud> controls() =>
          tester.widgetList<ReadAloud>(find.byType(ReadAloud)).toList();
      expect(controls().single.passage, contains(c.task!.context!));
      expect(controls().single.passage, contains(c.task!.prompt));
      expect(controls().single.autoStart, isTrue);
      expect(find.text(c.task!.answer!), findsNothing);
      final reveal = find.byIcon(Icons.arrow_forward_rounded).first;
      await tester.ensureVisible(reveal);
      await tester.tap(reveal);
      await tester.pumpAndSettle();
      final spoken = controls().where((r) => r.autoStart).single.passage;
      expect(spoken, isNot(contains(c.task!.prompt)));
      for (final choice in c.task!.options) {
        expect(spoken, contains(choice));
        expect(
          controls().where((r) => r.compact && r.passage == choice),
          hasLength(1),
        );
      }
      solve(c);
      await c.submit();
      expect(events.single.competency, c.goal!.competency);
      expect(events.single.supported, isFalse);
    },
  );
  testWidgets(
    'Only intentional playback of reading material changes evidence, including after a restart',
    (tester) async {
      final catalog = catalogs[CurriculumSubject.german]!;
      Map<String, dynamic>? draft;
      final events = <LearningObservation>[];
      final c = CurriculumController(
        catalog,
        1,
        startGoal: catalog.goals.firstWhere((g) => g.id == 'D1.03'),
        startIndex: 1,
        onObservation: (e) async => events.add(e),
        onCheckpoint: (d) => draft = d,
      );
      await tester.pumpWidget(
        MaterialApp(home: CurriculumPage(controller: c, focused: true)),
      );
      final controls = tester.widgetList<ReadAloud>(find.byType(ReadAloud));
      final instruction = controls.singleWhere((r) => r.autoStart);
      expect(instruction.onRead, isNull);
      expect(instruction.passage, contains(c.task!.prompt));
      expect(instruction.passage, isNot(contains(c.task!.context!)));
      expect(c.listening, isFalse);
      controls.singleWhere((r) => r.passage == c.task!.context!).onRead!();
      expect(events, isEmpty);
      c.useCompanion();
      final restored = CurriculumController(
        catalog,
        1,
        checkpoint: draft,
        onObservation: (e) async => events.add(e),
      );
      expect(restored.attempt, c.attempt);
      solve(restored);
      await restored.submit();
      expect(events.single.competency, 'language.listening.comprehension');
      expect(events.single.representation, 'spokenText');
      expect(events.single.helpKind, 'companion');
      expect(events.single.supported, isTrue);
      restored.restartTask();
      solve(restored);
      await restored.submit();
      expect(events.last.competency, 'curriculum:D1.03');
      expect(events.last.supported, isFalse);
      restored.dispose();
    },
  );

  test(
    'Every bridge crosses subjects, protects the draft and marks help',
    () async {
      for (final catalog in catalogs.values) {
        for (final g in catalog.goals) {
          final events = <LearningObservation>[];
          final c = CurriculumController(
            catalog,
            g.grade,
            paths: paths,
            links: links,
            startGoal: g,
            startIndex: g.tasks.indexWhere((t) => t.closed),
            onObservation: (e) async => events.add(e),
          );
          solve(c);
          final before = (c.input, c.order.join(), c.attempt);
          final step = (await c.openRoute(c.bridgeRoute!))!;
          expect(step.source!.goal.id[0], isNot(g.id[0]));
          expect(step.linkPrompt, isNotEmpty);
          step.dispose();
          expect((c.input, c.order.join(), c.attempt), before);
          await c.submit();
          expect(events.last.supported, isTrue);
          final session = DiscoverySession();
          expect(session.observe(events.first), isEmpty);
          expect(session.observe(events.last), contains(Discovery.connection));
          expect(events.last.competency, g.competency);
          c.dispose();
        }
      }
    },
  );

  test(
    'All 80 goals can consolidate through practice alone, then transfer',
    () async {
      var count = 0;
      final identifiers = <String>{};
      for (final catalog in catalogs.values) {
        for (final g in catalog.goals) {
          final history = <LearningObservation>[];
          var day = '2026-12-01';
          final c = CurriculumController(
            catalog,
            g.grade,
            paths: paths,
            links: links,
            startGoal: g,
            onObservation: (event) async {
              history.add(
                LearningObservation.fromJson({
                  ...event.toJson(),
                  'day': day,
                  'rules': rules.version,
                }),
              );
            },
          );
          final closed = g.tasks.indexed.where((pair) => pair.$2.closed);
          expect(
            g.tasks.map((t) => t.prompt).toSet().length,
            g.tasks.length,
            reason: g.id,
          );
          for (final (i, _) in closed) {
            count++;
            c.selectTask(i);
            expect(
              c.routes.first,
              paths[g.id]!.routes[links.primary(g.id, g.sourceIndex(i))],
            );
            expect(identifiers.add(g.taskId(i)), isTrue);
            solve(c);
            await c.submit();
            expect(c.solved, isTrue, reason: g.id);
            expect(history.last.supported, isFalse);
            expect(history.last.taskId, g.taskId(i));
            expect(
              c.transfer!.question,
              same(paths[g.id]!.applications[g.sourceIndex(i)].transfer),
            );
          }
          expect(LearningProgress(history, rules).stable, isFalse);
          day = '2026-12-04';
          c.selectTask(closed.first.$1);
          solve(c);
          await c.submit();
          expect(
            LearningProgress(history, rules).level,
            ProgressLevel.consolidated,
            reason: g.id,
          );
          final check = c.transfer!;
          check.select(check.question.answer);
          await check.check();
          check.select(check.reason!.answer);
          await check.check();
          expect(
            LearningProgress(history, rules).level,
            ProgressLevel.transfer,
            reason: g.id,
          );
          c.dispose();
        }
      }
      expect(count, 296);
      expect(paths, hasLength(80));
    },
  );
}
