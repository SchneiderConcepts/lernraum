import '../model/messages.dart';

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../model/number_board.dart';
import 'dienes_material.dart';

/// Offline illustrations for authored curriculum tasks. Data is restricted to
/// the supported formats and dimensions before it reaches the painter.
class CurriculumVisual extends StatelessWidget {
  const CurriculumVisual(this.spec, {super.key});

  final String spec;

  @override
  Widget build(BuildContext context) {
    final parts = spec.split(':');
    final args = parts.skip(1).map(int.tryParse).toList();
    if (args.any((item) => item == null)) return const SizedBox.shrink();
    final values = args.cast<int>();
    final label = _description(parts.first, values);
    if (label == null) return const SizedBox.shrink();
    return Semantics(
      image: true,
      label: label,
      child: ExcludeSemantics(
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: parts.first == 'blocks'
                    ? DienesMaterial(
                        board: NumberBoard.canonical(values.single),
                      )
                    : AspectRatio(
                        aspectRatio: 1.8,
                        child: CustomPaint(
                          painter: _CurriculumPainter(
                            parts.first,
                            values,
                            Theme.of(context).colorScheme,
                          ),
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Describe hand positions without doing the learner's conversion to time.
  static String _clockDescription(int hour, int minute) {
    const marks = [
      'up',
      'one',
      'two',
      'right',
      'four',
      'five',
      'down',
      'seven',
      'eight',
      'left',
      'ten',
      'eleven',
    ];
    String mark(int index) => Messages.text('Clock_${marks[index % 12]}');
    final short = minute == 0
        ? mark(hour)
        : Messages.text(
            'Clock_between',
            values: {'from': mark(hour), 'to': mark(hour + 1)},
          );
    final place = mark(minute ~/ 5);
    final ticks = minute % 5;
    final long = ticks == 0
        ? place
        : Messages.text(
            ticks == 1 ? 'Clock_afterOne' : 'Clock_after',
            values: {'place': place, 'ticks': ticks},
          );
    return Messages.text('Clock_face', values: {'short': short, 'long': long});
  }

  static String? _description(String type, List<int> values) => switch ((
    type,
    values,
  )) {
    ('clock', [final hour, final minute])
        when hour >= 1 && hour <= 12 && minute >= 0 && minute < 60 =>
      _clockDescription(hour, minute),
    ('fraction', [final part, final whole])
        when part >= 0 && whole > 0 && whole <= 24 && part <= whole =>
      Messages.text(
        'CurriculumVisual_description_fraction_final_part_final_whole',
        values: {'whole': whole, 'part': part},
      ),
    ('bars', [final a, final b, final c])
        when values.every((value) => value >= 0 && value <= 20) =>
      Messages.text(
        'CurriculumVisual_description_bars_final_a_final_b_final_c',
        values: {'a': a, 'b': b, 'c': c},
      ),
    ('grid', [final columns, final rows])
        when values.every((value) => value >= 1 && value <= 12) =>
      Messages.text(
        'CurriculumVisual_description_grid_final_columns_final_rows',
        values: {'columns': columns, 'rows': rows},
      ),
    ('net', []) => Messages.text('CurriculumVisual_description_net'),
    ('coins', _)
        when values.isNotEmpty &&
            values.length <= 8 &&
            values.every((value) => value == 1 || value == 2) =>
      Messages.text(
        'CurriculumVisual_description_coins',
        values: {'value': values.join(', ')},
      ),
    ('blocks', [final total]) when total >= 0 && total <= 1000 => Messages.text(
      'CurriculumVisual_description_blocks_final_total',
      values: {
        'value': total ~/ 100,
        'value2': (total ~/ 10) % 10,
        'value3': total % 10,
      },
    ),
    ('mirror', []) => Messages.text('CurriculumVisual_description_mirror'),
    ('map', []) => Messages.text('CurriculumVisual_description_map'),
    ('shapes', []) => Messages.text('CurriculumVisual_description_shapes'),
    _ => null,
  };
}

class _CurriculumPainter extends CustomPainter {
  const _CurriculumPainter(this.kind, this.values, this.colors);

  final String kind;
  final List<int> values;
  final ColorScheme colors;

  static const _frame = Size(360, 200);

  Paint _paint(Color color, {double? stroke}) => Paint()
    ..color = color
    ..strokeWidth = stroke ?? 0
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..style = stroke == null ? PaintingStyle.fill : PaintingStyle.stroke;

  void _word(
    Canvas canvas,
    String text,
    Offset center, {
    double size = 17,
    Color? color,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color ?? colors.onSurface,
          fontFamily: 'sans-serif',
          fontSize: size,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      center - Offset(painter.width / 2, painter.height / 2),
    );
    painter.dispose();
  }

  void _polygon(
    Canvas canvas,
    List<Offset> points,
    Color fill, {
    Color? outline,
  }) {
    final path = Path()..addPolygon(points, true);
    canvas.drawPath(path, _paint(fill));
    if (outline != null) canvas.drawPath(path, _paint(outline, stroke: 2));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(
      size.width / _frame.width,
      size.height / _frame.height,
    );
    canvas
      ..save()
      ..translate(
        (size.width - _frame.width * scale) / 2,
        (size.height - _frame.height * scale) / 2,
      )
      ..scale(scale);
    switch (kind) {
      case 'clock':
        _clock(canvas);
      case 'fraction':
        _fraction(canvas);
      case 'bars':
        _bars(canvas);
      case 'grid':
        _grid(canvas);
      case 'net':
        _net(canvas);
      case 'coins':
        _coins(canvas);
      case 'mirror':
        _mirror(canvas);
      case 'map':
        _map(canvas);
      case 'shapes':
        _shapes(canvas);
    }
    canvas.restore();
  }

  Offset _around(Offset center, double radius, double phase) =>
      center + Offset(math.cos(phase) * radius, math.sin(phase) * radius);

  void _clock(Canvas canvas) {
    const center = Offset(180, 100);
    canvas.drawCircle(center, 91, _paint(colors.surface));
    canvas.drawCircle(center, 91, _paint(colors.outline, stroke: 3));
    for (var index = 0; index < 60; index++) {
      final angle = math.pi * index / 30 - math.pi / 2;
      if (index % 5 == 0) {
        _word(
          canvas,
          index == 0 ? '12' : '${index ~/ 5}',
          _around(center, 68, angle),
          size: 18,
        );
      }
      canvas.drawLine(
        _around(center, index % 5 == 0 ? 80 : 85, angle),
        _around(center, 87, angle),
        _paint(colors.outline, stroke: index % 5 == 0 ? 2 : 1),
      );
    }
    final [hour, minute] = values;
    final minuteAngle = math.pi / 30 * minute - math.pi / 2;
    final hourAngle = math.pi / 6 * (hour + minute / 60) - math.pi / 2;
    canvas.drawLine(
      center,
      _around(center, 46, hourAngle),
      _paint(colors.onSurface, stroke: 7),
    );
    canvas.drawLine(
      center,
      _around(center, 64, minuteAngle),
      _paint(colors.primary, stroke: 4),
    );
    canvas.drawCircle(center, 5, _paint(colors.primary));
  }

  void _fraction(Canvas canvas) {
    final [part, whole] = values;
    final circle = Rect.fromCircle(center: const Offset(180, 100), radius: 85);
    for (var index = 0; index < whole; index++) {
      final span = math.pi * 2 / whole;
      final start = -math.pi / 2 + span * index;
      canvas.drawArc(
        circle,
        start,
        span,
        true,
        _paint(index < part ? colors.primary : colors.surface),
      );
      canvas.drawArc(
        circle,
        start,
        span,
        true,
        _paint(colors.outline, stroke: 2),
      );
    }
  }

  void _bars(Canvas canvas) {
    const base = 168.0;
    final maximum = math.max(1, values.reduce(math.max));
    final step = maximum <= 8 ? 1 : (maximum / 8).ceil();
    final scale = 136 / maximum;
    for (var count = 0; count <= maximum; count += step) {
      final y = base - count * scale;
      canvas.drawLine(
        Offset(60, y),
        Offset(314, y),
        _paint(colors.outlineVariant, stroke: 1),
      );
      _word(canvas, '$count', Offset(44, y), size: 15);
    }
    for (final (index, value) in values.indexed) {
      final left = 81.0 + index * 80;
      final color = [colors.primary, colors.secondary, colors.tertiary][index];
      canvas.drawRect(
        Rect.fromLTWH(left, base - value * scale, 49, value * scale),
        _paint(color),
      );
      _word(canvas, const ['A', 'B', 'C'][index], Offset(left + 24.5, 184));
    }
    canvas.drawLine(
      const Offset(60, 25),
      const Offset(60, base),
      _paint(colors.onSurface, stroke: 2),
    );
    canvas.drawLine(
      const Offset(60, base),
      const Offset(314, base),
      _paint(colors.onSurface, stroke: 2),
    );
  }

  void _cells(
    Canvas canvas,
    List<(int, int)> positions,
    double cell,
    Offset origin,
  ) {
    for (final (x, y) in positions) {
      final rect = Rect.fromLTWH(
        origin.dx + x * cell,
        origin.dy + y * cell,
        cell,
        cell,
      );
      canvas.drawRect(
        rect,
        _paint(
          (x + y).isEven ? colors.primaryContainer : colors.secondaryContainer,
        ),
      );
      canvas.drawRect(rect, _paint(colors.outline, stroke: 1.8));
    }
  }

  void _grid(Canvas canvas) {
    final [columns, rows] = values;
    final cell = math.min(300 / columns, 170 / rows);
    _cells(
      canvas,
      [
        for (var y = 0; y < rows; y++)
          for (var x = 0; x < columns; x++) (x, y),
      ],
      cell,
      Offset((360 - cell * columns) / 2, (200 - cell * rows) / 2),
    );
  }

  void _net(Canvas canvas) => _cells(
    canvas,
    [(1, 0), (0, 1), (1, 1), (2, 1), (3, 1), (1, 2)],
    53,
    const Offset(74, 20),
  );

  void _coins(Canvas canvas) {
    final diameter = math.min(88.0, 318 / values.length);
    final spacing = diameter * 1.08;
    final origin = 180 - (values.length - 1) * spacing / 2;
    for (final (index, value) in values.indexed) {
      final center = Offset(origin + index * spacing, 100);
      final radius = diameter / 2;
      final silver = value == 2
          ? const Color(0xffddd8cc)
          : const Color(0xffbfbeb1);
      final gold = value == 2
          ? const Color(0xffbda460)
          : const Color(0xffdec27a);
      canvas.drawCircle(
        center + const Offset(2, 4),
        radius,
        _paint(const Color(0xff625d51).withValues(alpha: .38)),
      );
      canvas.drawCircle(center, radius, _paint(value == 2 ? silver : gold));
      canvas.drawCircle(
        center,
        radius * .75,
        _paint(value == 2 ? gold : silver),
      );
      canvas.drawCircle(
        center,
        radius * .94,
        _paint(const Color(0xff716957), stroke: 1),
      );
      _word(
        canvas,
        '$value €',
        center,
        size: diameter * .39,
        color: const Color(0xff413527),
      );
    }
  }

  void _mirror(Canvas canvas) {
    const x = 180.0;
    for (var y = 14; y < 190; y += 14) {
      canvas.drawLine(
        Offset(x, y.toDouble()),
        Offset(x, y + 7.0),
        _paint(colors.outline, stroke: 2),
      );
    }
    final heart = Path()
      ..moveTo(x, 65)
      ..cubicTo(105, -2, 52, 69, 86, 115)
      ..cubicTo(106, 143, 148, 166, x, 179);
    canvas.drawPath(heart, _paint(colors.tertiaryContainer));
    canvas.drawPath(heart, _paint(colors.tertiary, stroke: 4));
  }

  void _map(Canvas canvas) {
    const school = Offset(71, 94),
        tree = Offset(182, 91),
        pond = Offset(288, 104);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(10, 11, 340, 178),
        const Radius.circular(20),
      ),
      _paint(colors.secondaryContainer),
    );
    final path = Path()
      ..moveTo(28, 132)
      ..cubicTo(120, 146, 175, 118, 335, 134);
    canvas.drawPath(path, _paint(colors.surface, stroke: 12));
    canvas.drawRect(
      Rect.fromCenter(center: school, width: 57, height: 45),
      _paint(colors.surface),
    );
    _polygon(canvas, [
      const Offset(34, 79),
      const Offset(70, 48),
      const Offset(108, 79),
    ], colors.tertiary);
    canvas.drawRect(
      const Rect.fromLTWH(65, 94, 13, 23),
      _paint(colors.primary),
    );
    canvas.drawRect(
      const Rect.fromLTWH(49, 88, 10, 11),
      _paint(colors.secondary),
    );
    canvas.drawRect(
      const Rect.fromLTWH(83, 88, 10, 11),
      _paint(colors.secondary),
    );
    canvas.drawRect(
      Rect.fromCenter(center: tree + const Offset(0, 9), width: 8, height: 37),
      _paint(const Color(0xff92674d)),
    );
    for (final offset in const [
      Offset(-13, -12),
      Offset(11, -18),
      Offset(0, -26),
    ]) {
      canvas.drawCircle(tree + offset, 19, _paint(const Color(0xff34896a)));
    }
    canvas.drawOval(
      Rect.fromCenter(center: pond, width: 84, height: 43),
      _paint(const Color(0xff3695b9)),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: pond + const Offset(10, -5),
        width: 36,
        height: 8,
      ),
      _paint(const Color(0xff7dd2e8)),
    );
    for (final (word, x) in [
      (Messages.text('CurriculumPainter_map'), school.dx),
      (Messages.text('CurriculumPainter_map_2'), tree.dx),
      (Messages.text('CurriculumPainter_map_3'), pond.dx),
    ]) {
      _word(canvas, word, Offset(x, 160), color: colors.onSecondaryContainer);
    }
  }

  void _shapes(Canvas canvas) {
    canvas.drawCircle(
      const Offset(68, 100),
      37,
      _paint(colors.primaryContainer),
    );
    canvas.drawCircle(
      const Offset(68, 100),
      37,
      _paint(colors.primary, stroke: 3),
    );
    const square = Rect.fromLTWH(143, 63, 74, 74);
    canvas.drawRect(square, _paint(colors.secondaryContainer));
    canvas.drawRect(square, _paint(colors.secondary, stroke: 3));
    _polygon(
      canvas,
      const [Offset(290, 58), Offset(335, 137), Offset(245, 137)],
      colors.tertiaryContainer,
      outline: colors.tertiary,
    );
  }

  @override
  bool shouldRepaint(_CurriculumPainter oldDelegate) =>
      kind != oldDelegate.kind ||
      values.join(':') != oldDelegate.values.join(':') ||
      colors != oldDelegate.colors;
}
