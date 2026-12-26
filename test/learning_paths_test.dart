import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/controller/curriculum_controller.dart';
import 'package:lernraum/controller/path_exercise_controller.dart';
import 'package:lernraum/model/curriculum.dart';
import 'package:lernraum/model/learning_observation.dart';
import 'package:lernraum/model/learning_path.dart';
import 'package:lernraum/model/learning_progress.dart';
import 'package:lernraum/view/curriculum_page.dart';
import 'package:lernraum/view/curriculum_text.dart';
import 'package:lernraum/view/path_text.dart';

dynamic _load(String name) =>
    jsonDecode(File('assets/$name.json').readAsStringSync());
final _catalogs = {
  for (final s in CurriculumSubject.values)
    s: CurriculumCatalog.fromList(s, _load('curriculum/${s.name}') as List),
};
final _paths = {
  for (final e in _catalogs.entries)
    ...LearningPath.load(
      e.value,
      _load('paths/${e.key.name}') as Map<String, dynamic>,
    ),
};
final _links = PathLinks.fromMap(
  _paths,
  _load('paths/links') as Map<String, dynamic>,
);

CurriculumController _lesson(
  String goal,
  List<LearningObservation> events, {
  int index = 0,
  void Function(Map<String, dynamic>)? save,
  FoundationRouting? routing,
  PracticePrompt? Function(Iterable<String>)? suggest,
}) {
  final path = _paths[goal]!;
  final subject = goal.startsWith('M')
      ? CurriculumSubject.math
      : CurriculumSubject.german;
  return CurriculumController(
    _catalogs[subject]!,
    path.goal.grade,
    paths: _paths,
    links: _links,
    startGoal: path.goal,
    startIndex: index,
    routing: routing,
    suggest: suggest,
    onCheckpoint: save,
    onObservation: (event) async => events.add(event),
  );
}

void _answer(CurriculumController controller, bool correct) {
  final t = controller.task!;
  switch (t.kind) {
    case CurriculumTaskKind.order:
      for (final tile in controller.order) {
        controller.toggleTile(tile);
      }
      for (final tile in correct ? t.sequence : t.sequence.reversed) {
        controller.toggleTile(tile);
      }
    case CurriculumTaskKind.choice:
      controller.setInput(
        correct ? t.answer! : t.options.firstWhere((s) => s != t.answer),
      );
    case CurriculumTaskKind.number:
      controller.setInput(correct ? t.answer! : '99999999');
    default:
      throw StateError('Expected a closed task');
  }
}

void main() {
  test('All authored learning goals have independent routes, a fresh application and a reason', () async {
    expect(_paths, hasLength(80));
    final ids = <String>{};
    var count = 0;
    for (final p in _paths.values) {
      final goal = p.goal;
      final events = <LearningObservation>[];
      final c = _lesson(goal.id, events);
      final closed = goal.tasks.indexWhere((t) => t.closed);
      final app = p.applications[closed];
      final applied = app.transfer;
      for (final a in p.applications.toSet()) {
        expect(ids.add(a.id), isTrue);
        expect(
          goal.tasks.map((t) => t.prompt),
          isNot(contains(a.transfer.prompt)),
        );
      }
      expect(p.routes.length, greaterThanOrEqualTo(2));
      expect(p.routes.map((r) => r.model).toSet().length, p.routes.length);
      expect(goal.tasks.map((t) => t.prompt), isNot(contains(applied.prompt)));
      expect(app.reason.prompt, isNot(applied.prompt));
      expect(
        c.foundation?.goal.grade,
        goal.grade == 1 ? isNull : lessThan(goal.grade),
      );
      for (final i in goal.tasks.indexed) {
        c.selectTask(i.$1);
        expect(c.routes.first, p.routes[_links.primary(goal.id, i.$1)]);
      }
      c.selectTask(closed);
      expect(c.transfer, isNull);
      _answer(c, false);
      await c.submit();
      expect(c.needsStep, isFalse);
      await c.submit();
      expect(c.needsStep, isTrue);
      expect(c.routes.first, isNot(p.routes[_links.primary(goal.id, closed)]));
      final draft = (c.input, c.order.join(), c.attempt);
      for (final r in p.routes) {
        count++;
        final guide = (await c.openRoute(r))!;
        expect(
          guide.options,
          unorderedEquals([r.question.answer, r.question.distractor]),
        );
        guide.select(r.question.answer);
        await guide.check();
        expect(guide.correct, isTrue);
        guide.dispose();
        expect((c.input, c.order.join(), c.attempt), draft);
      }
      expect(events.where((e) => e.event == 'help'), hasLength(1));
      expect(events.where((e) => e.answered), hasLength(2));
      _answer(c, true);
      await c.submit();
      expect(c.solved, isTrue);
      expect(events.last.supported, isTrue);
      expect(events.last.helpKind, 'foundation');
      final check = c.transfer!;
      check.select(applied.answer);
      await check.check();
      expect(check.initialChoice, applied.answer);
      expect(check.correct, isNull);
      expect(events, hasLength(4));
      expect(check.current, app.reason);
      check.select(app.reason.answer);
      await Future.wait([check.check(), check.check()]);
      expect(events, hasLength(5));
      expect(events.last.taskId, app.id);
      expect(events.last.attemptId, isNot(c.attempt));
      expect(events.last.correct, isTrue);
      expect(events.last.supported, isFalse);
      expect(events.last.transfer, isTrue);
      expect(events.last.mode, 'assessment');
      expect(c.transfer, same(check));
      expect(
        LearningProgress(events, const ProgressRules()).transferred,
        isFalse,
      );
      c.dispose();
    }
    expect(count, 228);
    expect(ids, hasLength(122));
  });

  test(
    'Every actual round link enters an existing task of the correct grade',
    () {
      final rounds = _load('rounds') as Map;
      for (final group in ['math', 'mathPractice', 'reading']) {
        for (final t in (rounds[group] as List).cast<Map>()) {
          final target = _links.fromRound(t['id'] as String)!;
          final goal = target.source.goal;
          expect(goal.grade, lessThanOrEqualTo(t['grade'] as int));
          expect(goal.id.startsWith(group == 'reading' ? 'D' : 'M'), isTrue);
          expect(goal.tasks[target.index].prompt, isNotEmpty);
        }
      }
    },
  );

  test('A missing or wrong reason never creates a successful transfer and a failed write is retryable', () async {
    final p = _paths['M2.03']!;
    for (final firstCorrect in [true, false]) {
      var tries = 0;
      final controller = PathExerciseController(
        question: p.base.transfer,
        reason: p.base.reason,
        record: (correct, id, pattern, heard) async {
          expect(pattern, firstCorrect ? 'reason' : 'result');
          if (++tries == 1) throw const FileSystemException();
          expect(correct, isFalse);
        },
      );
      controller.select(
        firstCorrect ? p.base.transfer.answer : p.base.transfer.distractor,
      );
      await controller.check();
      await controller.check();
      expect(tries, 0);
      controller.select(
        firstCorrect ? p.base.reason.distractor : p.base.reason.answer,
      );
      await controller.check();
      expect(controller.failed, isTrue);
      expect(controller.correct, isNull);
      await controller.check();
      expect(controller.correct, isFalse);
      await controller.check();
      expect(tries, 2);
      controller.dispose();
    }
  });

  test('Open reflection and an unfinished checklist carry no assessment or raw text', () async {
    final events = <LearningObservation>[];
    final snapshots = <Map<String, dynamic>>[];
    final c = _lesson('D1.05', events, index: 1, save: snapshots.add);
    expect(c.task!.closed, isFalse);
    final guide = (await c.openRoute(c.routes.first))!;
    guide.select(guide.question.distractor);
    await guide.check();
    guide.dispose();
    expect(c.needsStep, isTrue);
    expect(c.transfer, isNull);
    for (final index in c.task!.steps.indexed) {
      c.setChecked(index.$1, true);
    }
    await c.submit();
    expect(events, isEmpty);
    expect(c.transfer, isNotNull);
    expect(snapshots.last, isNot(contains('input')));
    c.dispose();
  });

  test('Previously independent foundations stay optional and the chosen route survives resume', () async {
    const rules = ProgressRules();
    final routing = FoundationRouting(rules);
    final profileHistory = <LearningObservation>[];
    final p = _paths['M1.03']!;
    for (var i = 0; i < 2; i++) {
      routing.observe(
        LearningObservation(
          subject: 'mathematics',
          taskId: p.goal.taskId(i),
          competency: p.goal.competency,
          correct: true,
          supported: false,
          mode: 'practice',
        ),
      );
    }
    Map<String, dynamic>? draft;
    final c = _lesson(
      'M2.03',
      profileHistory,
      index: 1,
      save: (value) => draft = value,
      routing: routing,
    );
    _answer(c, false);
    await c.submit();
    await c.submit();
    expect(c.routes.first, _paths['M2.03']!.routes[1]);
    expect(c.routes, contains(p.routes[1]));
    final route = (await c.openRoute(c.routes.first))!;
    route.dispose();
    final restored = CurriculumController(
      c.catalog,
      2,
      paths: _paths,
      links: _links,
      checkpoint: draft,
      onObservation: (e) async => profileHistory.add(e),
    );
    expect(restored.usedRoute, isTrue);
    _answer(restored, true);
    await restored.submit();
    expect(profileHistory.last.helpKind, 'foundation');
    expect(profileHistory.last.attemptId, c.attempt);
    c.dispose();
    restored.dispose();
  });

  test('Every grade can receive optional review and recall after distinct evidence, never for a single repeated mistake', () {
    const rules = ProgressRules();
    for (final p in _paths.values) {
      final routing = PracticeRouting(rules);
      final goal = p.goal;
      final c = _lesson(
        goal.id,
        [],
        suggest: (ids) => routing.suggest(ids, today: '2026-12-10'),
      );
      void observe(String id, int day, bool good) {
        routing.observe(
          LearningObservation(
            subject: 'subject',
            taskId: id,
            competency: goal.competency,
            correct: good,
            supported: false,
            mode: id == p.base.id ? 'assessment' : 'practice',
            transfer: id == p.base.id,
            day: '2026-12-0$day',
          ),
        );
      }

      observe(goal.taskId(0), 1, false);
      observe(goal.taskId(0), 2, false);
      expect(c.suggestion, isNull);
      observe(p.base.id, 3, false);
      expect(c.suggestion!.recall, isFalse);
      expect(c.suggestion!.goal, goal);
      observe(p.base.id, 4, true);
      observe(goal.taskId(0), 5, true);
      expect(routing.suggest([goal.competency], today: '2026-12-06'), isNull);
      expect(c.suggestion!.recall, isTrue);
      expect(c.suggestion!.goal, goal);
      c.dispose();
    }
  });

  test('All 240 tasks have a focused detour, an application and a matching return suggestion', () async {
    var count = 0;
    for (final path in _paths.values) {
      final goal = path.goal;
      final events = <LearningObservation>[];
      final c = _lesson(goal.id, events);
      final seen = <String>{};
      for (final (index, task) in goal.tasks.indexed) {
        count++;
        c.selectTask(index);
        final primary = c.routes.first;
        final linked = c.starterRoute ?? c.foundationRoute!;
        expect(linked, isNot(primary));
        final example = (await c.openRoute(primary))!;
        example.select(example.question.distractor);
        await example.check();
        example.dispose();
        expect(c.routes.first, linked);
        final easier = (await c.openRoute(linked))!;
        expect(easier.source!.routes, contains(linked));
        easier.dispose();
        if (task.closed) {
          _answer(c, true);
          await c.submit();
        } else {
          for (final (i, _) in task.steps.indexed) {
            c.setChecked(i, true);
          }
        }
        final app = path.applications[index];
        final check = c.transfer!;
        expect(check.question, same(app.transfer));
        expect(check.reflection, app.reflection);
        if (seen.add(app.id)) {
          final before = events.length;
          check.select(app.transfer.answer);
          await check.check();
          expect(events, hasLength(before));
          check.select(app.reason.distractor);
          await check.check();
          expect(check.correct, isFalse);
          expect(c.needsStep, isTrue);
          expect(events.last.taskId, app.id);
          expect(events.last.correct, isFalse);
          expect(events, hasLength(before + 1));
          final choice = PathSuggestion.from(
            PracticePrompt(goal.competency, retryTask: app.id),
            [goal],
            _paths,
          )!;
          expect(path.applications[choice.taskIndex], same(app));
        } else {
          expect(check.correct, isFalse);
        }
      }
      c.dispose();
    }
    expect(count, 240);
  });

  test(
    'Clock, coins, subtraction and division keep their own starting points',
    () async {
      for (final (id, index, title) in [
        ('M1.07', 0, 'Zeiger unterscheiden'),
        ('M1.07', 2, 'Einen Euro dazulegen'),
        ('M2.03', 1, 'Zurückgehen'),
        ('M4.04', 4, 'Nullen beim Teilen'),
      ]) {
        final c = _lesson(id, [], index: index);
        _answer(c, false);
        await c.submit();
        await c.submit();
        expect(c.routes.first.title, title);
        c.dispose();
      }
    },
  );

  test(
    'Failure to record a guided example keeps help attached to the answer',
    () async {
      final path = _paths['M1.07']!;
      final events = <LearningObservation>[];
      final c = CurriculumController(
        _catalogs[CurriculumSubject.math]!,
        1,
        paths: _paths,
        links: _links,
        startGoal: path.goal,
        onObservation: (event) async {
          if (event.event == 'help') throw StateError('unavailable');
          events.add(event);
        },
      );
      final guide = await c.openRoute(c.routes.first);
      expect(c.routeSaveFailed, isTrue);
      expect(guide, isNotNull);
      guide!.dispose();
      _answer(c, true);
      await c.submit();
      expect(events.single.supported, isTrue);
      c.dispose();
    },
  );

  test(
    'Reading a guide without answering does not prompt a simpler prerequisite',
    () async {
      final c = _lesson('D2.03', []);
      _answer(c, false);
      await c.submit();
      final primary = c.routes.first;
      final draft = c.input;
      final guide = await c.openRoute(primary);
      guide!.dispose();
      expect(c.input, draft);
      expect(c.routes.first, same(primary));
      expect(c.needsStep, isFalse);
      await c.submit();
      expect(c.needsStep, isTrue);
      expect(c.routes.first.title, 'Beim Lesen handeln');
      c.dispose();
    },
  );

  testWidgets(
    'A child takes a guided detour and returns to a draft before an independent two-step question',
    (tester) async {
      tester.view.physicalSize = const Size(390, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final events = <LearningObservation>[];
      final c = _lesson('M2.03', events, index: 1);
      await tester.pumpWidget(
        MaterialApp(home: CurriculumPage(controller: c, focused: true)),
      );
      Future<void> tap(String label) async {
        final item = find.text(label);
        if (item.evaluate().isEmpty) {
          await tester.scrollUntilVisible(
            item,
            150,
            scrollable: find.byType(Scrollable).first,
          );
        }
        await tester.ensureVisible(item);
        await tester.pumpAndSettle();
        await tester.tap(item);
        await tester.pumpAndSettle();
      }

      await tester.enterText(find.byType(TextField), '29');
      await tap(CurriculumText.check);
      final path = c.path!;
      final application = path.applications[1];
      final step = path.routes[1];
      await tap(step.title);
      expect(find.text(step.model), findsOneWidget);
      expect(find.text(step.question.explanation), findsNothing);
      await tap(step.question.answer);
      await tap(PathText.check);
      expect(find.text(step.question.explanation), findsOneWidget);
      await tap(PathText.returnTask);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        '29',
      );
      await tester.enterText(find.byType(TextField), '44');
      await tap(CurriculumText.check);
      await tap(PathText.transfer);
      await tap(application.transfer.answer);
      await tap(PathText.chooseReason);
      expect(find.text(application.transfer.explanation), findsNothing);
      await tap(application.reason.answer);
      await tap(PathText.check);
      expect(events.last.transfer, isTrue);
      expect(events.last.correct, isTrue);
      await tap(PathText.returnTask);
      await tap(PathText.repeat);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        isEmpty,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
