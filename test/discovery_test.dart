import 'dart:io';
import 'dart:convert';

import 'package:lernraum/model/open_task_review.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/controller/discovery_controller.dart';
import 'package:lernraum/controller/practice_cursor.dart';
import 'package:lernraum/infrastructure/local_speech.dart';
import 'package:lernraum/model/discovery_tasks.dart';
import 'package:lernraum/view/discovery_page.dart';
import 'package:lernraum/view/read_aloud.dart';

void main() {
  test('Early grades use concrete instructions across the entire lesson', () {
    final difficult = RegExp(
      r'skizz|pikieren|schraffier|differenz|parallel|papiergewebe|zeitreserve|präteritum|betonte[rn]? vokal',
      caseSensitive: false,
    );
    for (final grade in [1, 2]) {
      for (final area in DiscoveryArea.values) {
        for (final task in DiscoveryCatalog.forGrade(area, grade)) {
          final words = [
            task.title,
            task.question,
            ...task.solution,
            ...task.distractors,
            task.hint,
            task.scaffold,
            task.reason,
            ...task.steps,
          ].join(' ');
          expect(difficult.hasMatch(words), isFalse, reason: words);
          if (grade == 1 && area == DiscoveryArea.math) {
            expect(words, isNot(contains('Minuten')));
            for (final number in RegExp(r'\d+').allMatches(words)) {
              expect(
                int.parse(number.group(0)!),
                lessThanOrEqualTo(20),
                reason: words,
              );
            }
          }
        }
      }
    }
    final sharedPicture = DiscoveryCatalog.forGrade(
      DiscoveryArea.art,
      2,
    ).singleWhere((t) => t.title == 'Ein Bild zu zweit');
    expect(sharedPicture.solution.single, 'Beide zeichnen zuerst ihre Idee.');
  });

  test('Expanded catalog keeps completed positions and open projects', () {
    final cursor = PracticeCursor(null, null);
    final controller = DiscoveryController(2, cursor, () {});
    addTearDown(controller.dispose);
    for (final area in DiscoveryArea.values) {
      final oldLength = [11, 9, 7, 8, 9, 7, 7, 7, 7][area.index];
      cursor.save(DiscoveryCatalog.progressKey(area, 0), {
        for (int i = 0; i < oldLength; i++) 'done-$i': true,
        'project-0': 1,
        'next': 0,
      });
      controller.open(area);
      expect(controller.phase, DiscoveryPhase.project);
      expect(controller.step, 1);
      expect(controller.firstOpen(area), oldLength);
      expect(controller.tasks.map((t) => t.title).toSet(), hasLength(50));
      controller.open(area, position: controller.firstOpen(area));
      expect(controller.repeat, isFalse);
      expect(controller.pending(area, 0), 1);
    }
    expect(controller.completed, 72);
    expect(controller.total, 450);
  });

  test('Numeric transfer results follow the measurements and counts', () {
    final results = {
      (1, DiscoveryArea.math): 10 - 7,
      (2, DiscoveryArea.travel): 20 - 12,
      (2, DiscoveryArea.math): 12 - 4,
      (3, DiscoveryArea.science): 16 - 11,
      (3, DiscoveryArea.travel): 18 - 7,
      (3, DiscoveryArea.math): 8 * 6,
      (3, DiscoveryArea.music): 12 ~/ 3,
      (4, DiscoveryArea.math): 21 ~/ 3,
      (4, DiscoveryArea.movement): 14 ~/ 2,
    };
    for (final entry in results.entries) {
      final (grade, area) = entry.key;
      final task = DiscoveryCatalog.forGrade(
        area,
        grade,
      ).firstWhere((t) => t.format == DiscoveryFormat.number);
      expect(task.format, DiscoveryFormat.number);
      expect(task.matches(['${entry.value}']), isTrue);
    }
  });

  test('Reviewed prompts specify the conditions for their answers', () {
    DiscoveryTask findTask(int grade, DiscoveryArea area, String fragment) =>
        DiscoveryCatalog.forGrade(
          area,
          grade,
        ).singleWhere((t) => t.question.contains(fragment));
    final pencils = findTask(1, DiscoveryArea.math, 'Zwei Stifte');
    expect(pencils.question, contains('gerade nach oben'));
    expect(pencils.solution.single, contains('höher'));
    final print = findTask(2, DiscoveryArea.art, 'Farbspur');
    expect(print.title, isNot(contains('Abdruck')));
    expect(print.solution.single, 'Abdruck');
    expect(
      findTask(
        3,
        DiscoveryArea.science,
        'drei Tagen jeweils um zwölf',
      ).solution.single,
      'Immer am selben Ort',
    );
    final map = findTask(3, DiscoveryArea.science, 'für einen Brunnen');
    expect(map.showMap, isTrue);
    expect(map.solution.single, 'Der Kreis');
    expect(
      findTask(
        4,
        DiscoveryArea.science,
        'Vierteldrehung nach rechts',
      ).solution.single,
      'Osten',
    );
    expect(
      findTask(4, DiscoveryArea.movement, 'acht Versuche').solution.single,
      'Nach jedem Versuch wechseln',
    );
  });

  test('Switching exercises preserves project steps and permits undo', () {
    final c = DiscoveryController(1, PracticeCursor(null, null), () {});
    addTearDown(c.dispose);
    final a = DiscoveryArea.science;
    c.open(a);
    c.choose(c.task.solution.single);
    c.checkSelection();
    c.project();
    c.moveStep(1);
    expect(c.hasProject(a), isTrue);
    c.open(a, position: c.tasks.length - 1);
    c.choose(c.choices.first);
    c.undo();
    expect(c.picked, isEmpty);
    expect(c.hasProject(a), isFalse);
    c.open(a, position: 0);
    expect(c.step, 1);
    c.moveStep(-1);
    c.next(skip: true);
    expect(c.pending(a, 0), isNull);
    c.open(DiscoveryArea.math, position: 3);
    c.digit(9);
    c.undo();
    c.digit(3);
    c.checkNumber();
    expect(c.completed, 2);
  });
  test('Every open curriculum task has its own review question', () {
    final keys = <String>{};
    for (final f in ['math', 'german']) {
      final goals = jsonDecode(
        File('assets/curriculum/$f.json').readAsStringSync(),
      ) as List;
      for (final goal in goals) {
        for (final (i, t) in (goal['tasks'] as List).indexed) {
          if (['work', 'writing'].contains(t['kind'])) {
            keys.add("${goal['id']}.${i + 1}");
          }
        }
      }
    }
    expect(keys, hasLength(104));
    expect(openTaskReview.keys, unorderedEquals(keys));
    expect(openTaskReview.values.toSet(), hasLength(104));
  });
  test('All 1800 tasks have two hints and a stepwise project', () {
    final unique = <String>{};
    for (int g = 1; g <= 4; g++) {
      var count = 0;
      final cursor = PracticeCursor(null, null);
      final c = DiscoveryController(g, cursor, () => count++);
      c.open(DiscoveryArea.science);
      for (final a in DiscoveryArea.values) {
        expect(c.area, a);
        final length = c.tasks.length;
        expect(length, 50);
        for (int i = 0; i < length; i++) {
          final t = c.task;
          expect(unique.add(t.question), isTrue, reason: t.question);
          expect(c.index, i);
          final previous = [11, 9, 7, 8, 9, 7, 7, 7, 7][a.index];
          if (i < previous) {
            expect(t.transfer, i == previous - 1 || i == previous - 5);
          }
          expect(t.english != null, a == DiscoveryArea.english);
          expect(t.steps.length, greaterThanOrEqualTo(2));
          expect(t.hint, isNot(t.scaffold));
          expect(t.solution, isNot(contains(t.title)));
          for (final s in [
            t.title,
            t.question,
            t.reason,
            ...t.steps,
            t.hint,
            t.scaffold,
            ...c.choices,
          ]) {
            expect(s.trim(), isNotEmpty);
          }
          expect(c.choices.toSet(), hasLength(c.choices.length));
          if (!t.transfer) expect(c.choices, hasLength(2));
          if (t.format == DiscoveryFormat.order) {
            expect(t.matches(c.choices), isFalse);
          }
          final before = count;
          for (int attempt = 1; attempt <= 2; attempt++) {
            if (t.format == DiscoveryFormat.number) {
              c.digit(0);
              c.checkNumber();
            } else if (t.format == DiscoveryFormat.order) {
              t.solution.reversed.forEach(c.choose);
            } else {
              c.choose(t.distractors.first);
              if (t.format == DiscoveryFormat.multi) {
                c.choose(t.solution.last);
              }
            }
            if (t.format != DiscoveryFormat.number) {
              expect(c.errors, attempt - 1);
              c.checkSelection();
            }
            expect(c.phase, DiscoveryPhase.retry);
            expect(c.errors, attempt);
            c.next();
            expect(c.task, t);
            expect(count, before);
          }
          if (t.format == DiscoveryFormat.number) {
            for (final n in t.solution.single.split('')) {
              c.digit(int.parse(n));
            }
            c.checkNumber();
          } else {
            (t.format == DiscoveryFormat.multi
                    ? t.solution.reversed
                    : t.solution)
                .forEach(c.choose);
            c.checkSelection();
          }
          expect(c.phase, DiscoveryPhase.solved);
          c.project();
          expect(c.phase, DiscoveryPhase.project);
          c.next();
          expect(c.task, t);
          for (int j = 1; j < t.steps.length; j++) {
            c.moveStep(1);
            expect(c.step, j);
          }
          expect(count, before + 1);
          c.next();
        }
      }
      expect(c.area, DiscoveryArea.science);
      expect(c.completed, 450);
      expect(count, 450);
      c.choose(c.task.solution.single);
      c.checkSelection();
      expect(count, 450);
      c.dispose();
    }
    expect(unique, hasLength(1800));
  });
  test('English playback never selects a German or online-only voice', () {
    const de = {'name': 'Deutsch', 'locale': 'de_AT', 'network_required': '0'};
    const en = {'name': 'English', 'locale': 'en_GB', 'network_required': '0'};
    const online = {
      'name': 'Remote',
      'locale': 'en-GB',
      'network_required': '1',
    };
    expect(
      LocalSpeech.voice([de, online], android: true, english: true),
      isNull,
    );
    expect(
      LocalSpeech.voice(
        [de, online, en],
        android: true,
        english: true,
      )?['name'],
      'English',
    );
    expect(LocalSpeech.voice([en, de], android: true)?['name'], 'Deutsch');
  });
  testWidgets(
    'Science and English with voluntary practice and hearing fallback',
    (t) async {
      t.view.physicalSize = const Size(320, 568);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      var count = 0;
      await t.pumpWidget(
        MaterialApp(
          home: DiscoveryPage(
            grade: 1,
            cursor: PracticeCursor(null, null),
            onSolved: () => count++,
          ),
        ),
      );
      Future<void> tap(String text) async {
        final f = find.text(text, findRichText: true);
        await t.ensureVisible(f);
        await t.pumpAndSettle();
        expect(f.hitTestable(), findsOneWidget);
        await t.tap(f);
        await t.pumpAndSettle();
      }

      await tap('Sachunterricht');
      await tap('Wann ist die Pause aus?');
      await tap('Prüfen');
      expect(find.textContaining('Noch nicht ganz'), findsOneWidget);
      await tap('Magst du zu uns kommen?');
      await tap('Prüfen');
      await tap('Selbst ausprobieren');
      expect(
        find.textContaining('Spielt die Einladung', findRichText: true),
        findsOneWidget,
      );
      await t.tap(find.byType(BackButton));
      await t.pumpAndSettle();
      await tap('Sachunterricht');
      expect(
        find.textContaining('Spielt die Einladung', findRichText: true),
        findsOneWidget,
      );
      await tap('Überspringen');
      expect(find.text('Pflanzen', findRichText: true), findsOneWidget);
      await t.tap(find.byType(BackButton));
      await t.pumpAndSettle();
      await tap('Englisch');
      expect(find.text('Red.'), findsNothing);
      expect(
        t
            .widgetList<ReadAloud>(find.byType(ReadAloud))
            .singleWhere((r) => r.english)
            .passage,
        'Red.',
      );
      await tap('Englischen Text zeigen');
      expect(find.text('Red.', findRichText: true), findsOneWidget);
      await tap('Rot');
      await tap('Prüfen');
      expect(count, 2);
    },
  );
}
