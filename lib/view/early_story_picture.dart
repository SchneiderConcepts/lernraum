import 'package:flutter/material.dart';

enum _Scene { stones, birds, pears, counters }

/// A visual retelling of the narrated problem. Removal is shown as a
/// direction and a quantity, never a second flock or an already split set.
class EarlyStoryPicture extends StatelessWidget {
  const EarlyStoryPicture._(this._scene);

  final _Scene _scene;

  static Widget? forTask(String taskId) => switch (taskId) {
    'curriculum:M1.03:1' => const EarlyStoryPicture._(_Scene.stones),
    'curriculum:M1.03:2' => const EarlyStoryPicture._(_Scene.birds),
    'curriculum:M1.05:1' => const EarlyStoryPicture._(_Scene.pears),
    'curriculum:M1.05:2' => const EarlyStoryPicture._(_Scene.counters),
    _ => null,
  };

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 570),
        child: AspectRatio(
          aspectRatio: 540 / 240,
          child: CustomPaint(painter: _StoryPainter(_scene)),
        ),
      ),
    ),
  );
}

class _StoryPainter extends CustomPainter {
  const _StoryPainter(this.scene);

  final _Scene scene;
  static const ink = Color(0xff263953);
  static const white = Color(0xffffffff);
  static const teal = Color(0xff16614f);
  static const sky = Color(0xffd7f2ff);
  static const cream = Color(0xffffedcd);
  static const red = Color(0xffb53440);

  Paint _paint(Color color, [double stroke = 0]) => Paint()
    ..color = color
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round
    ..style = stroke == 0 ? PaintingStyle.fill : PaintingStyle.stroke
    ..strokeWidth = stroke;

  void _oval(
    Canvas c,
    double x,
    double y,
    double w,
    double h,
    Color color, [
    double stroke = 0,
  ]) {
    c.drawOval(
      Rect.fromCenter(center: Offset(x, y), width: w, height: h),
      _paint(color, stroke),
    );
  }

  void _shape(Canvas c, Path shape, Color color, [double stroke = 2.7]) {
    c.drawPath(shape, _paint(color));
    c.drawPath(shape, _paint(ink, stroke));
  }

  @override
  void paint(Canvas c, Size size) {
    c.save();
    c.scale(size.width / 540, size.height / 240);
    const radius = Radius.circular(23);
    final start = RRect.fromLTRBR(2, 2, 294, 238, radius);
    final change = RRect.fromLTRBR(338, 2, 538, 238, radius);
    final birds = scene == _Scene.birds;
    final pears = scene == _Scene.pears;
    final leaving = birds || pears;
    c.drawRRect(start, _paint(birds ? sky : const Color(0xffdef2df)));
    c.drawRRect(change, _paint(birds ? sky : cream));
    c.save();
    c.clipRRect(start);
    switch (scene) {
      case _Scene.birds:
        for (var row = 0; row < 3; row++) {
          final y = 65.0 + row * 77;
          _tiles(c, y);
          for (var col = 0; col < 5; col++) {
            c.save();
            c.translate(37 + col * 55.0, y - 26);
            c.scale(0.94);
            _bird(c);
            c.restore();
          }
        }
      case _Scene.pears:
        for (var row = 0; row < 3; row++) {
          for (var col = 0; col < 4; col++) {
            c.save();
            c.translate(43 + col * 66.0, 47 + row * 74.0);
            _pear(c);
            c.restore();
          }
        }
      case _Scene.stones:
        for (var i = 0; i < 8; i++) {
          _stone(c, 46 + (i % 4) * 65.0, 79 + (i ~/ 4) * 84.0, i);
        }
      case _Scene.counters:
        for (var i = 0; i < 6; i++) {
          _counter(c, 65 + (i % 3) * 78.0, 78 + (i ~/ 3) * 84.0);
        }
    }
    c.restore();
    switch (scene) {
      case _Scene.stones:
        for (final (i, point) in const [
          Offset(398, 53),
          Offset(479, 53),
          Offset(439, 120),
          Offset(398, 187),
          Offset(479, 187),
        ].indexed) {
          _stone(c, point.dx, point.dy, i);
        }
      case _Scene.counters:
        _counter(c, 439, 74);
        _counter(c, 398, 163);
        _counter(c, 480, 163);
      case _Scene.birds:
        _flight(c);
      case _Scene.pears:
        _gift(c);
    }
    c.drawRRect(start, _paint(ink, 2.4));
    c.drawRRect(change, _paint(ink, 2.4));
    c.translate(316, 120);
    c.drawCircle(Offset.zero, 36, _paint(white));
    c.drawCircle(Offset.zero, 32, _paint(leaving ? red : teal));
    if (!leaving) c.scale(-1, 1);
    c.drawLine(const Offset(-17, 0), const Offset(16, 0), _paint(white, 8));
    c.drawPath(
      Path()
        ..moveTo(3, -14)
        ..lineTo(17, 0)
        ..lineTo(3, 14),
      _paint(white, 8),
    );
    c.restore();
  }

  void _stone(Canvas c, double x, double y, int index) {
    c.save();
    c.translate(x, y);
    _oval(c, 0, 20, 52, 10, const Color(0x34263953));
    c.rotate(index.isEven ? -0.13 : 0.13);
    final stone = Path()
      ..moveTo(-26, 5)
      ..cubicTo(-24, -21, -4, -27, 11, -19)
      ..cubicTo(28, -11, 35, 13, 16, 19)
      ..cubicTo(1, 24, -28, 23, -26, 5)
      ..close();
    _shape(
      c,
      stone,
      [
        const Color(0xff93adc3),
        const Color(0xffa3abab),
        const Color(0xffc7a691),
      ][index % 3],
    );
    c.drawPath(
      Path()
        ..moveTo(-15, -4)
        ..quadraticBezierTo(-11, -13, -2, -13),
      _paint(const Color(0xbbffffff), 5),
    );
    c.drawPath(
      Path()
        ..moveTo(-18, 10)
        ..quadraticBezierTo(-2, 21, 17, 9),
      _paint(const Color(0x62263953), 6),
    );
    c.restore();
  }

  void _counter(Canvas c, double x, double y) {
    _oval(c, x, y + 4, 56, 56, ink);
    _oval(c, x, y, 56, 56, const Color(0xffef8954));
    _oval(c, x, y, 56, 56, ink, 3);
    _oval(c, x, y, 39, 39, const Color(0xffffdf9b), 4);
  }

  void _tiles(Canvas c, double y) {
    c.drawRect(Rect.fromLTWH(0, y, 300, 18), _paint(const Color(0xff963d36)));
    for (double x = -6; x < 300; x += 28) {
      _shape(
        c,
        Path()
          ..moveTo(x, y)
          ..lineTo(x + 28, y)
          ..lineTo(x + 28, y + 8)
          ..quadraticBezierTo(x + 14, y + 22, x, y + 8)
          ..close(),
        const Color(0xffec805c),
        1.8,
      );
    }
    c.drawLine(Offset(0, y), Offset(300, y), _paint(ink, 3));
  }

  void _bird(Canvas c) {
    for (final x in [-5.0, 6.0]) {
      c.drawLine(Offset(x, 15), Offset(x, 27), _paint(ink, 3));
    }
    _shape(
      c,
      Path()
        ..moveTo(-9, 6)
        ..lineTo(-25, 3)
        ..lineTo(-20, 15)
        ..lineTo(-5, 17)
        ..close(),
      const Color(0xff497a9d),
    );
    _oval(c, 1, 6, 36, 32, white);
    _oval(c, 1, 6, 36, 32, ink, 2.5);
    _shape(
      c,
      Path()
        ..moveTo(13, -15)
        ..lineTo(25, -10)
        ..lineTo(13, -6)
        ..close(),
      const Color(0xffffb649),
      2,
    );
    _oval(c, 6, -12, 26, 26, const Color(0xff42719d));
    _oval(c, 6, -12, 26, 26, ink, 2.5);
    _oval(c, 10, -14, 8, 8, white);
    _oval(c, 11, -14, 5, 5, ink);
    _shape(
      c,
      Path()
        ..moveTo(-18, 10)
        ..quadraticBezierTo(-3, -13, 4, 3)
        ..quadraticBezierTo(10, 16, -18, 10)
        ..close(),
      const Color(0xff6fa4c5),
      2.2,
    );
  }

  void _pear(Canvas c) {
    c.drawPath(
      Path()
        ..moveTo(1, -13)
        ..quadraticBezierTo(-5, -28, 4, -33),
      _paint(ink, 4),
    );
    _shape(
      c,
      Path()
        ..moveTo(0, -24)
        ..quadraticBezierTo(5, -40, 21, -34)
        ..quadraticBezierTo(18, -20, 0, -24)
        ..close(),
      const Color(0xff4c975c),
      2,
    );
    _shape(
      c,
      Path()
        ..moveTo(-11, -11)
        ..cubicTo(-9, -27, 9, -27, 11, -11)
        ..cubicTo(12, 0, 24, 2, 22, 14)
        ..cubicTo(19, 35, -19, 35, -22, 14)
        ..cubicTo(-24, 2, -12, 0, -11, -11)
        ..close(),
      const Color(0xfff9cd44),
    );
    c.drawPath(
      Path()
        ..moveTo(-10, 4)
        ..quadraticBezierTo(-16, 10, -11, 16),
      _paint(const Color(0xfffff3b2), 6),
    );
    _oval(c, 9, 13, 12, 10, const Color(0xffff9358));
  }

  void _flight(Canvas c) {
    for (final (x, y) in [(418.0, 77.0), (450.0, 62.0), (481.0, 79.0)]) {
      _oval(c, x, y, 73, 71, white);
    }
    c.drawPath(
      Path()
        ..moveTo(441, 49)
        ..lineTo(474, 49)
        ..lineTo(450, 92),
      _paint(ink, 9),
    );
    c.drawPath(
      Path()
        ..moveTo(369, 190)
        ..quadraticBezierTo(468, 203, 502, 131),
      _paint(teal, 9),
    );
    c.drawPath(
      Path()
        ..moveTo(470, 141)
        ..lineTo(502, 130)
        ..lineTo(510, 162),
      _paint(teal, 9),
    );
  }

  void _gift(Canvas c) {
    final bow = Path()
      ..moveTo(439, 115)
      ..cubicTo(407, 58, 377, 113, 439, 115)
      ..cubicTo(471, 58, 501, 113, 439, 115);
    _shape(c, bow, red);
    for (final rect in [
      const Rect.fromLTWH(385, 125, 108, 80),
      const Rect.fromLTWH(376, 113, 126, 25),
    ]) {
      final box = RRect.fromRectAndRadius(rect, const Radius.circular(6));
      c.drawRRect(box, _paint(const Color(0xff78c1c1)));
      c.drawRRect(box, _paint(ink, 3));
    }
    c.drawRect(const Rect.fromLTWH(428, 115, 22, 88), _paint(red));
    c.drawPath(
      Path()
        ..moveTo(443, 31)
        ..lineTo(422, 61)
        ..lineTo(458, 61)
        ..moveTo(450, 44)
        ..lineTo(450, 76),
      _paint(ink, 9),
    );
  }

  @override
  bool shouldRepaint(_StoryPainter oldDelegate) => oldDelegate.scene != scene;
}
