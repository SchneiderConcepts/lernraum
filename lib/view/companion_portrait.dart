import 'dart:math' as math;
import 'dart:async';

import 'package:flutter/material.dart';

import '../model/companion_identity.dart';

class CompanionPortrait extends StatefulWidget {
  const CompanionPortrait(
    this.animal, {
    this.size = 64,
    this.animate = false,
    this.reaction,
    super.key,
  });
  final CompanionAnimal animal;
  final double size;
  final bool animate;
  final Object? reaction;
  @override
  State<CompanionPortrait> createState() => _PortraitState();
}

class _PortraitState extends State<CompanionPortrait>
    with SingleTickerProviderStateMixin {
  late final motion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1650),
  );
  Timer? idle;
  bool active = false;
  bool greeting = true;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(CompanionPortrait old) {
    super.didUpdateWidget(old);
    _sync();
    if (active &&
        (old.reaction != widget.reaction || old.animal != widget.animal))
      _play(true);
  }

  void _sync() {
    final next =
        widget.animate &&
        !MediaQuery.disableAnimationsOf(context) &&
        !MediaQuery.of(context).reduceMotion &&
        TickerMode.of(context);
    if (next == active) return;
    active = next;
    idle?.cancel();
    if (active) {
      _play(true);
      idle = Timer.periodic(const Duration(seconds: 8), (_) {
        if (!motion.isAnimating) _play(false);
      });
    } else {
      motion.reset();
    }
  }

  void _play(bool wave) {
    greeting = wave;
    motion.forward(from: 0);
  }

  @override
  void dispose() {
    idle?.cancel();
    motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: AnimatedBuilder(
        animation: motion,
        builder: (_, _) => CustomPaint(
          size: Size.square(widget.size),
          painter: _PortraitPainter(widget.animal, motion.value, greeting),
        ),
      ),
    ),
  );
}

class _PortraitPainter extends CustomPainter {
  const _PortraitPainter(this.animal, this.t, this.greeting);
  final CompanionAnimal animal;
  final double t;
  final bool greeting;
  double get lift => math.sin(t * math.pi);
  double get wave => greeting ? lift * math.sin(4 * math.pi * t) : 0;
  void pivot(Canvas c, double x, double y, double angle) {
    c.translate(x, y);
    c.rotate(angle);
    c.translate(-x, -y);
  }

  static const _ink = Color(0xff352e3c);
  static const _cream = Color(0xfffff2da);
  static const _cheek = Color(0xffef99a1);
  static const _white = Colors.white;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);
    final background = switch (animal) {
      CompanionAnimal.fox => const Color(0xffffe0b7),
      CompanionAnimal.owl => const Color(0xffe6ddff),
      CompanionAnimal.rabbit => const Color(0xffffdce4),
      CompanionAnimal.turtle => const Color(0xffcdf3dc),
    };
    canvas.drawCircle(const Offset(50, 50), 48, Paint()..color = background);
    _sparkle(canvas, 20, 33);
    _sparkle(canvas, 81, 41);
    _oval(canvas, 50, 85, 29, 4, _ink.withValues(alpha: .13));
    canvas.translate(0, -lift * (greeting ? 4 : 1));
    pivot(canvas, 50, 73, greeting ? -.115 * lift : .018 * lift);
    switch (animal) {
      case CompanionAnimal.fox:
        _fox(canvas);
      case CompanionAnimal.owl:
        _owl(canvas);
      case CompanionAnimal.rabbit:
        _rabbit(canvas);
      case CompanionAnimal.turtle:
        _turtle(canvas);
    }
    canvas.restore();
  }

  void _fox(Canvas canvas) {
    const orange = Color(0xffe68b51);
    const rust = Color(0xffac5347);
    canvas.save();
    pivot(canvas, 39, 78, .68 * wave);
    _shape(
      canvas,
      Path()
        ..moveTo(41, 79)
        ..cubicTo(32, 84, 15, 79, 14, 66)
        ..quadraticBezierTo(26, 69, 33, 75)
        ..close(),
      rust,
    );
    canvas.restore();
    _oval(canvas, 49, 73, 16, 11, orange, outlined: true);
    _shape(
      canvas,
      Path()
        ..moveTo(22, 46)
        ..lineTo(18, 19)
        ..quadraticBezierTo(20, 13, 26, 17)
        ..lineTo(42, 30)
        ..quadraticBezierTo(50, 27, 58, 30)
        ..lineTo(74, 17)
        ..quadraticBezierTo(81, 13, 82, 20)
        ..lineTo(78, 46)
        ..quadraticBezierTo(84, 60, 68, 66)
        ..lineTo(54, 74)
        ..quadraticBezierTo(50, 76, 46, 74)
        ..lineTo(32, 66)
        ..quadraticBezierTo(16, 60, 22, 46)
        ..close(),
      orange,
    );
    _shape(
      canvas,
      Path()
        ..moveTo(25, 26)
        ..lineTo(27, 40)
        ..lineTo(35, 33)
        ..close(),
      rust,
      outlined: false,
    );
    _shape(
      canvas,
      Path()
        ..moveTo(75, 26)
        ..lineTo(73, 40)
        ..lineTo(65, 33)
        ..close(),
      rust,
      outlined: false,
    );
    _shape(
      canvas,
      Path()
        ..moveTo(22, 52)
        ..quadraticBezierTo(36, 47, 50, 63)
        ..quadraticBezierTo(64, 47, 78, 52)
        ..quadraticBezierTo(80, 60, 67, 65)
        ..lineTo(52, 73)
        ..quadraticBezierTo(50, 74, 48, 73)
        ..lineTo(33, 65)
        ..quadraticBezierTo(20, 60, 22, 52)
        ..close(),
      _cream,
      outlined: false,
    );
    _eye(canvas, 39, 49);
    _eye(canvas, 61, 49);
    _oval(canvas, 34, 57, 4, 2, _cheek);
    _oval(canvas, 66, 57, 4, 2, _cheek);
    _oval(canvas, 50, 63, 3.5, 2.5, _ink);
    _smile(canvas, 50, 66);
  }

  void _owl(Canvas canvas) {
    const lavender = Color(0xffa38acb);
    const plum = Color(0xff795da6);
    _oval(canvas, 40, 82, 7, 3, const Color(0xffeaa466), outlined: true);
    _oval(canvas, 60, 82, 7, 3, const Color(0xffeaa466), outlined: true);
    _shape(
      canvas,
      Path()
        ..moveTo(24, 42)
        ..lineTo(24, 22)
        ..quadraticBezierTo(26, 19, 38, 29)
        ..quadraticBezierTo(50, 24, 62, 29)
        ..quadraticBezierTo(74, 19, 76, 22)
        ..lineTo(76, 42)
        ..cubicTo(88, 59, 76, 81, 50, 82)
        ..cubicTo(24, 81, 12, 59, 24, 42)
        ..close(),
      lavender,
    );
    _oval(canvas, 27, 62, 6, 12, plum);
    canvas.save();
    pivot(canvas, 71, 55, -lift * (greeting ? 1.52 : 0) + .38 * wave);
    _oval(canvas, 73, 62, 6, 12, plum);
    canvas.restore();
    _oval(canvas, 38, 46, 14, 14, _cream);
    _oval(canvas, 62, 46, 14, 14, _cream);
    _eye(canvas, 39, 46, radius: 4.3);
    _eye(canvas, 61, 46, radius: 4.3);
    _oval(canvas, 29, 54, 3.5, 2, _cheek);
    _oval(canvas, 71, 54, 3.5, 2, _cheek);
    _shape(
      canvas,
      Path()
        ..moveTo(45, 54)
        ..quadraticBezierTo(50, 49, 55, 54)
        ..lineTo(50, 61)
        ..close(),
      const Color(0xffffbe77),
    );
    _smile(canvas, 42, 66, color: plum);
    _smile(canvas, 58, 66, color: plum);
    _smile(canvas, 50, 73, color: plum);
  }

  void _rabbit(Canvas canvas) {
    const fur = Color(0xfff0d7c6);
    _oval(canvas, 49, 75, 17, 10, fur, outlined: true);
    for (final (x, angle) in [(38.0, -.26), (62.0, .26)]) {
      canvas.save();
      canvas.translate(x, 31);
      canvas.rotate(angle + wave * .29);
      _oval(canvas, 0, 0, 8, 19, fur, outlined: true);
      _oval(canvas, 0, -2, 3.5, 12, _cheek);
      canvas.restore();
    }
    _oval(canvas, 50, 59, 27, 20, fur, outlined: true);
    _oval(canvas, 45, 66, 9, 6, _cream);
    _oval(canvas, 55, 66, 9, 6, _cream);
    _oval(canvas, 32, 62, 4, 2.5, _cheek);
    _oval(canvas, 68, 62, 4, 2.5, _cheek);
    _eye(canvas, 39, 55);
    _eye(canvas, 61, 55);
    _oval(canvas, 50, 63, 3.5, 2.5, const Color(0xffad566a));
    _smile(canvas, 46, 66);
    _smile(canvas, 54, 66);
  }

  void _turtle(Canvas canvas) {
    const green = Color(0xff8bc79a);
    const shell = Color(0xff567d65);
    _shape(
      canvas,
      Path()
        ..moveTo(27, 69)
        ..quadraticBezierTo(18, 70, 14, 63)
        ..quadraticBezierTo(12, 75, 27, 76)
        ..close(),
      green,
    );
    _oval(canvas, 33, 78, 7.5, 5, green, outlined: true);
    canvas.save();
    pivot(canvas, 54, 75, -lift * (greeting ? .9 : 0) + wave * .32);
    _oval(canvas, 58, 78, 7.5, 5, green, outlined: true);
    canvas.restore();
    _shape(
      canvas,
      Path()
        ..moveTo(57, 69)
        ..quadraticBezierTo(61, 60, 62, 51)
        ..cubicTo(65, 32, 88, 33, 88, 50)
        ..quadraticBezierTo(89, 62, 74, 63)
        ..quadraticBezierTo(71, 75, 61, 76)
        ..close(),
      green,
    );
    _shape(
      canvas,
      Path()
        ..moveTo(22, 70)
        ..cubicTo(21, 37, 65, 32, 68, 69)
        ..quadraticBezierTo(46, 81, 22, 70)
        ..close(),
      shell,
    );
    const plate = Color(0xff8fb377);
    _shape(
      canvas,
      Path()
        ..moveTo(43, 46)
        ..lineTo(53, 51)
        ..lineTo(51, 61)
        ..lineTo(40, 63)
        ..lineTo(34, 54)
        ..close(),
      plate,
      outlined: false,
    );
    _shape(
      canvas,
      Path()
        ..moveTo(25, 67)
        ..lineTo(33, 57)
        ..lineTo(39, 65)
        ..lineTo(37, 72)
        ..quadraticBezierTo(30, 71, 25, 67)
        ..close(),
      plate,
      outlined: false,
    );
    _shape(
      canvas,
      Path()
        ..moveTo(42, 66)
        ..lineTo(52, 64)
        ..lineTo(58, 70)
        ..quadraticBezierTo(49, 73, 40, 73)
        ..close(),
      plate,
      outlined: false,
    );
    _shape(
      canvas,
      Path()
        ..moveTo(56, 53)
        ..quadraticBezierTo(61, 57, 64, 67)
        ..lineTo(61, 69)
        ..lineTo(54, 62)
        ..close(),
      plate,
      outlined: false,
    );
    _eye(canvas, 76, 47);
    _oval(canvas, 72, 54, 3.5, 2, _cheek);
    _smile(canvas, 82, 53);
  }

  void _sparkle(Canvas canvas, double x, double y) => _shape(
    canvas,
    Path()
      ..moveTo(x, y - 5)
      ..quadraticBezierTo(x + 1, y - 1, x + 5, y)
      ..quadraticBezierTo(x + 1, y + 1, x, y + 5)
      ..quadraticBezierTo(x - 1, y + 1, x - 5, y)
      ..quadraticBezierTo(x - 1, y - 1, x, y - 5)
      ..close(),
    _white,
    outlined: false,
  );

  void _eye(Canvas canvas, double x, double y, {double radius = 3.4}) {
    final blink = (1 - (t - .36).abs() / .065).clamp(0.0, 1.0);
    canvas.save();
    canvas.translate(x + lift * 1.1, y);
    canvas.scale(1.0, 1 - .93 * blink);
    canvas.translate(-x, -y);
    _oval(canvas, x, y, radius, radius + .6, _ink);
    _oval(canvas, x - 1, y - 1.4, 1, 1, _white);
    canvas.restore();
  }

  void _smile(Canvas canvas, double x, double y, {Color color = _ink}) =>
      canvas.drawPath(
        Path()
          ..moveTo(x - 3.5, y)
          ..quadraticBezierTo(x, y + 4, x + 3.5, y),
        _stroke(color, 1.45),
      );

  void _oval(
    Canvas canvas,
    double x,
    double y,
    double rx,
    double ry,
    Color color, {
    bool outlined = false,
  }) {
    final oval = Rect.fromCenter(
      center: Offset(x, y),
      width: rx * 2,
      height: ry * 2,
    );
    if (outlined) canvas.drawOval(oval, _stroke(_ink, 3));
    canvas.drawOval(oval, Paint()..color = color);
  }

  void _shape(Canvas canvas, Path path, Color color, {bool outlined = true}) {
    if (outlined) canvas.drawPath(path, _stroke(_ink, 3));
    canvas.drawPath(path, Paint()..color = color);
  }

  Paint _stroke(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  bool shouldRepaint(_PortraitPainter oldDelegate) =>
      oldDelegate.animal != animal ||
      oldDelegate.t != t ||
      oldDelegate.greeting != greeting;
}
