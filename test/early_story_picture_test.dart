import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/view/early_story_picture.dart';

void main() {
  testWidgets(
    'Only original early stories have a visual retelling, excluded from narration',
    (tester) async {
      for (final id in [
        'curriculum:M1.03:practice:1',
        'curriculum:M1.05:practice:2',
        'curriculum:M2.03:1',
        'curriculum:M1.03:3',
      ]) {
        expect(EarlyStoryPicture.forTask(id), isNull);
      }
      const ids = ['M1.03:1', 'M1.03:2', 'M1.05:1', 'M1.05:2'];
      for (final id in ids) {
        final picture = EarlyStoryPicture.forTask('curriculum:$id');
        expect(picture, isNotNull);
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Align(
                child: SizedBox(
                  width: 270,
                  child: RepaintBoundary(
                    key: const ValueKey('art'),
                    child: picture,
                  ),
                ),
              ),
            ),
          ),
        );
        final art = find.byKey(const ValueKey('art'));
        expect(tester.getSize(art), const Size(270, 120));
        expect(
          find.descendant(of: art, matching: find.byType(ExcludeSemantics)),
          findsOneWidget,
        );
        final boundary = tester.renderObject<RenderRepaintBoundary>(art);
        await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: 2);
          final data = (await image.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          ))!;
          image.dispose();
          int opacity(int x, int y) => data.getUint8((y * 540 + x) * 4 + 3);
          // Two separate panels and a connecting arrow, with clear top and bottom gutters.
          for (final x in [120, 430]) {
            expect(opacity(x, 30), 255);
            expect(opacity(x, 210), 255);
          }
          expect(opacity(316, 30), 0);
          expect(opacity(316, 120), 255);
          expect(opacity(316, 210), 0);
        });
        expect(tester.takeException(), isNull);
      }
    },
  );
}
