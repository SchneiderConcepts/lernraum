import 'dart:convert';
import 'dart:io';
import 'dart:ui' show LocaleStringAttribute;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/model/path_language_text.dart';
import 'package:lernraum/view/path_language_material.dart';

void main() {
  test('Each German route has its own substantive visual support', () {
    final catalog = jsonDecode(
      File('assets/paths/german.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final expected = <(String, int)>{
      for (final goal in catalog.entries)
        for (
          var index = 0;
          index < (goal.value['routes'] as List).length;
          index++
        )
          (goal.key, index),
    };
    expect(PathLanguageText.supports.keys.toSet(), expected);
    final uniqueSupports = <String>{};
    for (final MapEntry(key: (goal, index), value: rows)
        in PathLanguageText.supports.entries) {
      expect(rows, isNotEmpty, reason: '$goal/$index');
      final signature = <String>[];
      for (final row in rows) {
        expect(row.pieces, isNotEmpty);
        expect(row.pieces.every((text) => text.trim().isNotEmpty), isTrue);
        signature.addAll([
          if (row.heading != null) row.heading!,
          ...row.pieces,
        ]);
      }
      expect(uniqueSupports.add(signature.join('\n')), isTrue);
    }
    expect(PathLanguageText.forRoute('D1.03', 4), isNull);
  });

  testWidgets('Phonics tiles stay separate and speak Austrian German', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: PathLanguageMaterial(goalId: 'D1.03', routeIndex: 0),
        ),
      ),
    );
    expect(find.text('Fisch'), findsNothing);
    for (final piece in ['F', 'i', 'sch']) {
      final finder = find.text(piece);
      expect(finder, findsOneWidget);
      final label = tester
          .getSemantics(finder)
          .getSemanticsData()
          .attributedLabel;
      expect(
        label.attributes.whereType<LocaleStringAttribute>().map(
          (a) => a.locale,
        ),
        contains(const Locale('de', 'AT')),
      );
    }
  });

  testWidgets('Word fragments are announced together with German locale', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: PathLanguageMaterial(goalId: 'D2.08', routeIndex: 1),
        ),
      ),
    );
    expect(find.text('Ta'), findsNWidgets(2));
    expect(find.text('nne'), findsOneWidget);
    expect(find.text('sse'), findsOneWidget);
    for (final word in ['Tanne', 'Tasse']) {
      final label = tester
          .getSemantics(find.bySemanticsLabel(word))
          .getSemanticsData()
          .attributedLabel;
      expect(label.string, word);
      expect(
        label.attributes.whereType<LocaleStringAttribute>().map(
          (a) => a.locale,
        ),
        [const Locale('de', 'AT')],
      );
    }
  });

  testWidgets(
    'Offer cards wrap at narrow widths with large, high contrast text',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(
              highContrast: true,
              textScaler: TextScaler.linear(2),
            ),
            child: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 280,
                child: SingleChildScrollView(
                  child: PathLanguageMaterial(goalId: 'D4.03', routeIndex: 0),
                ),
              ),
            ),
          ),
        ),
      );
      expect(find.text('Rätselrunde'), findsOneWidget);
      expect(find.text('Figurenwerkstatt'), findsOneWidget);
      expect(find.text('Spielenachmittag'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
