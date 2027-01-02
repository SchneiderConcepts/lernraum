import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/controller/app_controller.dart';
import 'package:lernraum/controller/guardian_controller.dart';
import 'package:lernraum/infrastructure/checkpoints.dart';
import 'package:lernraum/infrastructure/profile_store.dart';
import 'package:lernraum/infrastructure/report_vault.dart';
import 'package:lernraum/main.dart';
import 'package:lernraum/model/app_text.dart';
import 'package:lernraum/model/learner_profile.dart';
import 'package:lernraum/model/learning_observation.dart';
import 'package:lernraum/model/learning_progress.dart';
import 'package:lernraum/model/learning_world.dart';
import 'package:lernraum/model/practice_catalog.dart';
import 'package:lernraum/model/round_task.dart';
import 'package:lernraum/services/observation_writer.dart';
import 'package:lernraum/view/guardian_page.dart';
import 'package:lernraum/view/progress_report.dart';
import 'package:lernraum/view/round_strings.dart';
import 'package:lernraum/view/rounds.dart';

const first = LearnerProfile(id: 'first', name: 'Stern', grade: 1);
const second = LearnerProfile(id: 'second', name: 'Wolke', grade: 2);
const subtraction = PracticeCatalog.subtraction;

LearningObservation answer(
  String id,
  String day, {
  bool correct = true,
  bool supported = false,
  String representation = 'symbolic',
  String event = 'answer',
  bool transfer = false,
}) => LearningObservation(
  subject: 'mathematics',
  taskId: id,
  competency: subtraction,
  correct: correct,
  supported: supported,
  mode: transfer ? 'assessment' : 'practice',
  representation: representation,
  event: event,
  day: day,
  transfer: transfer,
);

Map<String, dynamic> asset(String name) =>
    jsonDecode(File('assets/$name.json').readAsStringSync())
        as Map<String, dynamic>;

class _Writer implements ObservationWriter {
  @override
  Future<void> record(String id, LearningObservation event) async {}
}

void main() {
  test('Restored plans observe due dates and drop corrected retries', () {
    const rules = ProgressRules();
    final planned = PracticeRouting(rules)
      ..observe(answer('a', '2026-01-01'))
      ..observe(answer('b', '2026-01-02'));
    final next = PracticeRouting(rules)..restorePlan(planned.plan);
    expect(next.suggest([subtraction], today: '2026-01-04'), isNull);
    expect(
      next.suggest([subtraction], today: '2026-01-05')?.preferredTask,
      'b',
    );
    next.observe(answer('b', '2026-01-05'));
    expect(next.suggest([subtraction], today: '2026-01-06'), isNull);
    expect(
      next.suggest([subtraction], today: '2026-01-08')?.preferredTask,
      'b',
    );
    final retries = PracticeRouting(rules)
      ..observe(answer('x', '2026-01-01', correct: false))
      ..observe(answer('y', '2026-01-02', correct: false));
    final resumed = PracticeRouting(rules)..restorePlan(retries.plan);
    resumed.observe(answer('x', '2026-01-03'));
    expect(resumed.suggest([subtraction])?.retryTask, 'y');
    resumed.observe(answer('y', '2026-01-03', supported: true));
    expect(resumed.suggest([subtraction]), isNull);
  });

  test('Local choices survive restart without report access and clear with history', () async {
    final root = await Directory.systemTemp.createTemp('learner-plan');
    addTearDown(() => root.delete(recursive: true));
    Future<AppController> restart({
      bool enrolled = true,
      String version = '1',
    }) async {
      final settings = Checkpoints.synthetic(root);
      await settings.load();
      final app = AppController.synthetic(
        ProfileStore.synthetic(root),
        _Writer(),
        [first, second],
        companionSettings: settings,
        enrolled: enrolled,
        rules: ProgressRules(version: version),
      );
      addTearDown(app.dispose);
      return app;
    }

    final app = await restart();
    await app.saveObservation(first.id, answer('a', '2001-01-01'));
    await app.saveObservation(first.id, answer('b', '2001-01-02'));
    await app.seedRouting(second.id, [
      answer('c', '2001-01-01', correct: false),
      answer('d', '2001-01-02', correct: false),
    ]);
    final stored = await File('${root.path}/workspace.json').readAsString();
    for (final field in [
      'correct',
      'supported',
      '2001-01-01',
      '2001-01-02',
      'attemptId',
    ]) {
      expect(stored, isNot(contains(field)));
    }
    final next = await restart();
    expect(next.suggestPractice(first.id, [subtraction])?.preferredTask, 'b');
    expect(next.routing(first.id).prioritize([subtraction]), isEmpty);
    expect(next.suggestPractice(second.id, [subtraction])?.retryTask, 'd');
    expect(
      (await restart(version: '2')).suggestPractice(first.id, [subtraction]),
      isNull,
    );
    expect(
      (await restart(enrolled: false)).suggestPractice(first.id, [subtraction]),
      isNull,
    );
    await next.seedRouting(first.id, []);
    await next.removeProfile(second.id, () async {});
    final cleared = await restart();
    expect(cleared.suggestPractice(first.id, [subtraction]), isNull);
    expect(cleared.suggestPractice(second.id, [subtraction]), isNull);
  });

  test(
    'Difficulty requires recent incorrect answers on distinct tasks and days',
    () {
      final a = answer('a', '2026-12-01', correct: false);
      final b = answer('b', '2026-12-02', correct: false);
      const rules = ProgressRules();
      final routing = PracticeRouting(rules)..observe(a);
      expect(routing.suggest([subtraction]), isNull);
      routing.observe(answer('c', '2026-12-02', correct: false, event: 'skip'));
      routing.observe(answer('a', '2026-12-02', correct: false));
      expect(routing.suggest([subtraction]), isNull);
      routing.observe(a);
      routing.observe(b);
      expect(routing.suggest([subtraction])?.competency, subtraction);
      final evidence = LearningProgress([a, b], rules).difficulty;
      expect(evidence?.tasks, {'a', 'b'});
      expect(evidence?.days, {'2026-12-01', '2026-12-02'});
      routing.observe(answer('b', '2026-12-02', supported: true));
      expect(routing.suggest([subtraction]), isNull);
    },
  );

  test('Later recall confirms a strength, isolated errors preserve it, and first transfer is separate', () {
    const rules = ProgressRules(
      consolidationRevisits: 1,
      consolidationRate: .8,
    );
    final early = [
      answer('a', '2026-12-01'),
      answer('b', '2026-12-01'),
      answer('c', '2026-12-02', representation: 'story'),
    ];
    expect(LearningProgress(early, rules).stable, isFalse);
    final revisited = [...early, answer('a', '2026-12-03')];
    expect(LearningProgress(revisited, rules).independentRevisits, 1);
    expect(LearningProgress(revisited, rules).stable, isTrue);
    final one = [...revisited, answer('d', '2026-12-04', correct: false)];
    expect(LearningProgress(one, rules).stable, isTrue);
    final two = [...one, answer('e', '2026-12-05', correct: false)];
    expect(LearningProgress(two, rules).stable, isFalse);
    final supported = answer(
      'x',
      '2026-12-06',
      supported: true,
      transfer: true,
    );
    final repeated = answer('x', '2026-12-07', transfer: true);
    final fresh = answer('y', '2026-12-07', transfer: true);
    final withTransfer = LearningProgress([
      ...two,
      supported,
      repeated,
      fresh,
    ], rules);
    expect(withTransfer.transferAttempts, [supported, fresh]);
    expect(withTransfer.transferSuccesses, 1);
  });

  test('Focused catalog keeps arithmetic topics available at the appropriate grades', () {
    final rounds = asset('rounds');
    final tasks = [
      ...rounds['math'] as List,
      ...rounds['mathPractice'] as List,
    ].cast<Map<String, dynamic>>();
    for (final grade in [1, 2, 3, 4]) {
      final exercise = PracticeCatalog.round(
        RoundKind.math,
        tasks,
        grade,
        PracticeCatalog.crossing,
      )!;
      expect(exercise.grade, grade);
      expect(exercise.taskIds, hasLength(greaterThanOrEqualTo(5)));
      final items = tasks.where(
        (task) => exercise.taskIds.contains(task['id']),
      );
      expect(items.every(PracticeCatalog.crossesTen), isTrue);
      expect(
        items.map((task) => MathRoundTask.fromMap(task).answer).toSet().length,
        greaterThanOrEqualTo(3),
      );
    }
    for (final grade in [3, 4]) {
      for (final operation in ['multiplication', 'division']) {
        final exercise = PracticeCatalog.round(
          RoundKind.math,
          tasks,
          grade,
          'round.math.$operation',
        )!;
        expect(exercise.taskIds, hasLength(6));
      }
    }
  });

  test('Spaced recall suggests a familiar task only when its configured interval has passed', () {
    final routing = PracticeRouting(const ProgressRules(recallAfterDays: 4))
      ..observe(answer('first', '2026-12-01'))
      ..observe(answer('recent', '2026-12-02'));
    expect(routing.suggest([subtraction], today: '2026-12-05'), isNull);
    final due = routing.suggest([subtraction], today: '2026-12-06');
    expect(due?.competency, subtraction);
    expect(due?.preferredTask, 'recent');
    routing.observe(answer('recent', '2026-12-06'));
    expect(routing.suggest([subtraction], today: '2026-12-06'), isNull);
  });

  testWidgets(
    'The report identifies the observed Subtraktion difficulty and offers focused practice',
    (tester) async {
      String? selected;
      final events = [
        answer('a', '2026-12-01', correct: false),
        answer('b', '2026-12-02', correct: false),
      ];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListView(
              children: [
                ProgressReport(
                  events: events,
                  rules: const ProgressRules(),
                  competencies: const {subtraction: 'Subtrahieren'},
                  labels: const {},
                  crossingTasks: const {'a', 'b'},
                  canPractice: (id) => id == PracticeCatalog.crossing,
                  onPractice: (id) => selected = id,
                ),
              ],
            ),
          ),
        ),
      );
      final focus = find.text(
        '${ReportText.choosePractice} · ${ReportText.crossing}',
      );
      await tester.scrollUntilVisible(focus, 180);
      await tester.tap(focus);
      expect(selected, PracticeCatalog.crossing);
      expect(find.text(ReportText.focus), findsOneWidget);
    },
  );

  testWidgets(
    'Focused subtraction stories prefer the active profile theme and default to nature',
    (tester) async {
      tester.view.physicalSize = const Size(700, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final root = Directory.systemTemp.createTempSync('practice-story-theme-');
      addTearDown(() => root.deleteSync(recursive: true));
      final vault = ReportVault(root);
      final controller = AppController.synthetic(
        ProfileStore.synthetic(root),
        vault.childWriter,
        [first, second],
        companionSettings: Checkpoints.synthetic(root),
      );
      addTearDown(controller.dispose);
      await tester.runAsync(
        () => controller.designWorld(
          second.id,
          interest: 'space',
          decoration: WorldDecoration.tree,
          quiet: false,
        ),
      );
      await tester.pumpWidget(
        LernraumApp(
          controller: controller,
          guardian: () => GuardianController(vault),
          workshopData: asset('workshops'),
          rounds: asset('rounds'),
        ),
      );

      for (final (profile, theme) in [(first, 'nature'), (second, 'space')]) {
        controller.select(profile);
        await tester.pumpAndSettle();
        await tester.tap(find.text(AppText.mathRound));
        await tester.pumpAndSettle();
        expect(find.text(RoundStrings.practiceTopics), findsNothing);
        await tester.tap(find.text('Runde ändern'));
        await tester.pumpAndSettle();
        await tester.tap(find.text(RoundStrings.practiceTopics));
        await tester.pumpAndSettle();
        await tester.tap(find.text(ReportText.stories));
        await tester.pumpAndSettle();

        final page = tester.widget<RoundPage>(find.byType(RoundPage));
        expect(page.storyPractice, isTrue);
        expect(page.interestId, theme);
        final story = (page.tasks.first['contexts'] as Map)[theme] as String;
        expect(find.text(story), findsOneWidget);

        Navigator.of(tester.element(find.byType(RoundPage)))
            .popUntil((route) => route.isFirst);
        await tester.pumpAndSettle();
      }
    },
  );

  testWidgets(
    'A guardian can choose practice for another profile and the report locks before the lesson',
    (tester) async {
      tester.view.physicalSize = const Size(700, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final root = Directory.systemTemp.createTempSync('practice-profiles-');
      addTearDown(() => root.deleteSync(recursive: true));
      final vault = ReportVault(root);
      final gate = GuardianController(vault, approve: (_) async => true);
      final controller = AppController.synthetic(
        ProfileStore.synthetic(root),
        vault.childWriter,
        [first, second],
      );
      addTearDown(controller.dispose);

      controller.seedRouting(first.id, [
        answer('a', '2026-12-01', correct: false),
        answer('b', '2026-12-02', correct: false),
      ]);
      expect(
        controller.suggestPractice(first.id, [subtraction])?.competency,
        subtraction,
      );
      expect(controller.suggestPractice(second.id, [subtraction]), isNull);

      final code = (await tester.runAsync(() async {
        final credential = await gate.beginEnrollment('Test');
        await gate.enroll(credential);
        return credential;
      }))!;

      await tester.pumpWidget(
        LernraumApp(
          controller: controller,
          guardian: () => gate,
          workshopData: asset('workshops'),
          rounds: asset('rounds'),
        ),
      );
      final entry = find.text(AppText.guardian);
      await tester.ensureVisible(entry);
      await tester.runAsync(() async {
        await tester.tap(entry);
        await tester.pump(const Duration(milliseconds: 400));
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), code);
      await tester.runAsync(() async {
        await tester.tap(find.text(AppText.unlock));
        for (var i = 0; i < 100 && !gate.isUnlocked; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 10));
        }
        await tester.pump();
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await tester.pump();
      expect(gate.isUnlocked, isTrue);
      final profileMenu = find.byType(DropdownMenu<LearnerProfile>);
      await tester.tap(
        find.descendant(of: profileMenu, matching: find.byType(TextField)),
      );
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await tester.tap(
          find.text(AppText.profileLabel(second.name, second.grade, null)).last,
        );
        await tester.pump(const Duration(milliseconds: 400));
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await tester.pump();
      await tester.ensureVisible(find.text(ReportText.practiceTopics));
      await tester.pump();
      await tester.tap(find.text(ReportText.practiceTopics));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.ensureVisible(find.text(ReportText.crossing));
      await tester.pump();
      await tester.tap(find.text(ReportText.crossing));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      expect(controller.selected, second);
      expect(gate.isUnlocked, isFalse);
      final exercise = tester.widget<RoundPage>(find.byType(RoundPage));
      expect(
        ModalRoute.of(tester.element(find.byType(RoundPage)))?.isCurrent,
        isTrue,
      );
      expect(find.byType(GuardianPage), findsNothing);
      expect(exercise.grade, second.grade);
      expect(exercise.tasks.every(PracticeCatalog.crossesTen), isTrue);
      expect(find.text(ReportText.focus), findsNothing);
    },
  );
}
