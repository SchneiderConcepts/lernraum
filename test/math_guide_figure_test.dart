import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/model/math_guide.dart';
import 'package:lernraum/view/math_guide_figure.dart';
import 'package:lernraum/view/path_material.dart';

void main() {
  final catalog =
      jsonDecode(File('assets/paths/math.json').readAsStringSync()) as Map;
  final routes = <(String, int), List>{
    for (final entry in catalog.entries)
      for (final route in (entry.value['routes'] as List).indexed)
        (entry.key as String, route.$1): route.$2,
  };

  test('Material matches the source and only repeats given answer labels', () {
    expect(routes.length, 128);
    expect(MathGuide.all.length, 110);
    for (final MapEntry(key: key, value: guide) in MathGuide.all.entries) {
      final route = routes[key]!;
      expect(guide.title, route[0], reason: '$key');
      expect(guide.description.length, greaterThan(25), reason: '$key');
      expect(guide.description, isNot(contains(route[5])), reason: '$key');
      if (guide.figure == GuideFigure.cards) {
        expect(guide.steps.expand((row) => row), hasLength(greaterThan(1)));
      }
      final cells = guide.steps.expand((row) => row);
      if (cells.contains(route[3])) {
        // A, B, C and D are all printed on the sides to be folded.
        expect(key, ('M4.08', 1));
        expect(cells, orderedEquals(['A', 'B', 'C', 'D']));
        expect(route[1], contains('A, B, C und D'));
      }
    }
  });

  testWidgets(
    'Each route shows a figure or structured steps and a spoken equivalent',
    (tester) async {
      for (final (goal, index) in routes.keys) {
        final key = (goal, index);
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData.dark(),
            home: Scaffold(
              body: MediaQuery(
                data: const MediaQueryData(
                  highContrast: true,
                  textScaler: TextScaler.linear(2),
                ),
                child: SingleChildScrollView(
                  child: SizedBox(
                    width: 212,
                    child: PathMaterial(goalId: goal, routeIndex: index),
                  ),
                ),
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull, reason: '$key');
        final guide = MathGuide.all[key];
        if (guide != null) {
          expect(
            find.bySemanticsLabel(guide.description),
            findsOneWidget,
            reason: '$key',
          );
          expect(find.byType(MathGuideFigure), findsOneWidget);
          for (final cell in guide.steps.expand((row) => row)) {
            expect(find.text(cell), findsWidgets, reason: '$key');
          }
        }
        if (guide?.figure != GuideFigure.cards) {
          final picture = find.descendant(
            of: find.byType(PathMaterial),
            matching: find.byType(CustomPaint),
          );
          expect(picture, findsWidgets, reason: '$key');
          expect(tester.getSize(picture.first).width, inInclusiveRange(1, 212));
        }
      }
    },
  );
}
