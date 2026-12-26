import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/view/counting_piece.dart';

// Compare the same objects at the same positions, once loose and once in
// the tray. Rasterization also catches an incorrect painter's order.
Future<Uint8List> _render(
  WidgetTester tester,
  Size size,
  int tier, {
  required bool loose,
}) async {
  await tester.pumpWidget(
    Center(
      child: CountingPiece(
        level: loose ? tier - 1 : tier,
        loose: loose,
        width: size.width,
      ),
    ),
  );
  final paint = tester.widget<CustomPaint>(find.byType(CustomPaint));
  final recorder = ui.PictureRecorder();
  paint.painter!.paint(Canvas(recorder), size);
  final picture = recorder.endRecording();
  final bytes = await tester.runAsync(() async {
    final image = await picture.toImage(size.width.ceil(), size.height.ceil());
    final rgba = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    return rgba!.buffer.asUint8List();
  });
  picture.dispose();
  return bytes!;
}

void main() {
  testWidgets('Side rails never hide cubes or nested trays', (tester) async {
    for (final tier in [1, 2, 3]) {
      for (final width in [108.0, 156.0, 562.0]) {
        final size = Size(width, width / (tier == 1 ? 2.15 : 1.8));
        final loose = await _render(tester, size, tier, loose: true);
        final full = await _render(tester, size, tier, loose: false);
        var visible = 0;
        var obscured = 0;
        // The front lip may intentionally cover the base. Compare opaque
        // material above it, avoiding antialiased edges and drop shadows.
        for (var y = 0; y < (size.height * .64).floor(); y++) {
          for (var x = 0; x < size.width.ceil(); x++) {
            final offset = (y * size.width.ceil() + x) * 4;
            if (loose[offset + 3] != 255) continue;
            visible++;
            for (var channel = offset; channel < offset + 3; channel++) {
              if ((loose[channel] - full[channel]).abs() > 3) {
                obscured++;
                break;
              }
            }
          }
        }
        expect(visible, greaterThan(0));
        expect(obscured, 0, reason: 'tier $tier, width $width');
      }
    }
  });
}
