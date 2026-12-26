import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/view/path_material.dart';

const _examples = <(String, int), (String, String)>{
  ('M1.01', 0): ('Ein Bündel legen', 'Eine Zehnerstange'),
  ('M1.01', 1): ('Zahlen vergleichen', 'Oben neun Punkte'),
  ('M1.03', 0): ('Zum Zehner', 'ein freier Platz'),
  ('M1.07', 0): ('Volle Stunde', 'der kurze auf die Fünf'),
  ('M1.07', 1): ('Münzen zählen', 'Werten 2, 1'),
  ('M2.01', 0): ('Tauschen', 'Eine Hunderterplatte'),
  ('M2.02', 0): ('Türme vergleichen', 'links sieben'),
  ('M2.03', 2): ('Gleiche Reihen', 'je vier Punkten'),
  ('M2.05', 1): ('In Reihen schauen', 'sechs Kreuzen'),
  ('M3.02', 0): ('Eine Tabelle bauen', '2 Spalten und 4 Reihen'),
  ('M3.04', 1): ('Tauschen bei Minus', '5 Hunderterplatten'),
  ('M3.10', 0): ('Den Rand abgehen', '5 Spalten und 2 Reihen'),
  ('M4.02', 0): ('Gleich große Teile', 'der erste Teil schraffiert'),
  ('M4.02', 1): ('Einen Anteil legen', 'einen zweiten Rahmen'),
  ('M4.06', 0): ('Quadrate auslegen', '10 Spalten und 10 Reihen'),
  ('M4.06', 1): ('Landflächen vergleichen', '10 Spalten und 10 Reihen'),
  ('M4.06', 2): ('Kleine Flächen messen', '10 Spalten und 10 Reihen'),
  ('M4.09', 0): ('Fläche zerlegen', 'letzte Spalte'),
};

void main() {
  testWidgets(
    'Guided illustrations stay aligned with the authored route, at narrow widths and high contrast',
    (tester) async {
      final catalog =
          jsonDecode(File('assets/paths/math.json').readAsStringSync()) as Map;
      for (final (brightness, contrast) in [
        (Brightness.light, false),
        (Brightness.dark, true),
      ]) {
        for (final MapEntry(key: (goal, index), value: (title, description))
            in _examples.entries) {
          expect(catalog[goal]['routes'][index][0], title);
          await tester.pumpWidget(
            MaterialApp(
              themeAnimationDuration: Duration.zero,
              theme: ThemeData(
                colorScheme: ColorScheme.fromSeed(
                  seedColor: Colors.teal,
                  brightness: brightness,
                  contrastLevel: contrast ? 1 : 0,
                ),
              ),
              home: Scaffold(
                body: MediaQuery(
                  data: MediaQueryData(
                    highContrast: contrast,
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
          expect(
            find.bySemanticsLabel(RegExp(description, caseSensitive: false)),
            findsOneWidget,
            reason: title,
          );
          final picture = find.descendant(
            of: find.byType(PathMaterial),
            matching: find.byType(CustomPaint),
          );
          expect(picture, findsWidgets, reason: title);
          expect(tester.getSize(picture.first).width, inInclusiveRange(1, 212));
          expect(tester.takeException(), isNull, reason: title);
        }
      }
    },
  );

  testWidgets('Unmapped routes and other subjects render no diagram', (
    tester,
  ) async {
    for (final (goal, index) in [('M1.01', -1), ('M4.09', 99), ('D2.01', 0)]) {
      await tester.pumpWidget(PathMaterial(goalId: goal, routeIndex: index));
      expect(find.byType(CustomPaint), findsNothing);
      expect(
        find.descendant(
          of: find.byType(PathMaterial),
          matching: find.byType(Semantics),
        ),
        findsNothing,
      );
    }
  });
}
