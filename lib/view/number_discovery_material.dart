import 'focus_steps.dart';
import 'learning_layout.dart';

import 'package:flutter/material.dart';

import '../controller/number_discovery_controller.dart';
import '../model/number_discovery.dart';
import '../model/number_discovery_text.dart';
import '../model/number_task.dart';
import 'number_discovery_controls.dart';
import 'number_house.dart';
import 'workshop_strings.dart';

typedef _Text = NumberDiscoveryText;

class DiscoveryTable extends StatelessWidget {
  const DiscoveryTable(this.controller, {super.key});

  final NumberDiscoveryController controller;

  @override
  Widget build(BuildContext context) {
    final selected = controller.tableNumber;
    final colors = Theme.of(context).colorScheme;
    final neighbors = NumberDiscovery.neighborTens(selected);
    final width = MediaQuery.textScalerOf(context).scale(52).clamp(52.0, 100.0);
    return Column(
      crossAxisAlignment: lessonAxis(context),
      spacing: 12,
      children: [
        Text(_Text.text('tablePrompt')),
        DiscoveryNumberEntry(
          key: ValueKey(('table-number', selected)),
          label: _Text.text('tableNumber'),
          action: _Text.text('showNumber'),
          minimum: 1,
          maximum: NumberDiscovery.tableMaximum,
          initial: selected,
          onSubmit: controller.chooseTableNumber,
        ),
        Semantics(
          liveRegion: true,
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 4,
            children: [
              Text(_Text.text('chosen', values: {'number': selected})),
              Text(
                _Text.text('beforeTen', values: {'number': neighbors.previous}),
              ),
              Text(_Text.text('afterTen', values: {'number': neighbors.next})),
            ],
          ),
        ),
        LayoutBuilder(
          builder: (context, constraints) => Column(
            crossAxisAlignment: lessonAxis(context),
            spacing: 8,
            children: [
              if (constraints.maxWidth < 10 * width)
                Text(_Text.text('tableScroll')),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Table(
                  defaultColumnWidth: FixedColumnWidth(width),
                  border: TableBorder.all(color: colors.outlineVariant),
                  children: [
                    for (var row = 0; row < 10; row++)
                      TableRow(
                        children: [
                          for (var column = 1; column <= 10; column++)
                            _tableCell(context, row * 10 + column),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: [
            TextButton(
              onPressed: () {
                controller.chooseTableNumber(selected);
                controller.open(NumberStation.line);
              },
              child: Text(_Text.text('findSelected')),
            ),
            TextButton(
              onPressed: () {
                controller.chooseTableNumber(selected);
                controller.open(NumberStation.neighbors);
              },
              child: Text(_Text.text('neighborsSelected')),
            ),
          ],
        ),
      ],
    );
  }

  Widget _tableCell(BuildContext context, int number) {
    final colors = Theme.of(context).colorScheme;
    final active = number == controller.tableNumber;
    return Semantics(
      key: ValueKey(('table-cell', number)),
      selected: active,
      button: true,
      child: Material(
        color: active ? colors.primaryContainer : colors.surface,
        child: InkWell(
          onTap: () => controller.chooseTableNumber(number),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Center(
              child: Text(
                '$number',
                style: TextStyle(
                  color: active ? colors.onPrimaryContainer : colors.onSurface,
                  decoration: active ? TextDecoration.underline : null,
                  fontWeight: active ? FontWeight.bold : null,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class DiscoveryLine extends StatelessWidget {
  const DiscoveryLine(this.controller, {super.key});

  final NumberDiscoveryController controller;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final result = controller.result;
    return Column(
      crossAxisAlignment: lessonAxis(context),
      spacing: 12,
      children: [
        Text(
          _Text.text('linePrompt', values: {'number': controller.lineTarget}),
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            final labelWidth = MediaQuery.textScalerOf(context).scale(30);
            final edge = (labelWidth / 2).clamp(20.0, double.infinity);
            final width = constraints.maxWidth - 2 * edge;
            final labelStep = width >= 10 * labelWidth ? 10 : 50;
            return Column(
              children: [
                Stack(
                  children: [
                    Positioned.fill(
                      child: IgnorePointer(
                        child: CustomPaint(
                          painter: _LineMarks(colors.outline, edge),
                        ),
                      ),
                    ),
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: colors.outline,
                        inactiveTrackColor: colors.outline,
                        showValueIndicator: ShowValueIndicator.never,
                        trackShape: const RectangularSliderTrackShape(),
                        tickMarkShape: SliderTickMarkShape.noTickMark,
                        trackHeight: 2,
                      ),
                      child: Slider(
                        key: const ValueKey('discovery-number-line'),
                        value: controller.linePosition.toDouble(),
                        max: NumberDiscovery.tableMaximum.toDouble(),
                        divisions: NumberDiscovery.tableMaximum,
                        padding: EdgeInsets.symmetric(
                          horizontal: edge,
                          vertical: 16,
                        ),
                        semanticFormatterCallback: (value) =>
                            WorkshopStrings.linePosition(value.round()),
                        onChanged: controller.setLinePosition,
                      ),
                    ),
                  ],
                ),
                SizedBox(
                  height: MediaQuery.textScalerOf(context).scale(26),
                  child: Stack(
                    children: [
                      for (var value = 0; value <= 100; value += labelStep)
                        Positioned(
                          left: edge + width * value / 100 - labelWidth / 2,
                          width: labelWidth,
                          child: Text('$value', textAlign: TextAlign.center),
                        ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final (label, delta, icon) in [
              ('stepLeft', -1, Icons.remove),
              ('stepRight', 1, Icons.add),
            ])
              OutlinedButton.icon(
                onPressed:
                    (controller.linePosition + delta).clamp(0, 100) ==
                        controller.linePosition
                    ? null
                    : () => controller.setLinePosition(
                        (controller.linePosition + delta).toDouble(),
                      ),
                icon: Icon(icon),
                label: Text(_Text.text(label)),
              ),
          ],
        ),
        if (result != null)
          DiscoveryFeedback(
            result,
            prefix:
                '${WorkshopStrings.linePosition(controller.linePosition)}. ',
          ),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            if (result != DiscoveryResult.match)
              FilledButton(
                onPressed: () => controller.check(controller.linePosition),
                child: Text(_Text.text('check')),
              ),
            if (result == DiscoveryResult.match)
              FilledButton(
                onPressed: controller.nextLine,
                child: Text(_Text.text('another')),
              ),
            if (result != null)
              TextButton(
                onPressed: controller.continueToNeighbors,
                child: Text(_Text.text('neighborsSelected')),
              ),
          ],
        ),
      ],
    );
  }
}

class _LineMarks extends CustomPainter {
  const _LineMarks(this.color, this.edge);

  final Color color;
  final double edge;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final center = size.height / 2;
    for (var value = 0; value <= 100; value += 5) {
      final x = edge + (size.width - 2 * edge) * value / 100;
      final height = value % 10 == 0 ? 9.0 : 5.0;
      canvas.drawLine(
        Offset(x, center - height),
        Offset(x, center + height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_LineMarks oldDelegate) =>
      color != oldDelegate.color || edge != oldDelegate.edge;
}

class DiscoveryNeighbors extends StatelessWidget {
  const DiscoveryNeighbors(this.controller, {super.key});

  final NumberDiscoveryController controller;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: lessonAxis(context),
    spacing: 12,
    children: [
      Text(
        _Text.text(
          'neighborsPrompt',
          values: {'number': controller.neighborTarget},
        ),
      ),
      for (final (label, previous, result) in [
        ('previous', true, controller.previousResult),
        ('next', false, controller.nextResult),
      ])
        if (previous ||
            !stepByStep(context) ||
            controller.previousResult != null ||
            result != null) ...[
          DiscoveryNumberEntry(
            key: ValueKey((label, controller.neighborTarget)),
            onEdit: () => controller.clearResult(previous: previous),
            label: _Text.text(label),
            action: _Text.text('check'),
            maximum: 110,
            onSubmit: (value) =>
                controller.checkNeighbor(value, previous: previous),
          ),
          DiscoveryFeedback(result),
        ],
      TextButton(
        onPressed: controller.nextNeighbor,
        child: Text(_Text.text('another')),
      ),
    ],
  );
}

class DiscoveryHouse extends StatelessWidget {
  const DiscoveryHouse(this.controller, {super.key});

  final NumberDiscoveryController controller;

  @override
  Widget build(BuildContext context) {
    final total = controller.houseTotal;
    final part = controller.housePart;
    final page = controller.pairPage;
    return Column(
      crossAxisAlignment: lessonAxis(context),
      spacing: 12,
      children: [
        Text(_Text.text('housePrompt')),
        DiscoveryNumberEntry(
          key: ValueKey(('house-total', total)),
          label: _Text.text('roof'),
          action: _Text.text('showNumber'),
          maximum: controller.houseMaximum,
          initial: total,
          onSubmit: controller.chooseHouseTotal,
        ),
        NumberHouse(
          task: NumberTask(
            id: 'discovery-house',
            competency: 'number.decomposition',
            operation: NumberActivity.decomposition,
            range: controller.houseMaximum,
            value: total,
            part: part,
          ),
          solved: true,
        ),
        Semantics(
          liveRegion: true,
          child: Text(
            _Text.text('pairs', values: {'total': total, 'count': total + 1}),
          ),
        ),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final pair in NumberDiscovery.pairPage(total, page))
              ChoiceChip(
                label: Text('${pair.first} + ${pair.second}'),
                selected: pair.first == part,
                onSelected: (_) => controller.chooseHousePart(pair.first),
                materialTapTargetSize: MaterialTapTargetSize.padded,
              ),
          ],
        ),
        if (total >= NumberDiscovery.pairPageSize)
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton(
                onPressed: page == 0 ? null : () => controller.movePairPage(-1),
                child: Text(_Text.text('previousPairs')),
              ),
              OutlinedButton(
                onPressed: controller.hasNextPairPage
                    ? () => controller.movePairPage(1)
                    : null,
                child: Text(_Text.text('nextPairs')),
              ),
            ],
          ),
        if (total >= NumberDiscovery.pairPageSize)
          DiscoveryNumberEntry(
            key: ValueKey(('house-part', total, part)),
            label: _Text.text('firstPart'),
            action: _Text.text('showPair'),
            maximum: total,
            initial: part,
            onSubmit: controller.chooseHousePart,
          ),
      ],
    );
  }
}
