import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../model/math_guide.dart';
import 'learning_text.dart';

class MathGuideFigure extends StatelessWidget {
  const MathGuideFigure(this.guide, {super.key});
  final MathGuide? guide;

  @override
  Widget build(BuildContext context) {
    final data = guide;
    if (data == null) return const SizedBox.shrink();
    final colors = Theme.of(context).colorScheme;
    final high = MediaQuery.highContrastOf(context);
    return Semantics(
      image: true,
      excludeSemantics: true,
      attributedLabel: LearningText.instructionLabel(data.description),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colors.surface,
              border: Border.all(
                color: high ? colors.onSurface : colors.outlineVariant,
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                spacing: 8,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (data.figure != GuideFigure.cards)
                    AspectRatio(
                      aspectRatio: 120 / 54,
                      child: CustomPaint(
                        painter: _GuidePainter(data, colors, high),
                      ),
                    ),
                  if (data.steps.isNotEmpty) _Steps(data.steps),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Steps extends StatelessWidget {
  const _Steps(this.rows);
  final List<List<String>> rows;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final high = MediaQuery.highContrastOf(context);
    final style = theme.textTheme.titleMedium?.copyWith(
      color: colors.onSecondaryContainer,
    );
    Widget cell(String value) => DecoratedBox(
      decoration: BoxDecoration(
        color: colors.secondaryContainer,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: high ? colors.onSurface : colors.outline),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
        child: Text(
          value,
          locale: const Locale('de', 'AT'),
          textAlign: TextAlign.center,
          style: style,
        ),
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        // Keep labels underneath their objects and place values in columns.
        // On very large text, wrap whole cards before splitting a word.
        final scaler = MediaQuery.textScalerOf(context);
        bool align(List<String> row) {
          if (row.length < 2) return false;
          final room =
              (constraints.maxWidth - 6 * (row.length - 1)) / row.length - 12;
          if (row.every((v) => v.length == 1)) return room >= scaler.scale(18);
          return row.every((value) {
            final width = TextPainter.computeWidth(
              text: TextSpan(text: value, style: style),
              textDirection: TextDirection.ltr,
              textScaler: scaler,
              locale: const Locale('de', 'AT'),
            );
            return width.ceil() <= room;
          });
        }

        return Column(
          spacing: 8,
          children: [
            for (final row in rows)
              if (align(row))
                Row(
                  spacing: 6,
                  children: [for (final v in row) Expanded(child: cell(v))],
                )
              else
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  alignment: WrapAlignment.center,
                  children: [for (final v in row) cell(v)],
                ),
          ],
        );
      },
    );
  }
}

class _GuidePainter extends CustomPainter {
  _GuidePainter(this.guide, this.colors, this.high);
  final MathGuide guide;
  final ColorScheme colors;
  final bool high;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    canvas.save();
    final unit = size.width / 120;
    canvas.scale(unit);
    final ink = Paint()
      ..color = colors.onSurface
      ..style = PaintingStyle.stroke
      ..strokeWidth = (high ? 1.4 : .9).clamp(1.0 / unit, double.infinity)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fine = Paint()
      ..color = colors.onSurface
      ..style = PaintingStyle.stroke
      ..strokeWidth = high ? 1 : .6;
    final accent = Paint()..color = high ? colors.onSurface : colors.primary;
    final background = Paint()..color = colors.surface;
    final fill = Paint()..color = colors.secondaryContainer;
    final border = Paint()
      ..color = colors.onSurface
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    final data = guide.values;
    final a = data.firstOrNull ?? 0;
    final b = data.length > 1 ? data[1] : 0;
    void line(double x, double y, double x2, double y2, [Paint? pen]) =>
        canvas.drawLine(Offset(x, y), Offset(x2, y2), pen ?? ink);
    void rect(
      double x,
      double y,
      double w,
      double h, [
      Paint? body,
      Paint? outline,
    ]) {
      final r = Rect.fromLTWH(x, y, w, h);
      if (body != null) canvas.drawRect(r, body);
      canvas.drawRect(r, outline ?? ink);
    }

    void circle(double x, double y, double r, [Paint? body]) {
      if (body != null) canvas.drawCircle(Offset(x, y), r, body);
      canvas.drawCircle(Offset(x, y), r, ink);
    }

    void polygon(List<Offset> pts, [Paint? body]) {
      final p = Path()..addPolygon(pts, true);
      if (body != null) canvas.drawPath(p, body);
      canvas.drawPath(p, ink);
    }

    void box(double x, double y, double w, [double? height]) {
      final h = height ?? w;
      final o = h * .32;
      polygon([
        Offset(x, y),
        Offset(x + o, y - o),
        Offset(x + w + o, y - o),
        Offset(x + w, y),
      ], fill);
      polygon([
        Offset(x + w, y),
        Offset(x + w + o, y - o),
        Offset(x + w + o, y + h - o),
        Offset(x + w, y + h),
      ], fill);
      rect(x, y, w, h, background);
    }

    void grid(int columns, int rows) {
      final cell = math.min(100 / columns, 44 / rows);
      final x = 60 - columns * cell / 2, y = 27 - rows * cell / 2;
      for (var i = 1; i < columns; i++) {
        line(
          x + i * cell,
          y,
          x + i * cell,
          y + rows * cell,
          data.length > 2 && data[2] == i ? border : fine,
        );
      }
      for (var i = 1; i < rows; i++) {
        line(x, y + i * cell, x + columns * cell, y + i * cell, fine);
      }
      rect(
        x,
        y,
        columns * cell,
        rows * cell,
        null,
        guide.figure == GuideFigure.grid ? ink : fine,
      );
    }

    void dots(
      double x,
      double y,
      int count, {
      bool ring = false,
      int remove = 0,
    }) {
      for (var i = 0; i < count; i++) {
        final pos = x + 11 * i;
        circle(pos, y, 3.8, ring ? fill : accent);
        if (remove > 0 && i >= count - remove) {
          line(
            pos - 4,
            y + 6,
            pos + 4,
            y - 6,
            Paint()
              ..color = colors.surface
              ..strokeWidth = 3.0,
          );
          line(pos - 4, y + 6, pos + 4, y - 6, border);
        }
      }
    }

    switch (guide.figure) {
      case GuideFigure.cards:
        break;
      case GuideFigure.dots:
      case GuideFigure.take:
        dots(60 - 5.5 * (a - 1), 27, a, remove: b);
      case GuideFigure.rows:
        final x = 60 - 5.5 * (math.max(a, b) - 1);
        dots(x, 18, a, ring: true);
        dots(x, 36, b);
      case GuideFigure.join:
        dots(35 - 5.5 * (a - 1), 27, a, ring: true);
        dots(85 - 5.5 * (b - 1), 27, b);
        line(60, 12, 60, 42, fine);
      case GuideFigure.frame:
        final cols = data.length == 3 ? data[2] : b;
        final rows = b ~/ cols;
        grid(cols, rows);
        final s = math.min(100 / cols, 44 / rows);
        for (var i = 0; i < a; i++) {
          canvas.drawCircle(
            Offset(
              60 + (i % cols + .5 - cols / 2) * s,
              27 + (i ~/ cols + .5 - rows / 2) * s,
            ),
            s * .30,
            accent,
          );
        }
      case GuideFigure.groups:
        final step = 108 / a;
        final radius = math.min(step * .4, 19.0);
        for (var i = 0; i < a; i++) {
          final x = 6 + step * (i + .5);
          circle(x, 27, radius, fill);
          final cols = b <= 2 ? 2 : 3;
          for (var j = 0; j < b; j++) {
            final dx = b == 5 && j >= 3
                ? j - 3 - .5
                : j % cols - (cols - 1) / 2;
            canvas.drawCircle(
              Offset(
                x + dx * radius * .55,
                27 + (b <= 2 ? 0 : j ~/ cols - .5) * radius * .6,
              ),
              radius * .18,
              accent,
            );
          }
        }
      case GuideFigure.jumps:
        final step = 87 / (a - 1);
        line(10, 36, 110, 36);
        for (var i = 0; i < a; i++) {
          final x = 16 + i * step;
          circle(x, 36, 2.0, accent);
          if (i < a - 1 && (b == 0 || i == 0)) {
            final span = step * (b == 0 ? 1 : b);
            canvas.drawPath(
              Path()
                ..moveTo(x, 32)
                ..quadraticBezierTo(x + span / 2, -8, x + span, 32),
              ink,
            );
            line(x + span, 32, x + span - 6, 29);
            line(x + span, 32, x + span, 25);
          }
        }
      case GuideFigure.ticks:
        line(8, 27, 112, 27);
        for (var i = 0; i <= a; i++) {
          final x = 10 + i * 100 / a;
          line(x, 21, x, 33, ink);
          if (i == b && b != 0) circle(x, 16, 3, accent);
        }
        circle(10, 27, 2, accent);
        circle(110, 27, 2, accent);
      case GuideFigure.grid:
        grid(a, b);
      case GuideFigure.strips:
        line(15, 6, 15, 48);
        rect(15, 10, 12.0 * a, 11, fill);
        rect(15, 30, 12.0 * b, 11, background);
        if (a == b) {
          for (var i = 1; i < b; i++) {
            line(15 + 12.0 * i, 30, 15 + 12.0 * i, 41);
          }
        }
      case GuideFigure.animals:
        for (final x in [21.0, 60.0, 99.0]) {
          final cat = x > 90;
          if (cat) {
            for (final side in [-1.0, 1.0]) {
              polygon([
                Offset(x + side * 4, 17),
                Offset(x + side * 14, 8),
                Offset(x + side * 13, 26),
              ], fill);
            }
          }
          circle(x, 27, 14, fill);
          for (final side in [-1.0, 1.0]) {
            if (cat) {
              for (final y in [28.0, 33.0]) {
                line(x + side * 5, 31, x + side * 18, y);
              }
            } else {
              final ear = Rect.fromCenter(
                center: Offset(x + side * 13, 23),
                width: 9,
                height: 20,
              );
              canvas.drawOval(ear, accent);
              canvas.drawOval(ear, ink);
            }
            circle(x + side * 5, 24, 1.5, accent);
            canvas.drawArc(
              Rect.fromCenter(
                center: Offset(x + side * 3, 31),
                width: 6,
                height: 7,
              ),
              0,
              math.pi,
              false,
              ink,
            );
          }
          polygon([
            Offset(x - 2, 28),
            Offset(x + 2, 28),
            Offset(x, 31),
          ], accent);
        }
      case GuideFigure.baskets:
        for (final x in [23.0, 97.0]) {
          canvas.drawArc(
            Rect.fromCenter(center: Offset(x, 27), width: 28, height: 30),
            math.pi,
            math.pi,
            false,
            ink,
          );
          if (x > 60) {
            for (final dx in [-9.0, 0.0, 9.0]) {
              rect(x + dx - 4, 17 + dx.abs() / 2, 8, 14, accent);
            }
          }
          polygon([
            Offset(x - 19, 27),
            Offset(x + 19, 27),
            Offset(x + 14, 42),
            Offset(x - 14, 42),
          ], fill);
          for (final i in [-2, -1, 0, 1, 2]) {
            line(x + i * 6, 30, x + i * 5, 39);
          }
        }
        line(47, 27, 73, 27, border);
        line(66, 20, 73, 27, border);
        line(66, 34, 73, 27, border);
      case GuideFigure.objects:
        final stone = a == 0 ? 20.0 : 100.0;
        final book = a == 0 ? 60.0 : 20.0;
        final pen = a == 0 ? 100.0 : 60.0;
        polygon([
          Offset(stone - 16, 30),
          Offset(stone - 11, 20),
          Offset(stone + 3, 17),
          Offset(stone + 12, 21),
          Offset(stone + 16, 31),
          Offset(stone + 8, 37),
          Offset(stone - 10, 37),
        ], fill);
        line(stone - 8, 24, stone, 22, fine);
        rect(book - 13, 11, 26, 34, background);
        rect(book - 13, 9, 26, 32, fill);
        line(book - 8, 9, book - 8, 41);
        rect(book - 4, 15, 12, 6, background);
        rect(pen - 4, 14, 8, 31, fill);
        line(pen, 14, pen, 40);
        line(pen - 4, 40, pen + 4, 40);
        polygon([
          Offset(pen - 4, 14),
          Offset(pen + 4, 14),
          Offset(pen, 6),
        ], background);
        circle(pen, 7, .9, accent);
      case GuideFigure.pens:
        for (final (x, y, striped) in [
          (12.0, 10.0, true),
          (68.0, 10.0, false),
          (40.0, 34.0, true),
        ]) {
          final shade = Paint()
            ..color = striped
                ? const Color(0xff982329)
                : const Color(0xff1552a2);
          rect(x, y, 33, 9, shade);
          polygon([
            Offset(x + 33, y),
            Offset(x + 40, y + 4.5),
            Offset(x + 33, y + 9),
          ], fill);
          final mark = Paint()
            ..color = Colors.white
            ..strokeWidth = 1.5;
          for (var i = 1; i < 6; i++) {
            if (striped) {
              line(x + 5.0 * i, y + 1, x + 5.0 * i - 2, y + 8, mark);
            } else {
              canvas.drawCircle(Offset(x + 5 * i, y + 4.5), 1.25, mark);
            }
          }
        }
      case GuideFigure.up:
        rect(40, 4, 40, 46, fill);
        circle(60, 41, 4, accent);
        line(60, 34, 60, 19, border);
        line(60, 19, 55, 24);
        line(60, 19, 65, 24);
        circle(60, 12, 4, background);
      case GuideFigure.balance:
        polygon(const [Offset(60, 12), Offset(49, 46), Offset(71, 46)], fill);
        line(21, 12, 99, 12, border);
        for (final x in [25.0, 95.0]) {
          line(x, 12, x - 14, 32);
          line(x, 12, x + 14, 32);
          final pan = Path()
            ..moveTo(x - 14, 32)
            ..quadraticBezierTo(x, 51, x + 14, 32)
            ..close();
          canvas.drawPath(pan, fill);
          canvas.drawPath(pan, ink);
        }
      case GuideFigure.vessel:
        rect(39, 7, 42, 40, background);
        if (a > 0) {
          canvas.drawRect(Rect.fromLTWH(40, 47 - a * 4.0, 40, a * 4.0), accent);
        }
        for (var i = 0; i <= 10; i++) {
          line(81, 47 - 4.0 * i, i % 5 == 0 ? 92 : 87, 47 - 4.0 * i);
        }
      case GuideFigure.pour:
        for (var i = 0; i < a; i++) {
          final x = 6 + (i + .5) * 82 / a;
          polygon([
            Offset(x - 9, 14),
            Offset(x + 9, 14),
            Offset(x + 7, 41),
            Offset(x - 7, 41),
          ], fill);
          line(x - 7, 19, x + 7, 19, border);
        }
        rect(90, 6, 21, 36, background);
        final handle = Path()
          ..moveTo(111, 13)
          ..quadraticBezierTo(124, 23, 111, 32);
        canvas.drawPath(handle, ink);
      case GuideFigure.hands:
      case GuideFigure.quarters:
      case GuideFigure.dial:
        circle(60, 27, 23, background);
        Offset polar(int minute, double r) {
          final theta = minute * math.pi / 30;
          return Offset(60 + math.sin(theta) * r, 27 - math.cos(theta) * r);
        }
        if (guide.figure == GuideFigure.quarters) {
          line(37, 27, 83, 27, border);
          line(60, 4, 60, 50, border);
        } else if (guide.figure == GuideFigure.hands) {
          canvas.drawLine(const Offset(60, 27), polar(7, 22), border);
          canvas.drawLine(const Offset(60, 27), polar(41, 12), border);
        } else {
          for (var i = 0; i < 60; i++) {
            canvas.drawLine(
              polar(i, i % 5 == 0 ? 18 : 21),
              polar(i, 23),
              i % 5 == 0 ? ink : fine,
            );
          }
          canvas.drawLine(const Offset(60, 27), polar(a, 21), border);
        }
        circle(60, 27, 1.8, accent);
      case GuideFigure.stars:
        for (var i = 0; i < a; i++) {
          polygon([
            for (var j = 0; j < 10; j++)
              Offset(
                24 + 24 * i + math.sin(j * math.pi / 5) * (j.isEven ? 11 : 5),
                27 - math.cos(j * math.pi / 5) * (j.isEven ? 11 : 5),
              ),
          ], fill);
        }
      case GuideFigure.cylinder:
        line(42, 14, 42, 41);
        line(78, 14, 78, 41);
        final base = Rect.fromCenter(
          center: const Offset(60, 41),
          width: 36,
          height: 15,
        );
        canvas.drawArc(base, 0, math.pi, false, ink);
        canvas.drawOval(base.shift(const Offset(0, -27)), fill);
        canvas.drawOval(base.shift(const Offset(0, -27)), ink);
      case GuideFigure.cube:
        if (a == 1) {
          box(26, 17, 58, 28);
        } else {
          box(39, 17, 31);
        }
      case GuideFigure.roll:
        box(22, 20, 23);
        circle(82, 28, 15, fill);
        line(10, 43, 110, 43);
      case GuideFigure.layers:
        for (final y in [36.0, 14.0]) {
          for (final z in [1.0, 0.0]) {
            for (final x in [47.0, 58.0]) {
              box(x + z * 4.2, y - z * 4.2, 11);
            }
          }
        }
      case GuideFigure.square:
        rect(40, 7, 40, 40, fill);
        if (a == 1) circle(55, 7, 2.5, accent);
        if (a == 2) {
          line(40, 7, 80, 7, border);
          line(80, 7, 80, 47, border);
        }
      case GuideFigure.mirror:
        if (a == 2) grid(6, 1);
        line(60, 3, 60, 51, border);
        circle(
          switch (a) {
            0 => 53,
            2 => 35,
            _ => 29,
          },
          27,
          4.0,
          accent,
        );
      case GuideFigure.heart:
        rect(33, 4, 27, 46, fill);
        line(60, 4, 60, 50, border);
        final cut = Path()
          ..moveTo(60, 16)
          ..cubicTo(48, -4, 20, 16, 60, 44);
        canvas.drawPath(cut, ink);
      case GuideFigure.parallel:
        for (final y in [13.0, 41.0]) {
          line(24, y, 96, y, border);
          if (a == 1) {
            for (var i = 0; i < 3; i++) {
              line(6 + 6.0 * i, y, 9 + 6.0 * i, y);
              line(99 + 6.0 * i, y, 102 + 6.0 * i, y);
            }
          }
        }
        if (a == 1) {
          line(24, 13, 24, 41);
          line(96, 13, 96, 41);
        } else {
          for (final x in [32.0, 60.0, 88.0]) {
            line(x, 13, x, 41);
            line(x - 2, 27, x + 2, 27);
          }
        }
      case GuideFigure.pattern:
        if (a == 3) {
          for (final x in [33.0, 60.0, 87.0]) {
            final stripe = x < 80;
            circle(
              x,
              27,
              11,
              Paint()
                ..color = stripe
                    ? const Color(0xffffd641)
                    : const Color(0xff57ce7c),
            );
            final mark = Paint()
              ..color = const Color(0xff182120)
              ..strokeWidth = 1.7;
            for (final i in [-5.0, 0.0, 5.0]) {
              if (stripe) {
                line(x + i, 20, x + i, 34, mark);
              } else {
                canvas.drawCircle(Offset(x + i, 27), 1.6, mark);
              }
            }
          }
        } else {
          for (var i = 0; i < 6; i++) {
            final x = 15 + 18.0 * i;
            if (a == 0 && i.isEven) {
              polygon([
                for (var j = 0; j < 10; j++)
                  Offset(
                    x + math.sin(j * math.pi / 5) * (j.isEven ? 8 : 4),
                    27 - math.cos(j * math.pi / 5) * (j.isEven ? 8 : 4),
                  ),
              ], fill);
            } else if (a == 2 && i.isOdd) {
              rect(x - 6, 21, 12, 12, fill);
            } else {
              circle(x, 27, a == 1 ? (i % 3 == 0 ? 7 : 4) : 6, fill);
            }
          }
        }
      case GuideFigure.net:
        for (final p in const [
          Offset(0, 0),
          Offset(-1, 0),
          Offset(1, 0),
          Offset(0, -1),
          Offset(0, 1),
        ]) {
          rect(
            52 + p.dx * 16,
            19 + p.dy * 16,
            16,
            16,
            p == Offset.zero ? accent : fill,
          );
        }
      case GuideFigure.path:
        grid(5, 3);
        final step = 44 / 3;
        final start = Offset(60 - 1.5 * step, 27 + step / 2);
        final bend = start + Offset(step * 2, 0);
        final end = bend - Offset(0, step);
        canvas.drawCircle(start, 2.2, accent);
        canvas.drawLine(start, bend, border);
        canvas.drawLine(bend, end, border);
        line(end.dx - 3, end.dy + 4, end.dx, end.dy, border);
        line(end.dx + 3, end.dy + 4, end.dx, end.dy, border);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GuidePainter oldDelegate) =>
      oldDelegate.guide != guide ||
      oldDelegate.colors != colors ||
      oldDelegate.high != high;
}
