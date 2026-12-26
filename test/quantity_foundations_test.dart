import 'package:lernraum/view/practice_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/controller/quantity_foundations_controller.dart';
import 'package:lernraum/model/messages.dart';
import 'package:lernraum/model/quantity_foundations.dart';
import 'package:lernraum/view/quantity_foundations_page.dart';
import 'package:lernraum/view/read_aloud.dart';

void main() {
  test(
    'All four grades support splitting, pairing and two different groupings',
    () {
      for (var grade = 1; grade <= 4; grade++) {
        final c = QuantityFoundationsController(grade);
        for (final activity in QuantityActivity.values) {
          c.select(activity);
          final seen = <(int, int)>{};
          for (var i = 0; i < 6; i++) {
            final task = c.task;
            expect(seen.add((task.total, task.target)), isTrue);
            expect(c.moved, 0);
            expect(c.result, isNull);
            expect(c.canUndo, isFalse);
            c.move(999);
            c.move(-1);
            expect(c.moved, 0);
            switch (activity) {
              case QuantityActivity.split:
                c.check();
                expect(c.result, QuantityResult.below);
                while (c.moved + task.step <= task.target) {
                  c.move(task.step);
                }
                while (c.moved < task.target) {
                  c.move(1);
                }
                c.check();
                expect(c.result, QuantityResult.splitOk);
                c.move(1);
                expect(c.result, isNull);
                c.check();
                expect(c.result, QuantityResult.above);
                c.undo();
                expect(c.moved, task.target);
                c.reset();
                expect(c.moved, 0);
              case QuantityActivity.compare:
                final wrong = QuantityComparison.values.firstWhere(
                  (v) => v != task.comparison,
                );
                c.check(wrong);
                expect(c.result, QuantityResult.compareRetry);
                while (c.canMove(1)) {
                  c.move(c.canMove(task.step) ? task.step : 1);
                  expect(
                    (task.left - c.moved) - (task.right - c.moved),
                    task.left - task.right,
                  );
                }
                c.check(wrong);
                expect(c.result, QuantityResult.compareLast);
                c.check(task.comparison);
                expect(c.result, QuantityResult.compareOk);
              case QuantityActivity.regroup:
                for (final size in [task.group, task.alternative]) {
                  expect(c.groupSize, size);
                  c.check();
                  expect(c.result, QuantityResult.packRetry);
                  while (c.canMove(1)) {
                    c.move(1);
                    final groups = beadGroups(
                      c.moved * c.groupSize,
                      c.groupSize,
                    );
                    expect(groups.length, c.moved);
                    expect(groups.reduce((a, b) => a + b) + c.rest, task.total);
                  }
                  c.check();
                  expect(c.result, QuantityResult.packOk);
                  expect(c.rest, task.total % size);
                  c.regroup();
                  expect(c.rest, task.total);
                  c.undo();
                  expect(c.moved, task.total ~/ size);
                  c.regroup();
                }
            }
            c.next();
          }
        }
        c.dispose();
      }
    },
  );

  testWidgets(
    'Children can move beads, listen, check, undo and change activities',
    (tester) async {
      final ui = QuantityFoundationsText.ui;
      await tester.pumpWidget(
        const MaterialApp(home: QuantityFoundationsPage(grade: 1)),
      );
      Future<void> tap(Finder item) async {
        await tester.ensureVisible(item);
        await tester.pumpAndSettle();
        await tester.tap(item);
        await tester.pumpAndSettle();
      }

      expect(find.text(QuantityFoundationsText.open), findsOneWidget);
      for (final key in ['compare', 'regroup', 'undo', 'next', 'reset']) {
        expect(find.text(ui(key)), findsNothing);
      }
      expect(find.byType(SwitchListTile), findsNothing);
      expect(
        tester
            .widgetList<ReadAloud>(find.byType(ReadAloud))
            .where((e) => e.autoStart),
        hasLength(1),
      );
      expect(find.byKey(const ValueKey('beads--1')), findsNothing);
      await tap(find.byKey(const ValueKey('beads-2')));
      expect(find.byKey(const ValueKey('beads--1')), findsOneWidget);
      await tap(find.byType(PracticeSwitch));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tap(find.text(ui('check')));
      expect(
        find.textContaining('Die Gesamtmenge', findRichText: true),
        findsOneWidget,
      );
      expect(
        tester
            .widgetList<ReadAloud>(find.byType(ReadAloud))
            .where((e) => e.autoStart),
        hasLength(2),
      );
      expect(find.text(ui('check')), findsNothing);
      expect(find.text(ui('next')), findsOneWidget);
      await tap(find.text(ui('undo')));
      expect(find.text(ui('next')), findsNothing);
      expect(find.byKey(const ValueKey('beads--1')), findsNothing);
      expect(
        find.textContaining('Die Gesamtmenge', findRichText: true),
        findsNothing,
      );
      await tap(find.byType(PracticeSwitch));
      await tap(find.text(ui('compare')));
      await tap(find.text(ui('moreA'), findRichText: true));
      expect(
        find.textContaining('Der Unterschied', findRichText: true),
        findsOneWidget,
      );
      await tap(find.byType(PracticeSwitch));
      await tap(find.text(ui('regroup')));
      await tap(find.byKey(const ValueKey('beads-1')));
      await tap(find.byType(PracticeSwitch));
      await tap(find.byType(SwitchListTile));
      expect(find.text('2 Perlen', findRichText: true), findsOneWidget);
    },
  );

  testWidgets(
    'German lesson text stays readable with Turkish controls, 200 percent text and high contrast',
    (tester) async {
      Messages.configure(ui: 'tr_TR', guardian: 'de_AT', help: 'tr_TR');
      addTearDown(
        () => Messages.configure(ui: 'de_AT', guardian: 'de_AT', help: 'de_AT'),
      );
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 800);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(2), highContrast: true),
            child: child!,
          ),
          home: const QuantityFoundationsPage(grade: 4),
        ),
      );
      expect(find.text('Miktarları keşfet'), findsOneWidget);
      expect(
        find.textContaining('Verteile 42', findRichText: true),
        findsOneWidget,
      );
      for (final type in QuantityActivity.values) {
        await tester.tap(find.byType(PracticeSwitch));
        await tester.pumpAndSettle();
        final chip = find.text(QuantityFoundationsText.ui(type.name));
        await tester.ensureVisible(chip);
        await tester.pumpAndSettle();
        await tester.tap(chip);
        await tester.pumpAndSettle();
        final prompt = switch (type) {
          QuantityActivity.split => 'Verteile 42',
          QuantityActivity.compare => 'Wo sind mehr Perlen?',
          QuantityActivity.regroup => 'Bilde aus 42 Perlen',
        };
        expect(find.textContaining(prompt, findRichText: true), findsOneWidget);
        final button = find.byKey(const ValueKey('beads-1'));
        await tester.ensureVisible(button);
        await tester.pumpAndSettle();
        expect(button.hitTestable(), findsOneWidget);
        await tester.tap(button);
        await tester.pumpAndSettle();
        final undo = find.text('Geri al');
        await tester.ensureVisible(undo);
        await tester.pumpAndSettle();
        await tester.tap(undo);
        await tester.pumpAndSettle();
        expect(undo, findsNothing);
        expect(tester.takeException(), isNull);
      }
    },
  );
}
