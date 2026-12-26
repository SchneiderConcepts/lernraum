import 'package:flutter/material.dart';

import '../model/math_guide.dart';
import '../model/path_material_text.dart';
import 'curriculum_visual.dart';
import 'learning_text.dart';
import 'math_guide_figure.dart';

/// The index belongs to the source learning path, before adaptive ranking.
class PathMaterial extends StatelessWidget {
  const PathMaterial({
    required this.goalId,
    required this.routeIndex,
    super.key,
  });

  final String goalId;
  final int routeIndex;

  Widget _illustration(String spec, String description) => Semantics(
    image: true,
    excludeSemantics: true,
    attributedLabel: LearningText.instructionLabel(description),
    child: CurriculumVisual(spec),
  );

  @override
  Widget build(BuildContext context) => switch ((goalId, routeIndex)) {
    ('M1.01', 0) => _illustration('blocks:12', GuidedIllustrationText.bundle),
    ('M1.01', 1) => const _Diagram(PathMaterialText.compare),
    ('M1.03', 0) => const _Diagram(PathMaterialText.ten),
    ('M1.07', 0) => _illustration('clock:5:0', GuidedIllustrationText.clock),
    ('M1.07', 1) => const CurriculumVisual('coins:2:1'),
    ('M2.01', 0) => _illustration(
      'blocks:103',
      GuidedIllustrationText.hundreds,
    ),
    ('M2.02', 0) => const _Diagram(PathMaterialText.towers),
    ('M2.03', 2) => const _Diagram(PathMaterialText.rows),
    ('M2.05', 1) => const _Diagram(PathMaterialText.columns),
    ('M3.02', 0) => const CurriculumVisual('grid:2:4'),
    ('M3.04', 1) => const CurriculumVisual('blocks:503'),
    ('M3.10', 0) => const CurriculumVisual('grid:5:2'),
    ('M4.02', 0) => const _Diagram(PathMaterialText.thirds),
    ('M4.02', 1) => const _Diagram(PathMaterialText.fifths),
    ('M4.06', 0 || 1 || 2) => const CurriculumVisual('grid:10:10'),
    ('M4.09', 0) => const _Diagram(PathMaterialText.covered),
    _ => MathGuideFigure(MathGuide.all[(goalId, routeIndex)]),
  };
}

class _Diagram extends StatelessWidget {
  const _Diagram(this.kind);
  final PathMaterialText kind;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      image: true,
      attributedLabel: LearningText.instructionLabel(kind.description),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(14),
            ),
            child: AspectRatio(
              aspectRatio: switch (kind) {
                PathMaterialText.towers || PathMaterialText.rows => 1.8,
                PathMaterialText.thirds ||
                PathMaterialText.covered ||
                PathMaterialText.columns => 2.4,
                _ => 3.2,
              },
              child: CustomPaint(
                painter: _PatternPainter(
                  kind,
                  colors,
                  MediaQuery.highContrastOf(context),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PatternPainter extends CustomPainter {
  const _PatternPainter(this.kind, this.colors, this.highContrast);

  final PathMaterialText kind;
  final ColorScheme colors;
  final bool highContrast;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final unit = size.width / 100;
    final h = size.height / unit;
    canvas.save();
    canvas.scale(unit);
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..color = colors.onSurface
      ..strokeWidth = (highContrast ? 1.2 : .8)
          .clamp(1.2 / unit, double.infinity)
          .toDouble()
      ..strokeCap = StrokeCap.round;
    final dot = Paint()
      ..color = highContrast ? colors.onSurface : colors.primary;
    final fill = Paint()..color = colors.secondaryContainer;
    void grid(int columns, int rows, double cell, Offset origin) {
      for (var i = 0; i <= columns; i++) {
        final start = origin + Offset(i * cell, 0);
        canvas.drawLine(start, start + Offset(0, rows * cell), edge);
      }
      for (var i = 0; i <= rows; i++) {
        final start = origin + Offset(0, i * cell);
        canvas.drawLine(start, start + Offset(columns * cell, 0), edge);
      }
    }

    void cross(Rect rect) {
      canvas.drawLine(rect.topLeft, rect.bottomRight, edge);
      canvas.drawLine(rect.bottomLeft, rect.topRight, edge);
    }

    switch (kind) {
      case PathMaterialText.compare:
        for (var row = 0; row < 2; row++) {
          for (var i = 0; i < (row == 0 ? 9 : 11); i++) {
            canvas.drawCircle(
              Offset(10 + 8.0 * i, h / 2 - 5 + 10 * row),
              3,
              dot,
            );
          }
        }
      case PathMaterialText.ten:
        final origin = Offset(5, h / 2 - 12);
        grid(5, 2, 12, origin);
        for (var i = 0; i < 9; i++) {
          canvas.drawCircle(
            origin + Offset(6 + 12.0 * (i % 5), 6 + 12.0 * (i ~/ 5)),
            3.6,
            dot,
          );
        }
        for (var i = 0; i < 3; i++) {
          canvas.drawCircle(Offset(75 + i * 9.0, h / 2), 3.6, dot);
        }
      case PathMaterialText.towers:
        final baseline = h / 2 + 24.5;
        canvas.drawLine(Offset(28, baseline), Offset(72, baseline), edge);
        for (final (left, count) in [(36.0, 7), (57.0, 5)]) {
          final top = baseline - count * 7;
          canvas.drawRect(Rect.fromLTWH(left, top, 7, count * 7.0), fill);
          grid(1, count, 7, Offset(left, top));
        }
      case PathMaterialText.rows:
        for (var i = 0; i < 20; i++) {
          canvas.drawCircle(
            Offset(35 + (i % 4) * 10.0, h / 2 - 20 + (i ~/ 4) * 10),
            3.7,
            dot,
          );
        }
      case PathMaterialText.columns:
        for (var i = 0; i < 18; i++) {
          final center = Offset(
            20 + (i % 6) * 12.0,
            h / 2 - 12 + (i ~/ 6) * 12,
          );
          cross(Rect.fromCenter(center: center, width: 7, height: 7));
        }
      case PathMaterialText.thirds:
        for (final parts in [3, 6]) {
          final y = h / 2 + (parts == 3 ? -16 : 3);
          final width = 90 / parts;
          final first = Rect.fromLTWH(5, y, width, 13);
          canvas.drawRect(first, fill);
          canvas.save();
          canvas.clipRect(first);
          for (var x = 5.0; x < first.right + 13; x += 4) {
            canvas.drawLine(Offset(x, y), Offset(x - 13, y + 13), edge);
          }
          canvas.restore();
          canvas.drawRect(Rect.fromLTWH(5, y, 90, 13), edge);
          for (var i = 1; i < parts; i++) {
            canvas.drawLine(
              Offset(5 + i * width, y),
              Offset(5 + i * width, y + 13),
              edge,
            );
          }
        }
      case PathMaterialText.fifths:
        for (var i = 0; i < 5; i++) {
          final center = Offset(12 + i * 19.0, h / 2);
          final group = Rect.fromCenter(center: center, width: 14, height: 14);
          if (i < 2) canvas.drawRect(group.inflate(1.9), edge);
          canvas.drawRect(group, edge);
          for (final x in [-3.1, 3.1]) {
            for (final y in [-3.1, 3.1]) {
              canvas.drawCircle(center + Offset(x, y), 2.3, dot);
            }
          }
        }
      case PathMaterialText.covered:
        final y = h / 2 - 16.5;
        final cover = Rect.fromLTWH(77.5, y, 11, 33);
        canvas.drawRect(cover, fill);
        grid(7, 3, 11, Offset(11.5, y));
        cross(cover);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PatternPainter oldDelegate) =>
      oldDelegate.kind != kind ||
      oldDelegate.colors != colors ||
      oldDelegate.highContrast != highContrast;
}
