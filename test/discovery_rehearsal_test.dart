import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/controller/app_controller.dart';
import 'package:lernraum/controller/discovery_controller.dart';
import 'package:lernraum/controller/guardian_controller.dart';
import 'package:lernraum/controller/practice_cursor.dart';
import 'package:lernraum/infrastructure/checkpoints.dart';
import 'package:lernraum/infrastructure/profile_store.dart';
import 'package:lernraum/infrastructure/report_vault.dart';
import 'package:lernraum/main.dart';
import 'package:lernraum/model/discovery_tasks.dart';
import 'package:lernraum/model/learner_profile.dart';
import 'package:lernraum/model/learning_world.dart' show WorldDecoration;
import 'package:lernraum/model/learning_observation.dart';
import 'package:lernraum/model/profile_preferences.dart';
import 'package:lernraum/model/text_preferences.dart';
import 'package:lernraum/services/observation_writer.dart';
import 'package:lernraum/view/read_aloud.dart';

class _Recorder implements ObservationWriter {
  final events = <LearningObservation>[];
  @override
  Future<void> record(String id, LearningObservation event) async {
    events.add(event);
  }
}

Map<String, dynamic> _asset(String name) =>
    jsonDecode(File('assets/$name.json').readAsStringSync())
        as Map<String, dynamic>;
final rounds = _asset('rounds'), workshops = _asset('workshops');
const names = [
  'Wolke',
  'Stern',
  'Farn',
  'See',
  'Mond',
  'Klee',
  'Sand',
  'Tau',
  'Moos',
  'Nebel',
  'Wiese',
  'Wind',
];
void main() {
  for (int grade = 1; grade <= 4; grade++) {
    test(
      'Grade $grade: restart, profile isolation, trials and path cap',
      () async {
        final dir = Directory.systemTemp.createTempSync('discovery-store-');
        addTearDown(() => dir.deleteSync(recursive: true));
        final recorder = _Recorder();
        final a = LearnerProfile(id: 'one', name: 'A', grade: grade);
        final b = LearnerProfile(id: 'two', name: 'B', grade: grade);
        final settings = Checkpoints.synthetic(
          Directory('${dir.path}/settings'),
        );
        final drafts = Checkpoints.synthetic(Directory('${dir.path}/drafts'));
        AppController start(Checkpoints d, Checkpoints s) =>
            AppController.synthetic(
              ProfileStore.synthetic(dir),
              recorder,
              [a, b],
              checkpoints: d,
              companionSettings: s,
            );
        var app = start(drafts, settings);
        DiscoveryController open(LearnerProfile p) => DiscoveryController(
          p.grade,
          PracticeCursor(app, p),
          () => app.exploreForDino(p.id),
        )..open(DiscoveryArea.science);
        Future<void> waitForStep(int target) async {
          for (var n = 0; n < 200 && app.dinoFor(a.id).steps < target; n++) {
            await Future<void>.delayed(const Duration(milliseconds: 10));
          }
          expect(app.dinoFor(a.id).steps, target);
        }

        var c = open(a);
        c.choose(c.task.distractors.first);
        c.checkSelection();
        c.choose(c.task.distractors.first);
        c.checkSelection();
        c.project();
        c.next();
        expect(c.phase, DiscoveryPhase.retry);
        expect(app.dinoFor(a.id).steps, 0);
        c.choose(c.task.solution.first);
        c.checkSelection();
        c.project();
        c.moveStep(1);
        await waitForStep(1);
        await drafts.save('barrier', 'test', null);
        c.dispose();
        app.dispose();
        final d = Checkpoints.synthetic(
              Directory.fromUri(dir.uri.resolve('drafts/')),
            ),
            s = Checkpoints.synthetic(
              Directory.fromUri(dir.uri.resolve('settings/')),
            );
        await d.load();
        await s.load();
        app = start(d, s);
        addTearDown(app.dispose);
        c = open(a);
        addTearDown(c.dispose);
        expect(c.index, 0);
        expect(c.phase, DiscoveryPhase.project);
        expect(c.step, 1);
        expect(c.completed, 1);
        c.next(skip: true);
        expect(c.index, 1);
        expect(app.dinoFor(a.id).steps, 1);
        final other = open(b);
        addTearDown(other.dispose);
        expect(other.index, 0);
        expect(app.dinoFor(b.id).steps, 0);
        final promoted = open(a.withGrade(grade % 4 + 1));
        addTearDown(promoted.dispose);
        expect(promoted.index, 0);
        c.open(DiscoveryArea.science, position: 0);
        c.choose(c.task.solution.first);
        c.checkSelection();
        c.choose(c.task.solution.first);
        c.checkSelection();
        expect(c.completed, 1);
        expect(app.dinoFor(a.id).steps, 1);
        c.next();
        for (int n = 0; n < 449; n++) {
          if (c.task.format == DiscoveryFormat.number) {
            for (final digit in c.task.solution.single.split('')) {
              c.digit(int.parse(digit));
            }
            c.checkNumber();
          } else {
            c.task.solution.forEach(c.choose);
            c.checkSelection();
          }
          expect(c.completed, n + 2);
          c.next();
        }
        await waitForStep(15);
        await d.save('barrier', 'test', null);
        expect(c.completed, 450);
        expect(c.area, DiscoveryArea.science);
        expect(c.index, 0);
        expect(app.dinoFor(b.id).steps, 0);
        expect(recorder.events, isEmpty);
        Future<void> switchTo(String theme) => app.designWorld(
          a.id,
          interest: theme,
          decoration: WorldDecoration.tree,
          quiet: false,
        );
        await switchTo('space');
        expect(app.dinoFor(a.id).steps, 0);
        final fresh = open(a);
        addTearDown(fresh.dispose);
        expect(fresh.completed, 0);
        fresh.choose(fresh.task.solution.single);
        fresh.checkSelection();
        await switchTo('nature');
        expect(app.dinoFor(a.id).steps, 15);
        final prior = open(a);
        addTearDown(prior.dispose);
        expect(prior.completed, 450);
        expect(app.completedSubjectWorlds(a), {'nature'});
        expect(app.completedWorlds(a.id), {'nature'});
        await switchTo('space');
        final resumed = open(a);
        addTearDown(resumed.dispose);
        expect(resumed.completed, 1);
        expect(app.dinoFor(a.id).steps, 1);
        expect(app.subjectPath(b), 0);
        expect(app.subjectPath(a.withGrade(grade % 4 + 1)), 0);
        expect(app.draftFailed, isFalse);
      },
    );
  }

  for (final (i, name) in names.indexed) {
    final grade = i >= 8 ? i - 7 : i ~/ 2 + 1;
    final small = i < 8 && i.isOdd;
    final profile = LearnerProfile(id: 'demo$i', name: name, grade: grade);
    testWidgets('Discovery rehearsal $name grade $grade', (t) async {
      final dir = Directory.systemTemp.createTempSync('discovery-ui-');
      addTearDown(() => dir.deleteSync(recursive: true));
      final recorder = _Recorder();
      final app = AppController.synthetic(
        ProfileStore.synthetic(dir),
        recorder,
        [profile],
      );
      addTearDown(app.dispose);
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = small || i >= 8
          ? const Size(320, 568)
          : const Size(1024, 768);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      await app.savePreferences(
        profile.id,
        ProfilePreferences(
          focusSteps: true,
          narration: NarrationMode.manual,
          text: TextPreferences(size: small ? 150 : 100),
        ),
      );
      await t.pumpWidget(
        LernraumApp(
          controller: app,
          guardian: () => GuardianController(ReportVault(dir)),
          rounds: rounds,
          workshopData: workshops,
        ),
      );
      await t.pumpAndSettle();
      Finder text(String s) {
        final matches = find.text(s, findRichText: true);
        // A title and an answer may be identical. Measure the button, not the header.
        if (matches.evaluate().length > 1) {
          return find.descendant(
            of: find.byType(FilledButton),
            matching: matches,
          );
        }
        return matches;
      }

      bool visible(String s) => text(s).hitTestable().evaluate().length == 1;
      Future<void> tap(String s) async {
        final f = text(s);
        expect(f, findsOneWidget, reason: s);
        if (!visible(s)) {
          await t.ensureVisible(f);
          await t.pumpAndSettle();
        }
        expect(f.hitTestable(), findsOneWidget, reason: s);
        await t.tap(f);
        await t.pumpAndSettle();
      }

      final entry = visible('Mehr Fächer');
      await tap('Mehr Fächer');
      await tap('Sachunterricht');
      var solved = 0, errors = 0, projects = 0, extra = 0, steps = 0;
      Future<void> button(Key key) async {
        final f = find.byKey(key);
        expect(f.hitTestable(), findsOneWidget, reason: '$name $key');
        await t.tap(f);
        await t.pumpAndSettle();
      }

      // Check the actual speech controls in every phase. This profile
      // uses manual playback, so the rehearsal never needs speakers.
      void germanReader(String passage) {
        final reader = t
            .widgetList<ReadAloud>(find.byType(ReadAloud))
            .where((r) => r.autoStart && !r.english && r.passage == passage);
        expect(reader, hasLength(1), reason: passage);
        expect(reader.single.preferPiper, isNot(false));
      }

      for (final area in DiscoveryArea.values) {
        final tasks = DiscoveryCatalog.forGrade(area, grade);
        final metrics = List.filled(7, 0);
        for (final (index, task) in tasks.indexed) {
          expect(text(task.question), findsOneWidget);
          germanReader(task.question);
          if (task.format != DiscoveryFormat.number) {
            final choices = t
                .widgetList<ReadAloud>(find.byType(ReadAloud))
                .where(
                  (r) =>
                      r.compact &&
                      !r.autoStart &&
                      r.english == (task.transfer && task.english != null) &&
                      r.preferPiper != false,
                )
                .map((r) => r.passage);
            expect(
              choices,
              containsAll([...task.solution, ...task.distractors]),
              reason: task.title,
            );
          }
          expect(find.text(task.title, findRichText: true), findsWidgets);
          expect(text(task.reason), findsNothing);
          if (task.english case final english?) {
            expect(
              t
                  .widgetList<ReadAloud>(find.byType(ReadAloud))
                  .singleWhere((r) => r.english && !r.compact)
                  .passage,
              english,
            );
            if (index == 0 || task.transfer) {
              expect(text(english), findsNothing);
              await tap('Englischen Text zeigen');
            }
            expect(text(english), findsOneWidget);
          }
          Future<void> choose(String v) => button(ValueKey(('choice', v)));
          if (!task.transfer) {
            final correct = task.solution.single;
            final wrong = task.distractors.single;
            if (!visible(correct) || !visible(wrong)) metrics[0]++;
            if (!visible(correct) && !visible(wrong)) metrics[5]++;
            if (small || i >= 8 && solved % 3 == 0) {
              await choose(wrong);
              await tap('Prüfen');
              errors++;
              expect(text(task.reason), findsNothing);
              expect(text(task.question), findsOneWidget);
              expect(text('Selbst ausprobieren'), findsNothing);
              if (!visible('Noch nicht ganz.')) metrics[1]++;
              if (!visible(correct)) metrics[6]++;
              germanReader('Noch nicht ganz. ${task.hint}');
              expect(
                text(task.hint).hitTestable(),
                findsOneWidget,
                reason: '$name ${task.title}',
              );
            }
            // Extra probe after recording the original first-error metrics.
            if (small) {
              await choose(wrong);
              await tap('Prüfen');
              expect(visible('Noch nicht ganz.'), isTrue);
              germanReader('Noch nicht ganz. ${task.scaffold}');
              expect(
                visible(task.scaffold),
                isTrue,
                reason: '$name ${task.title}',
              );
              expect(visible(correct), isTrue);
              expect(text(task.reason), findsNothing);
            }
            await choose(correct);
            await tap('Prüfen');
            solved++;
          } else {
            Future<void> transfer(bool correct) async {
              if (task.format == DiscoveryFormat.number) {
                for (final digit
                    in (correct ? task.solution.single : '0').split('')) {
                  await button(ValueKey(('digit', int.parse(digit))));
                }
                expect(visible('Prüfen'), isTrue);
                await tap('Prüfen');
              } else {
                final values = correct
                    ? task.solution
                    : task.format == DiscoveryFormat.multi
                    ? [task.distractors.first, task.solution.first]
                    : task.solution.reversed;
                for (final v in values) {
                  await choose(v);
                }
                await tap('Prüfen');
              }
            }

            await transfer(false);
            expect(visible('Noch nicht ganz.'), isTrue);
            germanReader('Noch nicht ganz. ${task.hint}');
            expect(
              text(task.hint).hitTestable(),
              findsOneWidget,
              reason: task.title,
            );
            await transfer(false);
            expect(visible('Noch nicht ganz.'), isTrue);
            germanReader('Noch nicht ganz. ${task.scaffold}');
            expect(
              text(task.scaffold).hitTestable(),
              findsOneWidget,
              reason: task.title,
            );
            await transfer(true);
            extra++;
          }
          germanReader('Richtig! ${task.reason}');
          expect(text('Richtig!'), findsOneWidget);
          if (!visible('Richtig!')) metrics[2]++;
          expect(text(task.reason), findsOneWidget);
          if (!visible('Selbst ausprobieren')) metrics[3]++;
          await tap('Selbst ausprobieren');
          if (!task.transfer) projects++;
          for (final (j, step) in task.steps.indexed) {
            germanReader(step);
            expect(
              text(step).hitTestable(),
              findsOneWidget,
              reason: '$name ${task.title} step $j',
            );
            steps++;
            if (j + 1 < task.steps.length) {
              await button(const ValueKey('practice-next'));
            }
          }
          final next =
              t
                      .widget<OutlinedButton>(
                        find.byKey(const ValueKey('discovery-next')),
                      )
                      .child!
                  as Text;
          if (!visible(next.data!)) metrics[4]++;
          await button(const ValueKey('discovery-next'));
        }
        debugPrint(
          'METRIC $name $grade ${area.name} ${tasks.length - 1} ${metrics.join(" ")}',
        );
        expect(metrics, everyElement(0), reason: '$name $area');
      }
      final pairs = DiscoveryArea.values
          .expand((area) => DiscoveryCatalog.forGrade(area, grade))
          .where((t) => !t.transfer)
          .length;
      expect(extra, 450 - pairs);
      expect(text('450/450'), findsOneWidget);
      debugPrint('EXTRA $name $extra $steps');
      expect(
        text(
          DiscoveryCatalog.forGrade(
            DiscoveryArea.science,
            grade,
          ).first.question,
        ),
        findsOneWidget,
      );
      expect(
        (solved, errors, projects),
        (
          pairs,
          small
              ? pairs
              : i >= 8
              ? (pairs + 2) ~/ 3
              : 0,
          pairs,
        ),
      );
      expect(recorder.events, isEmpty);
      debugPrint('RESULT $name $entry $solved $errors $projects');
      // A second wrong tap keeps the same phase. Record whether the feedback
      // is still in view, independently of the first retry.
      final science = DiscoveryCatalog.forGrade(DiscoveryArea.science, grade);
      await tap('Übung wechseln');
      await tap(science[9].title);
      expect(text(science[9].question), findsOneWidget);
      await tap(science[9].distractors.first);
      await tap('Prüfen');
      final first = visible('Noch nicht ganz.');
      await tap(science[9].distractors.first);
      await tap('Prüfen');
      final again = visible('Noch nicht ganz.');
      expect(text(science[9].reason), findsNothing);
      expect(text(science[9].question), findsOneWidget);
      debugPrint('RETRY $name $first $again');
      expect(first && again, isTrue);
      expect(text(science[9].scaffold).hitTestable(), findsOneWidget);
      await t.tap(find.byType(BackButton));
      await t.pumpAndSettle();
      await tap('Sachunterricht');
      expect(text(science[9].question), findsOneWidget);
      await t.pumpWidget(const SizedBox());
    });
  }
}
