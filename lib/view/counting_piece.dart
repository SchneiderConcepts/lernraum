import 'package:flutter/material.dart';

/// The same pieces are used on the work surface, in the exchange guide and in
/// drag feedback, so a group still looks like itself while it is being moved.
class CountingPiece extends StatelessWidget {
  const CountingPiece({
    required this.level,
    required this.width,
    this.loose = false,
    super.key,
  });

  final int level;
  final double width;
  final bool loose;

  double get _ratio => level == 0 && !loose ? 1 : (level >= 2 ? 1.8 : 2.15);

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size(width, width / _ratio),
    painter: _CountingPainter(
      level,
      loose,
      Theme.of(context).brightness == Brightness.dark,
    ),
  );
}

class _CountingPainter extends CustomPainter {
  const _CountingPainter(this.level, this.loose, this.dark);

  final int level;
  final bool loose, dark;

  static const _cubeColors = [Color(0xff309e8d), Color(0xff497cc5)];
  static const _trayColors = [
    Color(0xffcf934e),
    Color(0xff8261a8),
    Color(0xffc86450),
    Color(0xff367d93),
    Color(0xff9a6383),
    Color(0xff777640),
  ];

  Offset _project(Offset origin, double x, double y, double z) =>
      origin + Offset(x + .30 * z, y - .48 * z);

  void _face(Canvas canvas, Color color, List<Offset> points) {
    final path = Path()..addPolygon(points, true);
    canvas.drawPath(path, Paint()..color = color);
    canvas.drawPath(
      path,
      Paint()
        ..color = _shade(color, -.34).withValues(alpha: .64)
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = .55
        ..style = PaintingStyle.stroke,
    );
  }

  Color _shade(Color base, double amount) => Color.lerp(
    base,
    amount < 0 ? const Color(0xff241d30) : const Color(0xfffff7df),
    amount.abs(),
  )!;

  void _shadow(Canvas canvas, Offset center, double width, double height) {
    for (final (scale, opacity) in [(1.0, .08), (.84, .10), (.65, .11)]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: center,
          width: width * scale,
          height: height * scale,
        ),
        Paint()
          ..color = const Color(0xff161622)
              .withValues(alpha: dark ? opacity * 1.5 : opacity),
      );
    }
  }

  // x runs along the visible front, z into the picture, and y vertically.
  void _block(
    Canvas canvas,
    Offset origin, {
    required double width,
    required double depth,
    required double height,
    required Color color,
  }) {
    Offset p(double x, double y, double z) => _project(origin, x, y, z);
    final frontLeft = p(0, 0, 0);
    final frontRight = p(width, 0, 0);
    final backLeft = p(0, 0, depth);
    final backRight = p(width, 0, depth);
    _face(canvas, _shade(color, -.22), [
      p(width, height, 0),
      p(width, height, depth),
      backRight,
      frontRight,
    ]);
    _face(canvas, color, [
      frontLeft,
      frontRight,
      p(width, height, 0),
      p(0, height, 0),
    ]);
    _face(canvas, _shade(color, .32), [
      frontLeft,
      backLeft,
      backRight,
      frontRight,
    ]);
    canvas.drawLine(
      frontLeft + const Offset(.45, .35),
      frontRight - const Offset(.45, -.35),
      Paint()
        ..color = const Color(0xfffffff0).withValues(alpha: .65)
        ..strokeWidth = .58,
    );
  }

  // The ten spaces always have the same location, whether the parts are
  // free on the table or enclosed by the walls of the next tray.
  void _tray(
    Canvas canvas,
    Offset origin,
    double width,
    int tier, {
    bool loose = false,
  }) {
    final depth = width * .50;
    final wallHeight = width * .075;
    final rail = width * .030;
    final color = _trayColors[tier - 1];
    Offset p(double x, double y, double z) => _project(origin, x, y, z);
    if (!loose) {
      _shadow(
        canvas,
        p(width * .52, width * .015, 0),
        width * 1.08,
        depth * .24,
      );
      _face(canvas, _shade(color, -.23), [
        p(0, 0, 0),
        p(width, 0, 0),
        p(width, 0, depth),
        p(0, 0, depth),
      ]);
      // Draw the back and both side rails before the contents. With
      // this projection the left rail crosses the first column in screen
      // space, so compositing it last would cover both cube tops.
      _block(
        canvas,
        p(0, -wallHeight, depth - rail),
        width: width,
        depth: rail,
        height: wallHeight,
        color: color,
      );
      for (final side in [width - rail, 0.0]) {
        _block(
          canvas,
          p(side, -wallHeight, 0),
          width: rail,
          depth: depth - rail,
          height: wallHeight,
          color: color,
        );
      }
    }

    final horizontal = (width - 2 * rail) / 5;
    final vertical = (depth - 2 * rail) / 2;
    for (var row = 1; row >= 0; row--) {
      for (var column = 0; column < 5; column++) {
        final x = rail + (column + .075) * horizontal;
        final z = rail + (row + .07) * vertical;
        if (tier == 1) {
          final pieceWidth = horizontal * .79;
          _block(
            canvas,
            p(x, -pieceWidth * .66, z),
            width: pieceWidth,
            depth: vertical * .63,
            height: pieceWidth * .66,
            color: _cubeColors[column % _cubeColors.length],
          );
        } else if (tier == 2) {
          _tray(
            canvas,
            p(x, -width * .012, z + width * .04),
            horizontal * .79,
            tier - 1,
          );
        } else {
          final tokenWidth = horizontal * .78;
          _block(
            canvas,
            p(x, -width * .10, z),
            width: tokenWidth,
            depth: vertical * .68,
            height: width * .10,
            color: _trayColors[tier - 2],
          );
          _block(
            canvas,
            p(x + tokenWidth * .10, -width * .106, z + vertical * .12),
            width: tokenWidth * .80,
            depth: vertical * .47,
            height: width * .025,
            color: _shade(_trayColors[tier - 2], -.16),
          );
        }
      }
    }

    if (!loose) {
      // The near lip sits below the cube tops so neither row is hidden.
      final lip = wallHeight * .42;
      _block(
        canvas,
        p(0, -lip, 0),
        width: width,
        depth: rail,
        height: lip + rail,
        color: color,
      );
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (level == 0 && !loose) {
      final width = size.width * .79;
      final origin = Offset(size.width * .02, size.height * .30);
      _shadow(
        canvas,
        Offset(size.width * .51, size.height * .91),
        size.width * .91,
        size.height * .20,
      );
      _block(
        canvas,
        origin,
        width: width,
        depth: width * .73,
        height: width * .84,
        color: _cubeColors.first,
      );
      return;
    }
    final width = size.width * .82;
    final tier = loose ? level + 1 : level;
    _tray(
      canvas,
      Offset(size.width * .03, size.height * .76),
      width,
      tier,
      loose: loose,
    );
  }

  @override
  bool shouldRepaint(_CountingPainter oldDelegate) =>
      level != oldDelegate.level ||
      loose != oldDelegate.loose ||
      dark != oldDelegate.dark;
}
