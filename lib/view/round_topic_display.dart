import 'package:flutter/material.dart';

import '../model/round_task.dart';
import 'round_strings.dart';

class RoundTopicDisplay extends StatefulWidget {
  const RoundTopicDisplay({super.key, required this.display});

  final TopicDisplay display;

  @override
  State<RoundTopicDisplay> createState() => _RoundTopicDisplayState();
}

class _RoundTopicDisplayState extends State<RoundTopicDisplay> {
  bool _showText = false;

  @override
  Widget build(BuildContext context) => switch (widget.display) {
    DataDisplay(:final heading, :final rows, unitsPerMark: null) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(header: true, child: Text(heading)),
        for (final (label, amount) in rows)
          Semantics(
            container: true,
            label: RoundStrings.operandGroup(label, amount),
            child: ExcludeSemantics(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: Text(label)),
                    Text('$amount'),
                  ],
                ),
              ),
            ),
          ),
      ],
    ),
    DataDisplay(:final heading, :final rows) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(header: true, child: Text(heading)),
        for (final (label, amount) in rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label),
                _illustration(
                  RoundStrings.chartMarks(amount),
                  Wrap(
                    spacing: 3,
                    runSpacing: 3,
                    children: [
                      for (var index = 0; index < amount; index++)
                        const _Cell(filled: true),
                    ],
                  ),
                ),
              ],
            ),
          ),
        _toggle(),
      ],
    ),
    ShapeDisplay(:final shapes) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 6,
          children: [
            for (final (index, shape) in shapes.indexed)
              Column(
                children: [
                  if (shapes.length > 1) Text(RoundStrings.figureLetter(index)),
                  _illustration(
                    RoundStrings.shapeDescription(shape),
                    SizedBox.square(
                      dimension: 52,
                      child: CustomPaint(
                        painter: _ShapePainter(
                          shape,
                          Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
        _toggle(),
      ],
    ),
    GridDisplay(:final rows) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (index, row) in rows.indexed)
          _illustration(
            RoundStrings.gridRow(index, row),
            Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Wrap(
                spacing: 3,
                children: [
                  for (final value in row.split(''))
                    _Cell(filled: value == '1'),
                ],
              ),
            ),
          ),
        _toggle(),
      ],
    ),
  };

  Widget _toggle() => TextButton(
    onPressed: () => setState(() => _showText = !_showText),
    child: Text(
      _showText ? RoundStrings.hideDiagramText : RoundStrings.showDiagramText,
    ),
  );

  Widget _illustration(String description, Widget child) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Semantics(
        image: !_showText,
        label: _showText ? null : description,
        child: ExcludeSemantics(child: child),
      ),
      if (_showText) Text(description),
    ],
  );
}

class _Cell extends StatelessWidget {
  const _Cell({required this.filled});
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;
    return SizedBox.square(
      dimension: 16,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: filled ? color : null,
          border: Border.all(color: color),
        ),
      ),
    );
  }
}

class _ShapePainter extends CustomPainter {
  const _ShapePainter(this.shape, this.color);
  final RoundShape shape;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 2.5;
    final center = size.center(Offset.zero);
    switch (shape) {
      case RoundShape.circle:
        canvas.drawCircle(center, 20, paint);
      case RoundShape.triangle:
        final path = Path()
          ..moveTo(center.dx, center.dy - 20)
          ..lineTo(center.dx + 20, center.dy + 17)
          ..lineTo(center.dx - 20, center.dy + 17)
          ..close();
        canvas.drawPath(path, paint);
      case RoundShape.square:
        canvas.drawRect(
          Rect.fromCenter(center: center, width: 38, height: 38),
          paint,
        );
      case RoundShape.rectangle:
        canvas.drawRect(
          Rect.fromCenter(center: center, width: 44, height: 26),
          paint,
        );
    }
  }

  @override
  bool shouldRepaint(_ShapePainter oldDelegate) =>
      shape != oldDelegate.shape || color != oldDelegate.color;
}
