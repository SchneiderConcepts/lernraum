import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/model/round_task.dart';
import 'package:lernraum/model/round_visual_plan.dart';
import 'package:lernraum/view/round_math_visual.dart';

final _catalog =
    (jsonDecode(File('assets/rounds.json').readAsStringSync())
            as Map<String, dynamic>)['math']
        as List<Object?>;

final _arithmetic = _catalog
    .cast<Map<String, dynamic>>()
    .where((task) => task.containsKey('op'))
    .map(MathRoundTask.fromMap);

MathRoundTask _example(String id) =>
    _arithmetic.firstWhere((task) => task.id == id);

void main() {
  test('Visual jumps and grouping parts cover the original operands', () {
    for (final task in _arithmetic) {
      if (task.operation == ArithmeticOperation.addition ||
          task.operation == ArithmeticOperation.subtraction) {
        final steps = roundAdditiveJumps(task);
        expect(steps.first.from, task.first);
        expect(steps.last.to, isNull);
        expect(steps.last.from + steps.last.delta, task.answer);
        for (var index = 0; index < steps.length - 1; index++) {
          expect(steps[index].from + steps[index].delta, steps[index + 1].from);
        }
      } else {
        final parts = roundGroupingParts(task);
        expect(parts.fold(0, (total, part) => total + part), task.first);
        if (task.operation == ArithmeticOperation.division) {
          expect(parts.every((part) => part % task.second == 0), isTrue);
        }
      }
    }
  });

  testWidgets('47 minus 5 shows four ten strips above seven circles', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        home: Scaffold(
          body: SingleChildScrollView(
            child: SizedBox(
              width: 290,
              child: RoundMathVisual(task: _example('g2-09')),
            ),
          ),
        ),
      ),
    );
    final strips = find.byWidgetPredicate(
      (w) => w is Row && w.children.length == 10,
    );
    final circles = find.byWidgetPredicate(
      (w) =>
          w is Container &&
          w.decoration is BoxDecoration &&
          (w.decoration as BoxDecoration).shape == BoxShape.circle,
    );
    expect(strips, findsNWidgets(4));
    expect(circles, findsNWidgets(7));
    expect(find.byIcon(Icons.close), findsNWidgets(5));
    expect(find.textContaining('Ein Streifen ist ein Zehner'), findsOneWidget);
    expect(find.textContaining('Ein Kreis ist ein Einer'), findsOneWidget);
    expect(
      tester.getBottomLeft(strips.last).dy,
      lessThan(tester.getTopLeft(circles.first).dy),
    );
    expect(find.textContaining('42'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Large subtraction draws arrows and leaves the end open', (
    tester,
  ) async {
    final task = _example('g4-02');
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: RoundMathVisual(task: task)),
      ),
    );
    expect(find.byKey(const ValueKey('round-visual-jump-0')), findsOneWidget);
    expect(find.byIcon(Icons.west), findsNWidgets(2));
    expect(find.text('8030'), findsOneWidget);
    expect(find.text('− 70'), findsOneWidget);
    expect(find.text(task.answer.toString()), findsNothing);
    expect(find.text('?'), findsOneWidget);
  });

  testWidgets(
    'Large multiplication draws one card for every place-value part',
    (tester) async {
      final task = _example('g4-07');
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: RoundMathVisual(task: task)),
        ),
      );
      for (var index = 0; index < 3; index++) {
        expect(
          find.byKey(ValueKey('round-visual-group-$index')),
          findsOneWidget,
        );
      }
      expect(find.text('100'), findsOneWidget);
      expect(find.text('20'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);
      expect(find.text('?'), findsNWidgets(3));
    },
  );
}
