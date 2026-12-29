import 'package:lernraum/view/practice_sheet.dart';
import 'package:lernraum/view/storybook.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/controller/number_discovery_controller.dart';
import 'package:lernraum/model/number_discovery.dart';
import 'package:lernraum/model/number_discovery_text.dart';
import 'package:lernraum/view/number_discovery_page.dart';
import 'package:lernraum/view/number_house.dart';
import 'package:lernraum/view/read_aloud.dart';
import 'package:lernraum/view/workshops.dart';

Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> _open(WidgetTester tester, NumberStation station) async {
  await _tap(tester, find.byType(PracticeSwitch));
  await _tap(tester, find.text(NumberDiscoveryText.station(station)).last);
}

void main() {
  testWidgets('Desktop shows all ten rows centered without scrolling', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 820);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(home: NumberDiscoveryPage(grade: 1)),
    );
    await tester.pumpAndSettle();
    Finder cell(int n) => find.byKey(ValueKey(('table-cell', n)));
    final grid = tester
        .getRect(cell(1))
        .expandToInclude(tester.getRect(cell(100)));
    expect(grid.center.dx, closeTo(640, 1));
    expect(tester.getRect(find.text('Hilf mir')).right, lessThan(grid.left));
    final viewport = tester.getRect(find.byType(ListView));
    for (var n = 1; n <= 100; n++) {
      final tile = cell(n);
      expect(
        find.descendant(of: tile, matching: find.text('$n')),
        findsOneWidget,
      );
      expect(tile.hitTestable(), findsOneWidget, reason: 'cell $n');
      final rect = tester.getRect(tile);
      expect(rect.intersect(viewport), rect, reason: 'clipped cell $n');
      if (n % 10 != 1) {
        expect(
          rect.left,
          greaterThanOrEqualTo(tester.getRect(cell(n - 1)).right),
        );
      }
      if (n > 10) {
        expect(
          rect.top,
          greaterThanOrEqualTo(tester.getRect(cell(n - 10)).bottom),
        );
      }
    }
    final selectedPosition = tester.getCenter(cell(57));
    await tester.tap(cell(57));
    await tester.pumpAndSettle();
    expect(find.text('Gewählt: 57'), findsOneWidget);
    await tester.tap(find.text('Hilf mir'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining(
        'In jeder Reihe stehen zehn Zahlen',
        findRichText: true,
      ),
      findsOneWidget,
    );
    expect(find.text('Gewählt: 57'), findsOneWidget);
    expect(cell(57).hitTestable(), findsOneWidget);
    expect(tester.getCenter(cell(57)), selectedPosition);
  });

  test(
    'Friends and magic exercises visit every ordered pair before repeating',
    () {
      for (var grade = 1; grade <= 4; grade++) {
        final controller = NumberDiscoveryController(grade);
        addTearDown(controller.dispose);
        controller.open(NumberStation.strategies);
        for (final (strategy, total) in [
          (NumberStrategy.friends, 10),
          for (final total in NumberDiscovery.magicTotals)
            (NumberStrategy.magic, total),
        ]) {
          controller.chooseStrategy(strategy);
          if (strategy == NumberStrategy.magic) {
            controller.chooseMagicTotal(total);
          }
          final firstEquation = controller.exercise.equation;
          final actual = <NumberPair>[];
          for (var round = 0; round <= total; round++) {
            final exercise = controller.exercise;
            actual.add((first: exercise.first, second: exercise.second));
            controller.check(exercise.second);
            expect(controller.result, DiscoveryResult.match);
            controller.nextStrategy();
            expect(controller.result, isNull);
          }
          expect(
            actual,
            unorderedEquals([
              for (var part = 0; part <= total; part++)
                (first: part, second: total - part),
            ]),
          );
          expect(controller.exercise.equation, firstEquation);
        }
      }
    },
  );

  test('Every allowed number house includes both orders and zero', () {
    for (final total in [0, 5, 10, 20, 100, 1000]) {
      final pairs = [
        for (
          var page = 0;
          page <= total ~/ NumberDiscovery.pairPageSize;
          page++
        )
          ...NumberDiscovery.pairPage(total, page),
      ];
      expect(
        pairs.map((pair) => pair.first),
        List.generate(total + 1, (i) => i),
      );
      expect(pairs.every((pair) => pair.first + pair.second == total), isTrue);
      expect(pairs.first, (first: 0, second: total));
      expect(pairs.last, (first: total, second: 0));
    }
    expect(NumberDiscovery.neighborTens(0), (previous: null, next: 10));
    expect(NumberDiscovery.neighborTens(42), (previous: 40, next: 50));
    expect(NumberDiscovery.neighborTens(100), (previous: 90, next: 110));
  });

  testWidgets(
    'A number selected in the workshop guides both the line and neighbors',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: WorkshopPage(
            grade: 1,
            kind: WorkshopKind.number,
            tasks: const [],
            onObservation: (_) async =>
                fail('Discovery must not report answers'),
          ),
        ),
      );
      await _tap(tester, find.text(discoverMore));
      await _tap(tester, find.text(NumberDiscoveryText.text('open')));
      expect(find.byType(NumberDiscoveryPage), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), '42');
      await _tap(tester, find.text(NumberDiscoveryText.text('showNumber')));
      expect(find.text('Gewählt: 42'), findsOneWidget);
      expect(find.text('Zehner davor: 40'), findsOneWidget);
      expect(find.text('Zehner danach: 50'), findsOneWidget);
      await _tap(tester, find.byKey(const ValueKey(('table-cell', 35))));
      expect(find.text('Gewählt: 35'), findsOneWidget);
      await _tap(tester, find.byKey(const ValueKey(('table-cell', 86))));
      await _tap(tester, find.text('Diese Zahl am Strahl suchen'));
      expect(find.textContaining('Wo liegt 86?'), findsOneWidget);
      final slider = find.byKey(const ValueKey('discovery-number-line'));
      final edge = (tester.widget<Slider>(slider).padding! as EdgeInsets).left;
      final bounds = tester.getRect(slider);
      await tester.tapAt(
        bounds.centerLeft + Offset(edge + (bounds.width - 2 * edge) * .86, 0),
      );
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Prüfen'));
      expect(find.textContaining('Das passt.'), findsOneWidget);
      await _tap(tester, find.text('Nachbarzehner bestimmen'));
      expect(find.textContaining('Zehner kommt vor 86?'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).first, '80');
      await _tap(tester, find.text('Prüfen').first);
      await tester.enterText(find.byType(TextFormField).last, '90');
      await _tap(tester, find.text('Prüfen').last);
      expect(find.text('Das passt.'), findsNWidgets(2));
    },
  );

  testWidgets('A coordinate on the number line determines the answer', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: NumberDiscoveryPage(grade: 4)),
    );
    await _open(tester, NumberStation.line);
    final findSlider = find.byKey(const ValueKey('discovery-number-line'));
    final slider = tester.widget<Slider>(findSlider);
    final bounds = tester.getRect(findSlider);
    final edge = (slider.padding! as EdgeInsets).left;
    await tester.tapAt(
      bounds.centerLeft + Offset(edge + (bounds.width - 2 * edge) * .67, 0),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<Slider>(findSlider).value, 67);
    await _tap(tester, find.text(NumberDiscoveryText.text('check')));
    expect(
      find.textContaining(NumberDiscoveryText.text('match')),
      findsOneWidget,
    );
    await _open(tester, NumberStation.neighbors);
    await tester.enterText(find.byType(TextFormField).first, '60');
    await _tap(tester, find.text(NumberDiscoveryText.text('check')).first);
    expect(find.text(NumberDiscoveryText.text('match')), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).last, '70');
    await _tap(tester, find.text(NumberDiscoveryText.text('check')).last);
    expect(find.text(NumberDiscoveryText.text('match')), findsNWidgets(2));
  });

  testWidgets(
    'A 1000-house jumps to any pair and stories have optional speech',
    (tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        const MaterialApp(home: NumberDiscoveryPage(grade: 4)),
      );
      await _open(tester, NumberStation.house);
      await tester.enterText(find.byType(TextFormField).first, '1000');
      await _tap(tester, find.text(NumberDiscoveryText.text('showNumber')));
      await tester.enterText(find.byType(TextFormField).last, '999');
      await _tap(tester, find.text(NumberDiscoveryText.text('showPair')));
      expect(
        tester.widget<NumberHouse>(find.byType(NumberHouse)).task.part,
        999,
      );
      expect(find.text('1000 + 0'), findsOneWidget);

      await _open(tester, NumberStation.stories);
      expect(find.byType(ReadAloud), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), '78');
      await _tap(tester, find.text(NumberDiscoveryText.text('check')));
      expect(find.text(NumberDiscoveryText.text('match')), findsOneWidget);
      await _tap(tester, find.text(NumberDiscoveryText.text('showWay')));
      expect(find.byType(ReadAloud), findsNWidgets(3));
      expect(
        tester
            .widgetList<ReadAloud>(find.byType(ReadAloud))
            .any(
              (r) =>
                  r.autoStart &&
                  r.passage == NumberDiscoveryText.instruction('match'),
            ),
        isTrue,
      );

      await _tap(tester, find.text(NumberDiscoveryText.text('writeStory')));
      final draft = find.byKey(const ValueKey('own-story-draft'));
      await tester.ensureVisible(draft);
      await tester.enterText(
        draft,
        'In fünf Kisten liegen je 18 Äpfel. Sieben werden entnommen.',
      );
      await _tap(tester, find.text(NumberDiscoveryText.text('allNumbers')));
      final answerForm = find.byKey(const ValueKey('own-story-result'));
      final answer = find.descendant(
        of: answerForm,
        matching: find.byType(TextFormField),
      );
      await tester.ensureVisible(answer);
      await tester.enterText(answer, '83');
      await _tap(
        tester,
        find.descendant(of: answerForm, matching: find.text('Prüfen')),
      );
      expect(find.text('Das passt.'), findsNWidgets(2));
    },
  );
}
