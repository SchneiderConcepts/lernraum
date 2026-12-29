import 'focus_steps.dart';
import 'learning_layout.dart';

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../controller/workshop_controller.dart';
import '../model/number_board.dart';
import '../model/number_task.dart';
import 'counting_piece.dart';
import 'dienes_material.dart';
import 'workshop_strings.dart';
import '../model/messages.dart';

class NumberMaterial extends StatelessWidget {
  const NumberMaterial({required this.controller, super.key});

  final WorkshopController controller;

  @override
  Widget build(BuildContext context) {
    final board = controller.board;
    final maximum = controller.scope;
    final theme = Theme.of(context);
    final bundleReady =
        controller.canEditNumber &&
        !controller.automatic &&
        controller.representation == NumberRepresentation.boxes &&
        maximum >= NumberBoard.base &&
        board.countAt(0) >= NumberBoard.base;
    final hideTotal =
        controller.numberTask?.operation == NumberActivity.quantity &&
        controller.scored &&
        !controller.solved;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: lessonAxis(context),
        children: [
          if (!controller.scored)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Text(
                Messages.text(
                  controller.representation != NumberRepresentation.boxes ||
                          controller.automatic
                      ? 'Trail_more'
                      : maximum >= 10 && board.total < 10
                      ? 'Trail_free'
                      : board.counts.first >= 10
                      ? 'Trail_bundle'
                      : 'Trail_more',
                ),
                style: theme.textTheme.bodyLarge,
              ),
            ),
          if (!hideTotal)
            Semantics(
              liveRegion: true,
              child: Text(
                WorkshopStrings.boardTotal(board.total),
                key: const ValueKey('number-total'),
                style: theme.textTheme.titleLarge,
              ),
            ),
          if (controller.canEditNumber) ...[
            const SizedBox(height: 10),
            Wrap(
              alignment: wideLesson(context)
                  ? WrapAlignment.center
                  : WrapAlignment.start,
              spacing: 12,
              runSpacing: 10,
              children: [
                if (bundleReady)
                  OutlinedButton.icon(
                    icon: const Icon(Icons.add),
                    onPressed: board.total < maximum
                        ? () => controller.moveUnits(NumberMove.add)
                        : null,
                    label: Text(WorkshopStrings.add),
                  )
                else
                  FilledButton.icon(
                    icon: const Icon(Icons.add),
                    onPressed: board.total < maximum
                        ? () => controller.moveUnits(NumberMove.add)
                        : null,
                    label: Text(WorkshopStrings.add),
                  ),
                if (board.counts.first > 0)
                  OutlinedButton(
                    onPressed: () => controller.moveUnits(NumberMove.remove),
                    child: Text(WorkshopStrings.remove),
                  ),
                if (controller.canUndo)
                  OutlinedButton(
                    onPressed: controller.undo,
                    child: Text(WorkshopStrings.undo),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          switch (controller.representation) {
            NumberRepresentation.boxes => _Boxes(
              key: ValueKey((
                controller.scope,
                controller.mode,
                controller.numberTask?.id,
              )),
              controller: controller,
            ),
            NumberRepresentation.field => _DotField(
              total: board.total,
              maximum: maximum,
            ),
            NumberRepresentation.line => _NumberLine(
              total: board.total,
              maximum: maximum,
            ),
            NumberRepresentation.placeTable => _PlaceTable(
              board: board,
              maximum: maximum,
            ),
            NumberRepresentation.dienes => DienesMaterial(board: board),
            NumberRepresentation.symbolic => Text(
              '${board.total} = ${board.operands.isEmpty ? '0' : board.operands.join(' + ')}',
              key: const ValueKey('number-equation'),
              style: theme.textTheme.headlineSmall,
            ),
          },
        ],
      ),
    );
  }
}

class _TenPlaces extends StatelessWidget {
  const _TenPlaces(this.count);
  final int count;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: LayoutBuilder(
      builder: (context, box) {
        final edge = math.min(60.0, box.maxWidth / 5);
        final colors = Theme.of(context).colorScheme;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            children: [
              for (int row = 0; row < 2; row++)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (int i = row * 5; i < row * 5 + 5; i++)
                      SizedBox.square(
                        dimension: edge,
                        child: Container(
                          margin: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: colors.surface,
                            border: Border.all(color: colors.outlineVariant),
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: i < count
                              ? Center(
                                  child: CountingPiece(
                                    key: ValueKey('number-piece-0-$i'),
                                    level: 0,
                                    width: edge * .72,
                                  ),
                                )
                              : null,
                        ),
                      ),
                  ],
                ),
            ],
          ),
        );
      },
    ),
  );
}

typedef _GroupingDrag = ({int level, NumberMove move});

class _Boxes extends StatefulWidget {
  const _Boxes({required this.controller, super.key});

  final WorkshopController controller;

  @override
  State<_Boxes> createState() => _BoxesState();
}

class _BoxesState extends State<_Boxes> {
  WorkshopController get controller => widget.controller;
  ({_GroupingDrag drag, NumberBoard result})? _exchange;

  void _move(_GroupingDrag drag) {
    final before = controller.board;
    controller.moveUnits(drag.move, level: drag.level);
    final after = controller.board;
    if (!identical(before, after)) {
      setState(() => _exchange = (drag: drag, result: after));
    }
  }

  bool _canDrop(_GroupingDrag drag, int level) {
    final board = controller.board;
    return controller.canEditNumber &&
        switch (drag.move) {
          NumberMove.bundle =>
            drag.level + 1 == level &&
                board.countAt(drag.level) >= NumberBoard.base,
          NumberMove.unbundle =>
            drag.level - 1 == level && board.countAt(drag.level) > 0,
          _ => false,
        };
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final board = controller.board;
    final canEdit = controller.canEditNumber;
    final latest = _exchange;
    final exchange = identical(latest?.result, board) ? latest?.drag : null;
    final destination = exchange == null
        ? null
        : exchange.level + (exchange.move == NumberMove.bundle ? 1 : -1);
    return Column(
      children: [
        if (canEdit &&
            !controller.automatic &&
            controller.scope >= NumberBoard.base &&
            board.countAt(0) >= NumberBoard.base)
          RevealAction(
            FilledButton.icon(
              icon: const Icon(Icons.inventory_2_outlined),
              onPressed: () => _move((level: 0, move: NumberMove.bundle)),
              label: Text(WorkshopStrings.bundle[0]),
            ),
          ),
        if (canEdit &&
            (board.total >= 10 || exchange != null || controller.scored) &&
            (controller.scored || board.countAt(0) < NumberBoard.base)) ...[
          _ExchangeGuide(exchange: exchange),
          const SizedBox(height: 12),
          Text(WorkshopStrings.numberDrag, textAlign: TextAlign.center),
          const SizedBox(height: 12),
        ],
        for (final (level, weight) in NumberBoard.weights.indexed)
          if (weight <= controller.scope &&
              (controller.scored ||
                  controller.automatic ||
                  level == 0 ||
                  board.total >= weight))
            DragTarget<_GroupingDrag>(
              key: ValueKey('number-drop-$level'),
              onWillAcceptWithDetails: (details) =>
                  _canDrop(details.data, level),
              onAcceptWithDetails: (details) {
                if (_canDrop(details.data, level)) {
                  _move(details.data);
                }
              },
              builder: (context, candidates, _) => AnimatedContainer(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 150),
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: candidates.isEmpty
                      ? colors.surfaceContainerLow
                      : colors.primaryContainer,
                  border: Border.all(
                    color: candidates.isNotEmpty || destination == level
                        ? colors.primary
                        : colors.outlineVariant,
                    width: 1.5,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: lessonAxis(context),
                  children: [
                    Text(
                      WorkshopStrings.materialCount(
                        level,
                        board.countAt(level),
                      ),
                      key: ValueKey('number-box-$level'),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    if (level == 0 &&
                        !controller.scored &&
                        !controller.automatic &&
                        controller.scope >= 10 &&
                        board.total <= 10)
                      _TenPlaces(board.countAt(0))
                    else if (board.countAt(level) > 0)
                      _pieces(board.countAt(level), level),
                    if (canEdit) _controls(level, board.countAt(level)),
                  ],
                ),
              ),
            ),
      ],
    );
  }

  Widget _pieces(int count, int level) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final preferred = switch (level) {
            0 => 38.0,
            1 => 156.0,
            _ => 192.0,
          };
          final scale = (constraints.maxWidth / 520).clamp(.65, 1.0);
          final width = math.min(preferred * scale, constraints.maxWidth);
          return SizedBox(
            width: double.infinity,
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (var index = 0; index < math.min(count, 20); index++)
                  CountingPiece(
                    key: ValueKey('number-piece-$level-$index'),
                    level: level,
                    width: width,
                  ),
                if (count > 20) Text(WorkshopStrings.morePieces(count - 20)),
              ],
            ),
          );
        },
      ),
    ),
  );

  Widget _controls(int level, int count) {
    final canBundle =
        level + 1 < NumberBoard.weights.length &&
        NumberBoard.weights[level + 1] <= controller.scope;
    return Wrap(
      spacing: 12,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (canBundle && count >= NumberBoard.base) ...[
          if (level != 0 || controller.automatic)
            TextButton(
              onPressed: () => _move((level: level, move: NumberMove.bundle)),
              child: Text(WorkshopStrings.bundle[level]),
            ),
          _handle(
            level,
            NumberMove.bundle,
            WorkshopStrings.materialCount(level, NumberBoard.base),
          ),
        ],
        if (level > 0 && count > 0) ...[
          TextButton(
            onPressed: () => _move((level: level, move: NumberMove.unbundle)),
            child: Text(WorkshopStrings.unbundle[level]),
          ),
          _handle(
            level,
            NumberMove.unbundle,
            WorkshopStrings.materialCount(level, 1),
          ),
        ],
      ],
    );
  }

  Widget _handle(int level, NumberMove move, String label) => ExcludeSemantics(
    child: Draggable<_GroupingDrag>(
      key: ValueKey('number-drag-${move.name}-$level'),
      data: (level: level, move: move),
      maxSimultaneousDrags: 1,
      feedback: Material(
        color: Colors.transparent,
        child: CountingPiece(
          level: level,
          loose: move == NumberMove.bundle,
          width: 108,
        ),
      ),
      childWhenDragging: Opacity(opacity: .4, child: Chip(label: Text(label))),
      child: Chip(label: Text(label), avatar: const Icon(Icons.drag_indicator)),
    ),
  );
}

class _ExchangeGuide extends StatelessWidget {
  const _ExchangeGuide({required this.exchange});

  final _GroupingDrag? exchange;

  @override
  Widget build(BuildContext context) {
    final opening = exchange?.move == NumberMove.unbundle;
    final tier = (exchange?.level ?? 0) + (opening ? 0 : 1);
    final caption = WorkshopStrings.numberExchange(tier, opening: opening);
    return Semantics(
      liveRegion: exchange != null,
      container: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 476),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: AnimatedSwitcher(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 220),
              child: Column(
                key: ValueKey((tier, opening, exchange != null)),
                children: [
                  Text(caption, textAlign: TextAlign.center),
                  const SizedBox(height: 4),
                  ExcludeSemantics(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final stacked = constraints.maxWidth < 100;
                        final arrowWidth = constraints.maxWidth < 290
                            ? 36.0
                            : 48.0;
                        final width = math.min(
                          202.0,
                          stacked
                              ? constraints.maxWidth
                              : (constraints.maxWidth - arrowWidth) / 2,
                        );
                        return Flex(
                          direction: stacked ? Axis.vertical : Axis.horizontal,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CountingPiece(
                              level: opening ? tier : tier - 1,
                              loose: !opening,
                              width: width,
                            ),
                            SizedBox(
                              width: arrowWidth,
                              child: Icon(
                                stacked
                                    ? Icons.arrow_downward_rounded
                                    : Icons.arrow_forward_rounded,
                                size: arrowWidth * .6,
                              ),
                            ),
                            CountingPiece(
                              level: opening ? tier - 1 : tier,
                              loose: opening,
                              width: width,
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DotField extends StatelessWidget {
  const _DotField({required this.total, required this.maximum});

  final int total;
  final int maximum;

  @override
  Widget build(BuildContext context) {
    final capacity = math.min(maximum, 100);
    final groups = total > capacity ? total ~/ capacity : 0;
    final visible = total - groups * capacity;
    final perRow = NumberBoard.fieldColumns(capacity);
    final colors = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final split = perRow == 10
            ? math.min(7.0, constraints.maxWidth * .03)
            : 0.0;
        final cell = (constraints.maxWidth - split) / perRow;
        final gap = math.min(2.0, cell * .14);
        final size = math.min(23.0, cell - 2 * gap);
        return Column(
          key: const ValueKey('number-field'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(WorkshopStrings.fieldTitle(capacity)),
            if (groups > 0) Text(WorkshopStrings.completedFields(groups)),
            for (var row = 0; row * perRow < capacity; row++)
              Semantics(
                label: WorkshopStrings.fieldRow(
                  row + 1,
                  List.generate(
                    perRow,
                    (column) => row * perRow + column < visible
                        ? WorkshopStrings.point
                        : WorkshopStrings.emptyPoint,
                  ).join(', '),
                ),
                child: Row(
                  children: [
                    for (var column = 0; column < perRow; column++)
                      Container(
                        width: size,
                        height: size,
                        margin: EdgeInsets.fromLTRB(
                          column == 5 ? gap + split : gap,
                          gap,
                          gap,
                          gap,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(color: colors.outline),
                          borderRadius: BorderRadius.circular(3),
                        ),
                        padding: EdgeInsets.all(size * .2),
                        child: row * perRow + column < visible
                            ? DecoratedBox(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: colors.primary,
                                ),
                              )
                            : null,
                      ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class _NumberLine extends StatelessWidget {
  const _NumberLine({required this.total, required this.maximum});

  final int total;
  final int maximum;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      key: const ValueKey('number-line'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Column(
            children: [
              CustomPaint(
                size: const Size(double.infinity, 28),
                painter: _LinePainter(
                  total / maximum,
                  colors.primary,
                  colors.outline,
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('0'),
                  Text('${maximum ~/ 2}'),
                  Text('$maximum'),
                ],
              ),
            ],
          ),
        ),
        Text(WorkshopStrings.linePosition(total)),
      ],
    );
  }
}

class _LinePainter extends CustomPainter {
  const _LinePainter(this.fraction, this.mark, this.line);

  final double fraction;
  final Color mark;
  final Color line;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final width = math.max(0.0, size.width - 12);
    final paint = Paint()
      ..color = line
      ..strokeWidth = 2;
    canvas.drawLine(Offset(6, y), Offset(6 + width, y), paint);
    for (final position in [6.0, 6 + width / 2, 6 + width]) {
      canvas.drawLine(Offset(position, y - 5), Offset(position, y + 5), paint);
    }
    canvas.drawCircle(
      Offset(6 + width * fraction, y),
      5,
      Paint()..color = mark,
    );
  }

  @override
  bool shouldRepaint(_LinePainter other) =>
      other.fraction != fraction || other.mark != mark || other.line != line;
}

class _PlaceTable extends StatelessWidget {
  const _PlaceTable({required this.board, required this.maximum});

  final NumberBoard board;
  final int maximum;

  @override
  Widget build(BuildContext context) {
    final weights = NumberBoard.weights;
    final canonical = NumberBoard.canonical(board.total);
    return Table(
      key: const ValueKey('number-place-table'),
      columnWidths: const {
        0: FlexColumnWidth(2),
        1: FlexColumnWidth(),
        2: FlexColumnWidth(),
      },
      children: [
        TableRow(
          children: [
            Text(WorkshopStrings.place),
            Text(WorkshopStrings.digit),
            Text(WorkshopStrings.value),
          ],
        ),
        for (var level = weights.length - 1; level >= 0; level--)
          if (weights[level] <= maximum)
            TableRow(
              children: [
                Text(WorkshopStrings.places[level]),
                Text('${canonical.countAt(level)}'),
                Text('${canonical.countAt(level) * weights[level]}'),
              ],
            ),
      ],
    );
  }
}
