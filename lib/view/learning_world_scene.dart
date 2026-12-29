import 'package:flutter/material.dart';

import '../model/companion_identity.dart';
import '../model/learning_world.dart';
import '../model/reward_text.dart';
import '../model/world_rewards.dart';
import 'companion_portrait.dart';
import 'world_reward_shop.dart';
import 'world_text.dart';

class LearningWorldScene extends StatelessWidget {
  const LearningWorldScene(
    this.decoration,
    this.animal, {
    this.compact = false,
    this.equipped = const {},
    super.key,
  });

  final WorldDecoration decoration;
  final CompanionAnimal? animal;
  final bool compact;
  final Map<RewardSlot, WorldReward> equipped;

  @override
  Widget build(BuildContext context) {
    final night = Theme.of(context).brightness == Brightness.dark;
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      image: true,
      label: [
        WorldText.decoration(decoration),
        for (final item in equipped.values) RewardText.label(item),
      ].join('. '),
      excludeSemantics: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: SizedBox(
          height: compact ? 158 : 190,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CustomPaint(painter: _Landscape(decoration, night)),
              if (animal case final appearance?)
                Align(
                  alignment: const Alignment(.47, .54),
                  child: CompanionPortrait(appearance, size: compact ? 50 : 62),
                ),
              for (final item in equipped.values)
                Align(
                  alignment: switch (item.slot) {
                    RewardSlot.accessory => const Alignment(.53, -.24),
                    RewardSlot.pet => const Alignment(.86, .73),
                    RewardSlot.decoration => const Alignment(-.89, .74),
                  },
                  child: DecoratedBox(
                    key: ValueKey(item),
                    decoration: BoxDecoration(
                      color: colors.tertiaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Icon(
                        worldRewardIcon(item),
                        color: colors.onTertiaryContainer,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Landscape extends CustomPainter {
  const _Landscape(this.decoration, this.night);

  final WorldDecoration decoration;
  final bool night;

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;
    final sky = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: night
          ? const [Color(0xff263a57), Color(0xff56667d)]
          : const [Color(0xffb8dcd8), Color(0xffffefce)],
    );
    final area = Offset.zero & size;
    canvas.drawRect(area, Paint()..shader = sky.createShader(area));
    canvas.drawCircle(
      Offset(width * .81, height * .28),
      23,
      Paint()..color = const Color(0xffffebb0),
    );
    for (final (x, y, radius) in const [
      (.13, .20, 2.8),
      (.23, .36, 1.5),
      (.46, .22, 2.1),
      (.59, .31, 1.4),
      (.68, .14, 2.7),
      (.93, .38, 1.5),
    ]) {
      _spark(canvas, Offset(width * x, height * y), radius);
    }

    _fill(
      canvas,
      Path()
        ..moveTo(0, height * .65)
        ..cubicTo(
          width * .21,
          height * .32,
          width * .39,
          height * .42,
          width * .58,
          height * .61,
        )
        ..cubicTo(
          width * .76,
          height * .54,
          width * .88,
          height * .35,
          width,
          height * .5,
        )
        ..lineTo(width, height)
        ..lineTo(0, height)
        ..close(),
      night ? const Color(0xff55756f) : const Color(0xff9abca4),
    );
    _fill(
      canvas,
      Path()
        ..moveTo(0, height * .76)
        ..cubicTo(
          width * .20,
          height * .69,
          width * .24,
          height * .55,
          width * .43,
          height * .60,
        )
        ..cubicTo(
          width * .66,
          height * .74,
          width * .83,
          height * .60,
          width,
          height * .65,
        )
        ..lineTo(width, height)
        ..lineTo(0, height)
        ..close(),
      night ? const Color(0xff41665c) : const Color(0xff77a58b),
    );
    _fill(
      canvas,
      Path()
        ..moveTo(width * .51, height * .65)
        ..cubicTo(
          width * .44,
          height * .76,
          width * .57,
          height * .82,
          width * .42,
          height,
        )
        ..lineTo(width * .60, height)
        ..cubicTo(
          width * .65,
          height * .82,
          width * .49,
          height * .77,
          width * .54,
          height * .66,
        )
        ..close(),
      night ? const Color(0xffb7a38a) : const Color(0xffead5a9),
    );
    for (final (x, y) in const [
      (.09, .83),
      (.15, .91),
      (.39, .87),
      (.80, .88),
      (.89, .78),
      (.92, .91),
    ]) {
      _flower(canvas, Offset(width * x, height * y));
    }

    final anchor = Offset(width * .27, height * .76);
    canvas.save();
    canvas.translate(anchor.dx, anchor.dy);
    switch (decoration) {
      case WorldDecoration.pinwheel:
        canvas.drawLine(
          Offset.zero,
          const Offset(0, -62),
          Paint()
            ..strokeWidth = 4
            ..color = const Color(0xff75472e),
        );
        canvas.translate(0, -62);
        for (final color in const [
          0xffe25650,
          0xff5587ba,
          0xffffca54,
          0xff40937c,
        ]) {
          _fill(
            canvas,
            Path()
              ..lineTo(0, -34)
              ..lineTo(20, -24)
              ..close(),
            Color(color),
          );
          canvas.rotate(1.57079632679);
        }
        canvas.drawCircle(Offset.zero, 5, Paint()..color = Colors.white);
      case WorldDecoration.flowers:
        for (final x in [-24.0, 0.0, 24.0]) {
          final top = Offset(x, x == 0 ? -55 : -32);
          canvas.drawLine(
            Offset(x, 0),
            top,
            Paint()
              ..strokeWidth = 4
              ..color = const Color(0xff225943),
          );
          canvas.save();
          canvas.translate(top.dx, top.dy);
          canvas.scale(3);
          _flower(canvas, Offset.zero);
          canvas.restore();
        }
      case WorldDecoration.snowman:
        final white = Paint()..color = Colors.white;
        final black = Paint()..color = const Color(0xff243340);
        canvas.drawCircle(const Offset(0, -21), 26, white);
        canvas.drawCircle(const Offset(0, -61), 19, white);
        for (final x in [-7.0, 7.0]) {
          canvas.drawCircle(Offset(x, -65), 2.6, black);
        }
        _fill(
          canvas,
          Path()
            ..moveTo(0, -60)
            ..lineTo(16, -56)
            ..lineTo(0, -53)
            ..close(),
          Colors.orange,
        );
        canvas.drawLine(
          const Offset(-15, -44),
          const Offset(15, -44),
          Paint()
            ..strokeWidth = 6
            ..color = Colors.red,
        );
      case WorldDecoration.tree:
        _tree(canvas);
      case WorldDecoration.lantern:
        _lantern(canvas);
      case WorldDecoration.kite:
        _kite(canvas);
    }
    canvas.restore();
  }

  void _fill(Canvas canvas, Path path, Color color) {
    canvas.drawPath(path, Paint()..color = color);
  }

  void _spark(Canvas canvas, Offset position, double radius) {
    final paint = Paint()
      ..color = const Color(0xfffdf1c9)
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.25;
    canvas.drawLine(
      position - Offset(radius, 0),
      position + Offset(radius, 0),
      paint,
    );
    canvas.drawLine(
      position - Offset(0, radius),
      position + Offset(0, radius),
      paint,
    );
  }

  void _flower(Canvas canvas, Offset position) {
    final stalk = Paint()
      ..color = const Color(0xff426a56)
      ..strokeWidth = 1.3;
    canvas.drawLine(position, position.translate(1, -8), stalk);
    final petal = Paint()..color = const Color(0xfffee6ad);
    canvas.drawCircle(position.translate(-1, -9), 2.3, petal);
    canvas.drawCircle(position.translate(2, -10), 2.3, petal);
    canvas.drawCircle(position.translate(1, -12), 2.3, petal);
    canvas.drawCircle(
      position.translate(1, -10),
      1.1,
      Paint()..color = const Color(0xffce8653),
    );
  }

  void _tree(Canvas canvas) {
    final trunk = Paint()
      ..color = const Color(0xff70503d)
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset.zero, const Offset(-2, -52), trunk);
    canvas.drawLine(const Offset(-1, -26), const Offset(14, -43), trunk);
    for (final (x, y, radius, color) in const [
      (-22.0, -49.0, 19.0, Color(0xff5d8e6e)),
      (19.0, -47.0, 19.0, Color(0xff5d8e6e)),
      (1.0, -66.0, 29.0, Color(0xff6a9c77)),
      (6.0, -71.0, 21.0, Color(0xff80ae81)),
    ]) {
      canvas.drawCircle(Offset(x, y), radius, Paint()..color = color);
    }
    for (final position in const [
      Offset(-22, -50),
      Offset(5, -77),
      Offset(18, -55),
      Offset(-5, -47),
    ]) {
      canvas.drawCircle(
        position,
        3.2,
        Paint()..color = const Color(0xfff4cf90),
      );
    }
  }

  void _lantern(Canvas canvas) {
    final frame = Paint()
      ..color = const Color(0xff68543f)
      ..strokeWidth = 3;
    canvas.drawLine(Offset.zero, const Offset(0, -85), frame);
    canvas.drawLine(const Offset(0, -85), const Offset(18, -85), frame);
    canvas.drawLine(const Offset(18, -85), const Offset(18, -75), frame);
    final bulb = Rect.fromCenter(
      center: const Offset(18, -57),
      width: 23,
      height: 33,
    );
    canvas.drawCircle(
      const Offset(18, -57),
      33,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xd0ffe19a), Color(0x00ffe19a)],
        ).createShader(const Rect.fromLTWH(-15, -90, 66, 66)),
    );
    final casing = RRect.fromRectAndRadius(bulb, const Radius.circular(6));
    canvas.drawRRect(casing, Paint()..color = const Color(0xffffd675));
    canvas.drawRRect(casing, frame..style = PaintingStyle.stroke);
    canvas.drawLine(const Offset(18, -72), const Offset(18, -42), frame);
  }

  void _kite(Canvas canvas) {
    final line = Paint()
      ..color = const Color(0xff6e6155)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    canvas.drawPath(
      Path()
        ..moveTo(9, -53)
        ..cubicTo(32, -40, 4, -26, 19, -6),
      line,
    );
    _fill(
      canvas,
      Path()
        ..moveTo(18, -111)
        ..lineTo(-12, -89)
        ..lineTo(9, -53)
        ..close(),
      const Color(0xfff0a77f),
    );
    _fill(
      canvas,
      Path()
        ..moveTo(18, -111)
        ..lineTo(39, -85)
        ..lineTo(9, -53)
        ..close(),
      const Color(0xffc97562),
    );
    canvas.drawLine(const Offset(-12, -89), const Offset(39, -85), line);
    for (final (x, y) in const [(20.0, -40.0), (15.0, -22.0)]) {
      _fill(
        canvas,
        Path()
          ..moveTo(x - 7, y - 4)
          ..lineTo(x + 7, y + 4)
          ..lineTo(x + 7, y - 4)
          ..lineTo(x - 7, y + 4)
          ..close(),
        const Color(0xffffd990),
      );
    }
  }

  @override
  bool shouldRepaint(_Landscape oldDelegate) =>
      oldDelegate.decoration != decoration || oldDelegate.night != night;
}

class PlaceSymbol extends StatelessWidget {
  const PlaceSymbol(this.item, {required this.size, super.key});
  final WorldDecoration item;
  final double size;
  @override
  Widget build(BuildContext context) => switch (item) {
    WorldDecoration.kite => SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _KiteIcon()),
    ),
    WorldDecoration.tree => Icon(Icons.park_outlined, size: size),
    WorldDecoration.lantern => Icon(Icons.emoji_objects_outlined, size: size),
    WorldDecoration.flowers => Icon(Icons.local_florist_outlined, size: size),
    WorldDecoration.pinwheel => Icon(Icons.wind_power, size: size),
    WorldDecoration.snowman => Icon(Icons.ac_unit, size: size),
  };
}

class _KiteIcon extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    canvas.drawPath(
      Path()
        ..moveTo(12, 1)
        ..lineTo(21, 8)
        ..lineTo(12, 18)
        ..lineTo(3, 8)
        ..close(),
      Paint()..color = const Color(0xffda5141),
    );
    canvas.drawPath(
      Path()
        ..moveTo(12, 1)
        ..lineTo(12, 18)
        ..quadraticBezierTo(12, 21, 17, 23)
        ..moveTo(3, 8)
        ..lineTo(21, 8),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = const Color(0xffffce62),
    );
  }

  @override
  bool shouldRepaint(_KiteIcon oldDelegate) => false;
}
