import 'package:lernraum/controller/learning_session_controller.dart';
import 'package:lernraum/view/learning_session_routes.dart';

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
import 'package:lernraum/model/discovery_tasks.dart';
import 'package:lernraum/model/learning_world.dart';
import 'package:lernraum/model/learner_profile.dart';
import 'package:lernraum/model/learning_observation.dart';
import 'package:lernraum/model/learning_progress.dart';
import 'package:lernraum/model/profile_preferences.dart';
import 'package:lernraum/model/text_preferences.dart';
import 'package:lernraum/services/observation_writer.dart';
import 'package:lernraum/view/progress_report.dart';
import 'package:lernraum/view/round_strings.dart';
import 'package:lernraum/view/workshop_strings.dart';

class _Writer implements ObservationWriter {
  final events = <LearningObservation>[];
  @override
  Future<void> record(String id, LearningObservation event) async {
    events.add(event);
  }
}

Map<String, dynamic> _asset(String name) =>
    jsonDecode(File('assets/$name.json').readAsStringSync())
        as Map<String, dynamic>;
final _rounds = _asset('rounds'), _workshops = _asset('workshops');
void main() {
  for (final daily in [false, true]) {
    for (final focus in [false, true]) {
      testWidgets(
        'No scrolling when resizing home and changing text size (focus $focus, daily $daily)',
        (t) async {
          t.view.devicePixelRatio = 1;
          addTearDown(t.view.resetPhysicalSize);
          addTearDown(t.view.resetDevicePixelRatio);
          final root = Directory.systemTemp.createTempSync('home-sizes-');
          addTearDown(() => root.deleteSync(recursive: true));
          const p = LearnerProfile(id: 'demo', name: 'Melodie', grade: 1);
          final app = AppController.synthetic(
            ProfileStore.synthetic(root),
            _Writer(),
            [p],
            companionSettings: Checkpoints.synthetic(root),
          );
          addTearDown(app.dispose);
          for (final size in [100, 150]) {
            await t.runAsync(
              () => app.savePreferences(
                p.id,
                ProfilePreferences(
                  focusSteps: focus,
                  narration: NarrationMode.manual,
                  text: TextPreferences(size: size),
                ),
              ),
            );
            await t.pumpWidget(
              LernraumApp(
                controller: app,
                guardian: () => GuardianController(ReportVault(root)),
                rounds: _rounds,
                workshopData: _workshops,
              ),
            );
            await t.pumpAndSettle();
            final sessions = LearningSessionScope.maybeOf(
              t.element(find.byKey(const ValueKey('day-plan'))),
            )!;
            if (daily) sessions.choose(p.id, StartPace.easy, 3);
            expect(sessions.choice(p.id)?.goal, daily ? 3 : null);
            for (final screen in const [
              Size(320, 480),
              Size(320, 568),
              Size(393, 750),
              Size(568, 320),
              Size(800, 600),
              Size(1024, 600),
              Size(1024, 768),
              Size(1280, 720),
              Size(1366, 768),
              Size(1920, 1080),
              Size(2544, 1504),
            ]) {
              t.view.physicalSize = screen;
              await t.pumpAndSettle();
              final reason = '$size $screen';
              expect(t.takeException(), isNull, reason: reason);
              expect(find.byType(Scrollable), findsNothing, reason: reason);
              expect(
                DiscoveryArea.values.every(
                      (a) => find
                          .byKey(ValueKey(('subject', a)))
                          .hitTestable()
                          .evaluate()
                          .isNotEmpty,
                    ) ||
                    find
                        .text('Mehr Fächer')
                        .hitTestable()
                        .evaluate()
                        .isNotEmpty ||
                    find
                        .byTooltip('Mehr Fächer')
                        .hitTestable()
                        .evaluate()
                        .isNotEmpty,
                isTrue,
                reason: reason,
              );
              for (final label in ['Englisch', AppText.guardian]) {
                expect(
                  find.text(label).hitTestable().evaluate().isNotEmpty ||
                      find.byTooltip(label).hitTestable().evaluate().isNotEmpty,
                  isTrue,
                  reason: '$label $reason',
                );
              }
              if (!focus && size == 100 && screen.width >= 800) {
                for (final label in [
                  AppText.mathRound,
                  AppText.readingRound,
                  AppText.number,
                  AppText.language,
                  AppText.instructions,
                  'Meine Geschichte',
                ]) {
                  expect(
                    find.text(label).hitTestable(),
                    findsOneWidget,
                    reason: '$label $reason',
                  );
                }
              }
              if (screen.width >= 1280 && size == 100) {
                for (final area in DiscoveryArea.values) {
                  expect(
                    find.byKey(ValueKey(('subject', area))).hitTestable(),
                    findsOneWidget,
                    reason: reason,
                  );
                }
              }
            }
          }
          await t.pumpWidget(const SizedBox());
        },
      );
    }
  }
  testWidgets(
    'Music landscape keeps all nine subject shortcuts visible at the footer',
    (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(1908, 1128);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final root = Directory.systemTemp.createTempSync('music-subjects-');
      addTearDown(() => root.deleteSync(recursive: true));
      const p = LearnerProfile(id: 'demo', name: 'Melodie', grade: 2);
      final app = AppController.synthetic(
        ProfileStore.synthetic(root),
        _Writer(),
        [p],
        companionSettings: Checkpoints.synthetic(root),
      );
      addTearDown(app.dispose);
      await t.runAsync(
        () => app.designWorld(
          p.id,
          interest: 'music',
          decoration: WorldDecoration.tree,
          quiet: false,
        ),
      );
      await t.pumpWidget(
        LernraumApp(
          controller: app,
          guardian: () => GuardianController(ReportVault(root)),
          rounds: _rounds,
          workshopData: _workshops,
        ),
      );
      await t.pumpAndSettle();
      expect(find.text('Englisch').hitTestable(), findsOneWidget);
      expect(find.byType(Scrollable), findsNothing);
      await t.dragFrom(const Offset(600, 800), const Offset(0, -1600));
      await t.pumpAndSettle();
      expect(find.text('Noten zählen').hitTestable(), findsOneWidget);
      for (final a in DiscoveryArea.values) {
        final shortcut = find.byKey(ValueKey(('subject', a)));
        expect(shortcut.hitTestable(), findsOneWidget, reason: a.name);
        expect(
          t.getTopLeft(shortcut).dy,
          greaterThan(t.getBottomLeft(find.text('Noten zählen')).dy),
        );
        await t.tap(shortcut);
        await t.pumpAndSettle();
        expect(
          find.text(
            DiscoveryCatalog.forGrade(a, 2).first.question,
            findRichText: true,
          ),
          findsOneWidget,
        );
        for (int i = 0; i < 2; i++) {
          await t.tap(find.byType(BackButton));
          await t.pumpAndSettle();
        }
      }
      t.view.physicalSize = const Size(320, 568);
      await t.pumpAndSettle();
      expect(find.text('Englisch'), findsOneWidget);
      await t.pumpWidget(const SizedBox());
    },
  );
  final input = find.byKey(const ValueKey('practice-answer'));
  final start = find.byKey(const ValueKey('start-step'));
  final resume = find.byKey(const ValueKey('resume-lesson'));
  for (final (i, name) in [
    'Wolke',
    'Stern',
    'Farn',
    'See',
    'Mond',
    'Klee',
    'Sand',
    'Tau',
  ].indexed) {
    testWidgets('Rehearsal $name: correction, pause, re-entry and workshop', (
      t,
    ) async {
      final math = i.isEven;
      final large = i % 4 >= 2;
      final tip = (i >= 4) != large;
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = i < 4 ? const Size(360, 740) : const Size(320, 568);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final root = Directory.systemTemp.createTempSync('rehearsal-');
      addTearDown(() => root.deleteSync(recursive: true));
      final p = LearnerProfile(id: 'demo$i', name: name, grade: 1);
      final writer = _Writer();
      final app = AppController.synthetic(
        ProfileStore.synthetic(root),
        writer,
        [p],
      );
      addTearDown(app.dispose);
      await t.runAsync(
        () => app.savePreferences(
          p.id,
          ProfilePreferences(
            focusSteps: true,
            narration: NarrationMode.manual,
            text: TextPreferences(size: large ? 150 : 100),
          ),
        ),
      );
      await t.pumpWidget(
        LernraumApp(
          controller: app,
          guardian: () => GuardianController(ReportVault(root)),
          rounds: _rounds,
          workshopData: _workshops,
        ),
      );
      await t.pumpAndSettle();
      var stage = "math";
      Future<void> tap(Finder f) async {
        expect(f, findsOneWidget);
        expect(f.hitTestable(), findsOneWidget, reason: '$name $stage');
        await t.tap(f);
        await t.pumpAndSettle();
      }

      await tap(find.text(AppText.mathRound));
      await tap(start);
      expect(input.hitTestable(), findsOneWidget);
      await t.enterText(input, '6');
      if (large && i >= 4) {
        addTearDown(t.view.resetViewInsets);
        t.view.viewInsets = const FakeViewPadding(bottom: 260);
        await t.pumpAndSettle();
        await tap(find.byTooltip(RoundStrings.check));
        t.view.resetViewInsets();
        await t.pumpAndSettle();
      } else {
        await tap(find.text(RoundStrings.check));
      }
      expect(find.textContaining('Schau noch einmal'), findsOneWidget);
      if (tip) await tap(find.text('Hilf mir'));
      await t.enterText(input, '7');
      await t.pumpAndSettle();
      expect(find.textContaining('Schau noch einmal'), findsNothing);
      await tap(find.byTooltip(RoundStrings.pause));
      expect(input, findsNothing);
      expect(find.text(RoundStrings.resume).hitTestable(), findsOneWidget);
      await tap(find.text(RoundStrings.resume));
      expect(t.widget<TextField>(input).controller!.text, '7');
      await tap(find.byType(BackButton));
      expect(find.text(WorkshopStrings.skip), findsOneWidget);
      await tap(resume);
      expect(t.widget<TextField>(input).controller!.text, '7');
      await tap(find.text(RoundStrings.check));
      expect(find.text(RoundStrings.next), findsOneWidget);
      final attempts = writer.events.where((e) => e.answered);
      expect(attempts.map((e) => e.correct), [false, true]);
      expect(attempts.last.supported, tip);
      expect(writer.events.where((e) => e.event == 'pause'), hasLength(1));
      await tap(find.byType(BackButton));
      expect(resume, findsNothing);
      await tap(find.text('Etwas anderes machen'));
      if (math) {
        stage = "number";
        await tap(find.text(AppText.number));
        final bundle = find.text(WorkshopStrings.bundle[0]);
        for (var n = 0; n < 10; n++) {
          expect(bundle, findsNothing);
          await tap(find.text(WorkshopStrings.add));
        }
        await tap(bundle);
        expect(bundle, findsNothing);
        await tap(find.text(WorkshopStrings.undo));
        expect(bundle, findsOneWidget);
      } else {
        stage = "reading";
        await tap(find.text(AppText.readingRound));
        await tap(start);
        await tap(find.byKey(const ValueKey('practice-choice-0')));
        await tap(find.text(RoundStrings.check));
        stage = 'reading correction';
        await tap(find.byKey(const ValueKey('practice-choice-1')));
        await tap(find.text(RoundStrings.check));
        expect(find.text(RoundStrings.next).hitTestable(), findsOneWidget);
        expect(
          writer.events
              .where((e) => e.answered && e.subject == 'german')
              .map((e) => e.correct),
          [false, true],
        );
        await tap(find.byType(BackButton));
        expect(resume, findsNothing);
        stage = "instructions";
        await tap(find.text('Etwas anderes machen'));
        await tap(find.text(AppText.instructions));
        await tap(start);
        await tap(find.text('Den Stift nehmen', findRichText: true));
        await tap(find.text('Einen Kreis malen', findRichText: true));
        await tap(find.text(WorkshopStrings.check));
        await tap(find.text('Nächste Aufgabe'));
      }
      await t.pumpWidget(const SizedBox());
    });
  }
  testWidgets(
    'A child reaches both math activities directly with the path visible',
    (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(320, 568);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final root = Directory.systemTemp.createTempSync('math-trail-');
      addTearDown(() => root.deleteSync(recursive: true));
      const p = LearnerProfile(id: 'demo', name: 'See', grade: 1);
      final app = AppController.synthetic(
        ProfileStore.synthetic(root),
        _Writer(),
        [p],
        companionSettings: Checkpoints.synthetic(root),
      );
      addTearDown(app.dispose);
      await t.runAsync(
        () => app.savePreferences(
          p.id,
          const ProfilePreferences(
            focusSteps: true,
            narration: NarrationMode.manual,
            text: TextPreferences(size: 150),
          ),
        ),
      );
      await t.pumpWidget(
        LernraumApp(
          controller: app,
          guardian: () => GuardianController(ReportVault(root)),
          rounds: _rounds,
          workshopData: _workshops,
        ),
      );
      await t.pumpAndSettle();
      Future<void> tap(Finder f) async {
        expect(f.hitTestable(), findsOneWidget);
        await t.tap(f);
        await t.pumpAndSettle();
      }

      final path = find.byKey(const ValueKey('trail-progress'));
      expect(path.hitTestable(), findsOneWidget);
      await t.ensureVisible(find.text('Mehr Fächer'));
      await t.pumpAndSettle();
      await tap(find.text('Mehr Fächer'));
      await tap(find.text('Sachunterricht'));
      expect(path.hitTestable(), findsOneWidget);
      await tap(find.byType(BackButton));
      await tap(find.byType(BackButton));
      expect(find.byType(Scrollable), findsNothing);
      await t.pumpAndSettle();
      await tap(find.text('Etwas anderes machen'));
      await tap(find.text(AppText.number));
      expect(path.hitTestable(), findsOneWidget);
      expect(find.text('Übung wechseln').hitTestable(), findsOneWidget);
      expect(find.text(WorkshopStrings.add).hitTestable(), findsOneWidget);
      for (final title in ['Rechenhaus', 'Zahlenstrahl']) {
        await tap(find.text(title));
        expect(path.hitTestable(), findsOneWidget);
        expect(find.text('?'), findsOneWidget);
        await tap(find.byType(BackButton));
      }
      await t.pumpWidget(const SizedBox());
    },
  );
  test(
    'A fresh controller restores the station but not a pending answer',
    () async {
      final dir = await Directory.systemTemp.createTemp('rehearsal-restart-');
      addTearDown(() => dir.delete(recursive: true));
      const p = LearnerProfile(id: 'demo', name: 'Moos', grade: 1);
      final store = ProfileStore.synthetic(dir);
      await store.save([p]);
      final drafts = Checkpoints.synthetic(dir);
      final app = AppController.synthetic(store, _Writer(), [
        p,
      ], checkpoints: drafts);
      app.rememberRound(p, 'math', {'pendingNumber': '7'});
      await drafts.save(p.id, 'math', {'attemptId': 'one'});
      expect(app.roundDraft(p, 'math')?['pendingNumber'], '7');
      app.dispose();
      final reloaded = Checkpoints.synthetic(dir);
      await reloaded.load();
      final after = AppController.synthetic(
        store,
        _Writer(),
        await store.read(),
        checkpoints: reloaded,
      );
      addTearDown(after.dispose);
      expect(after.lastLesson(after.selected!), 'math');
      expect(after.roundDraft(after.selected!, 'math'), {'attemptId': 'one'});
    },
  );
  testWidgets(
    'Three assisted answers and a new transfer stay distinct in the report',
    (t) async {
      final rules = ProgressRules.fromMap(_workshops['rules'] as Map);
      const topic = 'curriculum:M1.01';
      final history = [
        for (var i = 0; i < 4; i++)
          LearningObservation(
            subject: 'mathematics',
            taskId: 'item$i',
            competency: topic,
            correct: true,
            supported: i < 3,
            helpKind: i < 3 ? 'hint' : null,
            mode: i < 3 ? 'practice' : 'assessment',
            transfer: i == 3,
            representation: 'symbolic',
            day: '2026-03-01',
            rules: rules.version,
          ),
      ];
      final result = LearningProgress(history, rules);
      expect(result.level, ProgressLevel.withSupport);
      expect(result.assisted, 3);
      expect(result.transferSuccesses, 1);
      expect(result.stable, isFalse);
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: ProgressReport(
                events: history,
                competencies: const {topic: 'Testziel'},
                labels: const {},
                rules: rules,
              ),
            ),
          ),
        ),
      );
      final label = find.text(ReportText.levels[ProgressLevel.withSupport]!);
      await t.ensureVisible(label);
      await t.pumpAndSettle();
      await t.tap(label);
      await t.pumpAndSettle();
      expect(find.text(ReportText.transfer(1, 1)), findsOneWidget);
      expect(find.text(ReportText.summary(result)), findsOneWidget);
      expect(find.textContaining('Übungstage 0'), findsOneWidget);
      expect(result.practiceTasks, isEmpty);
      final onlyTransfers = LearningProgress([
        for (var i = 1; i <= 3; i++)
          LearningObservation(
            subject: 'mathematics',
            taskId: 'new$i',
            competency: topic,
            mode: 'assessment',
            correct: false,
            supported: false,
            transfer: true,
            day: '2026-03-0$i',
            rules: rules.version,
          ),
      ], rules);
      expect(onlyTransfers.activityDays, isEmpty);
      expect(onlyTransfers.difficulty, isNull);
      expect(onlyTransfers.transferAttempts, hasLength(3));
      expect(result.practiceViews, isEmpty);
      expect(result.practiceAnswers, hasLength(3));
      final later = LearningProgress([
        ...history,
        for (final id in ['a', 'b'])
          LearningObservation(
            subject: 'mathematics',
            taskId: id,
            competency: topic,
            mode: 'practice',
            correct: true,
            supported: false,
            representation: 'diagram',
            day: '2026-03-02',
            rules: rules.version,
          ),
      ], rules);
      expect(later.practiceDays, {'2026-03-02'});
      expect(later.practiceTasks, {'a', 'b'});
      expect(later.practiceViews, {'diagram'});
      expect(later.transferSuccesses, 1);
      expect(ReportText.summary(later), contains('Übungstage 1'));
    },
  );
  testWidgets(
    'A tired learner can choose one attempt and finish without a correct answer',
    (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(320, 568);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final root = Directory.systemTemp.createTempSync('small-goal-');
      addTearDown(() => root.deleteSync(recursive: true));
      const p = LearnerProfile(id: 'moon', name: 'Mond', grade: 1);
      final writer = _Writer();
      final app = AppController.synthetic(
        ProfileStore.synthetic(root),
        writer,
        [p],
      );
      addTearDown(app.dispose);
      await app.savePreferences(
        p.id,
        const ProfilePreferences(
          focusSteps: true,
          narration: NarrationMode.manual,
          text: TextPreferences(size: 150),
        ),
      );
      await t.pumpWidget(
        LernraumApp(
          controller: app,
          guardian: () => GuardianController(ReportVault(root)),
          rounds: _rounds,
          workshopData: _workshops,
        ),
      );
      await t.pumpAndSettle();
      Future<void> tap(Finder f) async {
        await t.ensureVisible(f);
        await t.pumpAndSettle();
        await t.tap(f);
        await t.pumpAndSettle();
      }

      await tap(find.text('Heute'));
      await tap(find.text('Ich bin müde.'));
      await tap(find.text('So passt’s'));
      expect(find.text('Schon probiert · 0 von 1'), findsOneWidget);
      expect(writer.events, isEmpty);
      await tap(find.byKey(const ValueKey('start-suggestion')));
      await tap(start);
      expect(find.text('Einen Tipp holen'), findsOneWidget);
      await t.enterText(input, '0');
      await tap(find.text(RoundStrings.check));
      expect(writer.events.where((e) => e.answered), hasLength(1));
      await tap(find.text('Ziel erreicht · Für heute fertig'));
      expect(find.text('Heute'), findsOneWidget);
      expect(find.textContaining('Ziel erreicht'), findsNothing);
    },
  );
}
