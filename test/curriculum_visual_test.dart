import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/view/curriculum_visual.dart';
import 'package:lernraum/view/dienes_material.dart';

void main() {
  testWidgets(
    'Curriculum illustrations fit a narrow device and expose the depicted information',
    (tester) async {
      tester.view.physicalSize = const Size(300, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final semantics = tester.ensureSemantics();

      const illustrations = {
        'clock:3:00': 'Analoge Uhr',
        'fraction:3:8': '8 gleich große Stücke',
        'bars:3:5:2': 'Säule B die Höhe 5',
        'grid:4:3': '4 Spalten und 3 Reihen',
        'net': 'Würfelnetz',
        'coins:2:1:1': '2, 1, 1',
        'blocks:47': '4 Zehnerstangen und 7 Einerwürfel',
        'mirror': 'gestrichelten Spiegelachse',
        'map': 'Schule links, Baum in der Mitte und Teich rechts',
        'shapes': 'ein Kreis',
      };
      for (final entry in illustrations.entries) {
        final visual = find.byType(CurriculumVisual);
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Align(
                alignment: AlignmentDirectional.topStart,
                child: CurriculumVisual(entry.key),
              ),
            ),
          ),
        );
        expect(find.bySemanticsLabel(RegExp(entry.value)), findsOneWidget);
        final paintings = find.descendant(
          of: visual,
          matching: find.byType(CustomPaint),
        );
        expect(paintings, findsWidgets);
        for (final match in paintings.evaluate()) {
          final size = tester.getSize(find.byWidget(match.widget));
          expect(size.width, inInclusiveRange(1, 300));
        }
        if (entry.key == 'blocks:47') {
          final blocks = tester.widgetList<DienesBlock>(
            find.byType(DienesBlock),
          );
          expect(blocks.where((block) => block.level == 1), hasLength(4));
          expect(blocks.where((block) => block.level == 0), hasLength(7));
        }
        expect(tester.takeException(), isNull);
      }
      semantics.dispose();
    },
  );

  testWidgets('A malformed illustration never lays out a painter', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: CurriculumVisual('fraction:3:0'))),
    );
    final paintings = find.descendant(
      of: find.byType(CurriculumVisual),
      matching: find.byType(CustomPaint),
    );
    expect(paintings, findsNothing);
    expect(tester.takeException(), isNull);
  });
}
