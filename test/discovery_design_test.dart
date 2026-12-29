import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/controller/practice_cursor.dart';
import 'package:lernraum/model/discovery_tasks.dart';
import 'package:lernraum/model/profile_preferences.dart';
import 'package:lernraum/view/companion_panel.dart';
import 'package:lernraum/view/companion_portrait.dart';
import 'package:lernraum/view/discovery_inputs.dart';
import 'package:lernraum/view/discovery_lesson.dart';
import 'package:lernraum/view/discovery_page.dart';
import 'package:lernraum/view/lesson_scene.dart';
import 'package:lernraum/view/read_aloud.dart';
import 'package:lernraum/view/round_strings.dart';
import 'package:lernraum/view/trail_progress.dart';

Widget _app(
  DiscoveryArea? area, {
  int grade = 2,
  bool quiet = false,
  bool focus = false,
  bool contrast = false,
  double scale = 1,
  bool dark = false,
}) {
  return MaterialApp(
    key: UniqueKey(),
    theme: dark ? ThemeData.dark() : ThemeData.light(),
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        highContrast: contrast,
        textScaler: TextScaler.linear(scale),
        disableAnimations: true,
      ),
      child: SpeechScope(
        preferences: ProfilePreferences(
          focusSteps: focus,
          narration: NarrationMode.manual,
        ),
        grade: grade,
        child: child!,
      ),
    ),
    home: DiscoveryPage(
      grade: grade,
      initialArea: area,
      quiet: quiet,
      cursor: PracticeCursor(null, null),
      onSolved: () {},
    ),
  );
}

void _screen(WidgetTester t, Size size) {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = size;
  addTearDown(t.view.resetPhysicalSize);
  addTearDown(t.view.resetDevicePixelRatio);
}

void main() {
  testWidgets('Every shuffled choice stays reachable at 150 percent text', (
    t,
  ) async {
    _screen(t, const Size(320, 568));
    for (var grade = 1; grade <= 4; grade++) {
      await t.pumpWidget(
        _app(DiscoveryArea.science, grade: grade, scale: 1.5, focus: true),
      );
      await t.pumpAndSettle();
      final inputs = find.byType(DiscoveryInputs);
      final controller = t.widget<DiscoveryInputs>(inputs).c;
      for (final area in DiscoveryArea.values) {
        for (final (index, task) in DiscoveryCatalog.forGrade(
          area,
          grade,
        ).indexed) {
          if (task.format != DiscoveryFormat.multi &&
              task.format != DiscoveryFormat.order) {
            continue;
          }
          controller.open(area, position: index);
          await t.pump();
          // The shortest button at the bottom places its centre furthest down.
          // Check that worst case independently of the random order.
          final heights = controller.choices.map(
            (choice) =>
                t.getSize(find.byKey(ValueKey(('choice', choice)))).height,
          );
          final shortest = heights.reduce((a, b) => a < b ? a : b);
          final scroll = Scrollable.of(t.element(inputs)).position;
          expect(
            scroll.extentAfter,
            lessThan(shortest / 2),
            reason: '$grade $area ${task.title} ${controller.choices}',
          );
        }
      }
    }
  });

  testWidgets('Switching goes directly to the first open exercise', (t) async {
    _screen(t, const Size(390, 780));
    await t.pumpWidget(_app(DiscoveryArea.science));
    await t.pumpAndSettle();
    final tasks = DiscoveryCatalog.forGrade(DiscoveryArea.science, 2);
    for (final label in [
      tasks.first.solution.first,
      'Prüfen',
      'Übung wechseln',
      'Erste offene Aufgabe',
    ]) {
      final target = find.text(label, findRichText: true);
      await t.ensureVisible(target);
      await t.tap(target);
      await t.pumpAndSettle();
    }
    expect(find.text(tasks[1].question, findRichText: true), findsOneWidget);
  });

  testWidgets(
    'Each subject uses the centered lesson, left guide, path and adjacent answers',
    (t) async {
      _screen(t, const Size(1280, 800));
      for (final area in DiscoveryArea.values) {
        await t.pumpWidget(_app(area));
        await t.pumpAndSettle();
        final task = DiscoveryCatalog.forGrade(area, 2).first;
        expect(find.byType(LessonScene), findsOneWidget);
        expect(find.byType(LessonFrame), findsOneWidget);
        expect(find.byType(TrailMeter), findsOneWidget);
        expect(find.text('0/450'), findsOneWidget);
        final panel = t.getRect(find.byType(DiscoveryLesson));
        expect(panel.center.dx, 640);
        expect(
          t.getRect(find.byType(CompanionPanel)).right,
          lessThanOrEqualTo(panel.left),
        );
        final question = t.getRect(
          find.text(task.question, findRichText: true),
        );
        final inputs = t.getRect(find.byType(DiscoveryInputs));
        expect(inputs.top, greaterThan(question.bottom));
        expect(inputs.top - question.bottom, lessThan(260), reason: area.name);
        expect(
          find.byKey(ValueKey(('choice', task.solution.first))).hitTestable(),
          findsOneWidget,
        );
        expect(t.takeException(), isNull);
      }
    },
  );

  testWidgets('Weben requires two choices and speaks both outcomes', (t) async {
    _screen(t, const Size(1024, 768));
    await t.pumpWidget(_app(DiscoveryArea.design));
    await t.pumpAndSettle();
    Future<void> tap(String text) async {
      final item = find.text(text, findRichText: true);
      await t.ensureVisible(item);
      await t.tap(item);
      await t.pumpAndSettle();
    }

    await tap('Übung wechseln');
    await tap('Weben');
    final check = find.widgetWithText(FilledButton, 'Prüfen');
    await tap('Alles stapeln');
    expect(find.text('1 von 2'), findsOneWidget);
    expect(t.widget<FilledButton>(check).onPressed, isNull);
    await tap('Darüber legen');
    expect(t.widget<FilledButton>(check).onPressed, isNotNull);
    await t.tap(find.byTooltip('Zurücknehmen'));
    await t.pumpAndSettle();
    expect(t.widget<FilledButton>(check).onPressed, isNull);
    await tap('Darüber legen');
    await tap('Prüfen');
    void feedback(String label) {
      expect(find.text(label).hitTestable(), findsOneWidget);
      expect(
        t
            .widgetList<ReadAloud>(find.byType(ReadAloud))
            .any(
              (r) => !r.english && r.autoStart && r.passage.startsWith(label),
            ),
        isTrue,
      );
    }

    feedback('Noch nicht ganz.');
    await tap('Darunter durchziehen');
    await tap('Darüber legen');
    await tap('Prüfen');
    feedback('Richtig!');
  });

  testWidgets('Compact help and pause preserve a partially entered number', (
    t,
  ) async {
    _screen(t, const Size(320, 568));
    await t.pumpWidget(_app(DiscoveryArea.math, scale: 1.5));
    await t.pumpAndSettle();
    final task = DiscoveryCatalog.forGrade(
      DiscoveryArea.math,
      2,
    ).firstWhere((t) => t.format == DiscoveryFormat.number);
    await t.tap(find.text('Übung wechseln'));
    await t.pumpAndSettle();
    await t.ensureVisible(find.text(task.title, findRichText: true));
    await t.pumpAndSettle();
    await t.tap(find.text(task.title, findRichText: true));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey(('digit', 8))));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('discovery-help')));
    await t.pumpAndSettle();
    expect(find.text(task.hint, findRichText: true), findsOneWidget);
    await t.tap(find.text('Hilfe schließen'));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip(RoundStrings.pause));
    await t.pumpAndSettle();
    expect(find.byType(LessonPause), findsOneWidget);
    await t.tap(find.text(RoundStrings.resume));
    await t.pumpAndSettle();
    expect(find.text('8'), findsNWidgets(2));
    await t.tap(find.text('Prüfen'));
    await t.pumpAndSettle();
    expect(find.text('1/450'), findsOneWidget);
    expect(find.text(task.reason, findRichText: true), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets(
    'The illustrated overview respects focus, quiet and high contrast settings',
    (t) async {
      _screen(t, const Size(390, 780));
      await t.pumpWidget(_app(null));
      await t.pumpAndSettle();
      expect(find.byType(Image), findsWidgets);
      await t.tap(find.text('Sachunterricht'));
      await t.pumpAndSettle();
      expect(
        t.getRect(find.byType(CompanionPortrait)).bottom,
        lessThanOrEqualTo(t.getRect(find.byType(DiscoveryLesson)).top),
      );
      expect(find.text('Aufgabe 1 von 50'), findsOneWidget);
      await t.pumpWidget(_app(DiscoveryArea.english));
      await t.pumpAndSettle();
      expect(find.text('Englisch').hitTestable(), findsOneWidget);
      expect(find.text('Übung wechseln').hitTestable(), findsOneWidget);
      expect(find.text('Englisch anhören').hitTestable(), findsOneWidget);
      for (final mode in ['quiet', 'contrast', 'focus']) {
        await t.pumpWidget(
          _app(
            null,
            quiet: mode == 'quiet',
            focus: mode == 'focus',
            contrast: mode == 'contrast',
            dark: true,
          ),
        );
        await t.pumpAndSettle();
        expect(find.byType(Image), findsNothing, reason: mode);
        expect(
          find.byType(TrailMeter),
          mode == 'quiet' ? findsNothing : findsOneWidget,
        );
        await t.tap(find.text('Sachunterricht'));
        await t.pumpAndSettle();
        expect(find.byType(Image), findsNothing, reason: mode);
        expect(t.takeException(), isNull);
      }
    },
  );

  testWidgets(
    'Large print and landscape keep each answer reachable without horizontal overflow',
    (t) async {
      _screen(t, const Size(320, 480));
      for (final size in [const Size(320, 480), const Size(568, 320)]) {
        t.view.physicalSize = size;
        for (final area in DiscoveryArea.values) {
          await t.pumpWidget(_app(area, scale: 2, contrast: true, dark: true));
          await t.pumpAndSettle();
          final task = DiscoveryCatalog.forGrade(area, 2).first;
          final correct = find.byKey(ValueKey(('choice', task.solution.first)));
          await t.ensureVisible(correct);
          await t.pumpAndSettle();
          expect(correct.hitTestable(), findsOneWidget, reason: '$area $size');
          expect(t.takeException(), isNull, reason: '$area $size');
        }
      }
    },
  );
}
