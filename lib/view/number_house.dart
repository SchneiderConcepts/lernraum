import 'package:flutter/material.dart';

import '../model/number_task.dart';
import 'workshop_strings.dart';

class NumberHouse extends StatelessWidget {
  const NumberHouse({required this.task, required this.solved, super.key});

  final NumberTask task;
  final bool solved;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textStyle = Theme.of(context).textTheme.titleLarge;
    final first = task.part!;
    final second = solved ? '${task.value - first}' : '?';
    return Semantics(
      image: true,
      label: WorkshopStrings.numberHouseLabel(
        task.value,
        first,
        solved ? task.value - first : null,
      ),
      child: ExcludeSemantics(
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 325),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomPaint(
                  painter: _Roof(colors.primaryContainer, colors.outline),
                  child: SizedBox(
                    width: double.infinity,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(26, 30, 26, 9),
                      child: Text(
                        '${task.value}',
                        textAlign: TextAlign.center,
                        style: textStyle,
                      ),
                    ),
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: colors.outline),
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(10),
                    ),
                  ),
                  child: Row(
                    children: [
                      for (final (position, number) in [
                        '$first',
                        second,
                      ].indexed)
                        Expanded(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: position == 0
                                  ? colors.secondaryContainer
                                  : colors.surfaceContainerHigh,
                              border: position == 0
                                  ? BorderDirectional(
                                      end: BorderSide(color: colors.outline),
                                    )
                                  : null,
                              borderRadius: position == 0
                                  ? const BorderRadiusDirectional.only(
                                      bottomStart: Radius.circular(9),
                                    )
                                  : const BorderRadiusDirectional.only(
                                      bottomEnd: Radius.circular(9),
                                    ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: Text(
                                number,
                                textAlign: TextAlign.center,
                                style: textStyle,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Roof extends CustomPainter {
  const _Roof(this.fill, this.outline);
  final Color fill, outline;

  @override
  void paint(Canvas canvas, Size size) {
    final roof = Path()
      ..moveTo(.5, size.height - .5)
      ..lineTo(size.width / 2, .5)
      ..lineTo(size.width - .5, size.height - .5)
      ..close();
    canvas.drawPath(roof, Paint()..color = fill);
    canvas.drawPath(
      roof,
      Paint()
        ..color = outline
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(_Roof oldDelegate) =>
      fill != oldDelegate.fill || outline != oldDelegate.outline;
}
