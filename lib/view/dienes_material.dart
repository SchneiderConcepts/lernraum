import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../model/number_board.dart';
import 'workshop_strings.dart';

class DienesMaterial extends StatelessWidget {
  const DienesMaterial({required this.board, super.key});

  final NumberBoard board;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final rows = board.counts.indexed.where(
        (entry) => entry.$1 <= 3 && entry.$2 > 0,
      );
      if (rows.isEmpty) return Text(WorkshopStrings.noDienesBlocks);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (level, count) in rows)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Semantics(
                label: '$count × ${WorkshopStrings.places[level]}',
                child: ExcludeSemantics(
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 9,
                    runSpacing: 8,
                    children: [
                      for (var index = 0; index < math.min(count, 20); index++)
                        DienesBlock(
                          key: ValueKey('dienes-$level-$index'),
                          level: level,
                          width: math.min(
                            const [25.0, 115.0, 138.0, 138.0][level],
                            constraints.maxWidth,
                          ),
                        ),
                      if (count > 20)
                        Text(WorkshopStrings.morePieces(count - 20)),
                    ],
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}

class DienesBlock extends StatelessWidget {
  const DienesBlock({required this.level, required this.width, super.key});

  final int level;
  final double width;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size(width, width * const [1.0, .29, .64, .93][level]),
    painter: _BlockPainter(
      level,
      MediaQuery.highContrastOf(context) ? Theme.of(context).colorScheme : null,
    ),
  );
}

class _BlockPainter extends CustomPainter {
  const _BlockPainter(this.level, this.contrast);

  final ColorScheme? contrast;

  final int level;

  @override
  void paint(Canvas canvas, Size size) {
    final across = level == 0 ? 1 : 10;
    final back = level < 2 ? 1 : 10;
    final high = level < 3 ? 1 : 10;
    final cell = math.min(
      (size.width - 4) / (across + back * .38),
      (size.height - 4) / (high + back * .47),
    );
    final width = across * cell;
    final depth = back * cell;
    final height = high * cell;
    final origin = Offset(
      (size.width - width - depth * .38) / 2,
      (size.height + depth * .47 - height) / 2,
    );
    Offset p(double x, double y, double z) =>
        origin + Offset(x + z * .38, y - z * .47);
    final color =
        contrast?.surface ??
        const [
          Color(0xff4c80cb),
          Color(0xff37a18e),
          Color(0xffc98d45),
          Color(0xff9270b8),
        ][level];
    final edge = Paint()
      ..color =
          contrast?.onSurface ??
          Color.lerp(color, const Color(0xff26202d), .45)!
      ..strokeWidth = contrast == null ? .70 : 1.4;

    void plane(List<Offset> corners, Color fill) {
      final path = Path()..addPolygon(corners, true);
      canvas.drawPath(path, Paint()..color = fill);
      canvas.drawPath(
        path,
        Paint()
          ..color = edge.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = contrast == null ? .8 : 1.8,
      );
    }

    plane([
      p(0, 0, 0),
      p(0, 0, depth),
      p(width, 0, depth),
      p(width, 0, 0),
    ], Color.lerp(color, const Color(0xfffff4d0), .32)!);
    plane([
      p(width, 0, 0),
      p(width, 0, depth),
      p(width, height, depth),
      p(width, height, 0),
    ], Color.lerp(color, const Color(0xff252035), .24)!);
    plane([
      p(0, 0, 0),
      p(width, 0, 0),
      p(width, height, 0),
      p(0, height, 0),
    ], color);

    for (var i = 1; i < across; i++) {
      final x = i * cell;
      canvas.drawLine(p(x, 0, depth), p(x, 0, 0), edge);
      canvas.drawLine(p(x, 0, 0), p(x, height, 0), edge);
    }
    for (var i = 1; i < back; i++) {
      final z = i * cell;
      canvas.drawLine(p(0, 0, z), p(width, 0, z), edge);
      canvas.drawLine(p(width, 0, z), p(width, height, z), edge);
    }
    for (var i = 1; i < high; i++) {
      final y = i * cell;
      canvas.drawLine(p(0, y, 0), p(width, y, 0), edge);
      canvas.drawLine(p(width, y, 0), p(width, y, depth), edge);
    }
  }

  @override
  bool shouldRepaint(_BlockPainter oldDelegate) =>
      level != oldDelegate.level || contrast != oldDelegate.contrast;
}
