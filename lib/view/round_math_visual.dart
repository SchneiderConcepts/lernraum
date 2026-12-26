import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../model/round_task.dart';
import '../model/round_visual_plan.dart';
import 'round_strings.dart';

class RoundMathVisual extends StatelessWidget {
  const RoundMathVisual({required this.task, super.key});
  final MathRoundTask task;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.secondaryContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: _material(context),
        ),
      ),
    );
  }

  Widget _material(BuildContext context) {
    return switch (task.operation) {
      ArithmeticOperation.addition || ArithmeticOperation.subtraction
          when task.grade <= 2 =>
        _counters(context),
      ArithmeticOperation.addition ||
      ArithmeticOperation.subtraction => _jumpDiagram(context),
      ArithmeticOperation.multiplication
          when task.first <= 10 && task.second <= 12 =>
        _groups(
          context,
          count: task.first,
          dots: task.second,
          description: RoundStrings.multiplicationHelp(task.first, task.second),
        ),
      ArithmeticOperation.division
          when task.first <= 100 && task.second <= 10 =>
        _groups(
          context,
          count: task.second,
          dots: 0,
          description: RoundStrings.divisionHelp(task.first, task.second),
          pile: task.first,
        ),
      ArithmeticOperation.multiplication ||
      ArithmeticOperation.division => _groupDiagram(context),
    };
  }

  Widget _counters(BuildContext context) {
    final subtract = task.operation == ArithmeticOperation.subtraction;
    final useTens = task.grade == 2;
    final breakRegroup = subtract && task.second % 10 > task.first % 10;
    if (useTens && breakRegroup) return _jumpDiagram(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(RoundStrings.operandGroup(RoundStrings.start, task.first)),
        _marks(context, task.first, subtract ? task.second : 0, useTens),
        if (!subtract) ...[
          const SizedBox(height: 8),
          Text(RoundStrings.operandGroup(RoundStrings.add, task.second)),
          _marks(context, task.second, 0, useTens),
        ],
        const SizedBox(height: 8),
        Text(subtract ? RoundStrings.subtraction : RoundStrings.addition),
      ],
    );
  }

  Widget _marks(BuildContext context, int amount, int remove, bool useTens) {
    if (!useTens) {
      return _symbols(
        context,
        amount,
        remove,
        label: RoundStrings.dotsSemantics(amount, remove),
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final tens in [true, false])
          if ((tens ? amount ~/ 10 : amount % 10) > 0) ...[
            const SizedBox(height: 8),
            Text(tens ? RoundStrings.tenStrip : RoundStrings.oneCircle),
            const SizedBox(height: 4),
            _placeRow(context, amount, remove, tens: tens),
          ],
      ],
    );
  }

  Widget _placeRow(
    BuildContext context,
    int amount,
    int remove, {
    required bool tens,
  }) {
    final count = tens ? amount ~/ 10 : amount % 10;
    final removed = tens ? remove ~/ 10 : remove % 10;
    return _symbols(
      context,
      count,
      removed,
      label: RoundStrings.blocksSemantics(
        count,
        tens ? RoundStrings.tens : RoundStrings.ones,
        removed,
      ),
      strips: tens,
    );
  }

  Widget _symbols(
    BuildContext context,
    int quantity,
    int removed, {
    required String label,
    bool strips = false,
  }) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: Wrap(
          spacing: strips ? 10 : 4,
          runSpacing: 6,
          children: [
            for (var index = 0; index < quantity; index++)
              _mark(
                colors,
                strip: strips,
                crossed: index >= quantity - removed,
              ),
          ],
        ),
      ),
    );
  }

  Widget _mark(
    ColorScheme colors, {
    required bool strip,
    required bool crossed,
  }) {
    final edge = crossed ? colors.onSurface : colors.primary;
    return Container(
      width: strip ? 122 : 16,
      height: 16,
      decoration: BoxDecoration(
        shape: strip ? BoxShape.rectangle : BoxShape.circle,
        color: crossed ? colors.surface : colors.primary,
        border: Border.all(color: edge),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (strip)
            Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < 10; i++)
                  Expanded(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        border: i == 0
                            ? null
                            : Border(
                                left: BorderSide(
                                  width: i == 5 ? 2 : 1,
                                  color: crossed
                                      ? colors.outline
                                      : colors.onPrimary,
                                ),
                              ),
                      ),
                    ),
                  ),
              ],
            ),
          if (crossed && strip) Container(height: 3, color: colors.onSurface),
          if (crossed)
            ColoredBox(
              color: strip ? colors.surface : Colors.transparent,
              child: Icon(Icons.close, size: 14, color: colors.onSurface),
            ),
        ],
      ),
    );
  }

  Widget _jumpDiagram(BuildContext context) {
    final steps = roundAdditiveJumps(task);
    final subtract = task.operation == ArithmeticOperation.subtraction;
    return Column(
      key: const ValueKey('round-visual-jumps'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(RoundStrings.jumps),
        for (final (index, step) in steps.indexed)
          Semantics(
            key: ValueKey('round-visual-jump-$index'),
            label: RoundStrings.jumpLabel(
              step.from,
              task.operation.symbol,
              step.delta.abs(),
              step.to,
            ),
            child: ExcludeSemantics(
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _chip(context, subtract ? step.to : step.from),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('${task.operation.symbol} ${step.delta.abs()}'),
                        Icon(subtract ? Icons.west : Icons.east),
                      ],
                    ),
                    _chip(context, subtract ? step.from : step.to),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _groupDiagram(BuildContext context) {
    final sharing = task.operation == ArithmeticOperation.division;
    final parts = roundGroupingParts(task);
    return Column(
      key: const ValueKey('round-visual-groups'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          sharing
              ? RoundStrings.splittingShare(task.second)
              : RoundStrings.splittingTimes(task.second),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final (index, part) in parts.indexed)
              Semantics(
                key: ValueKey('round-visual-group-$index'),
                label: RoundStrings.groupLabel(
                  part,
                  task.operation.symbol,
                  task.second,
                ),
                child: ExcludeSemantics(
                  child: Card.outlined(
                    color: Theme.of(context).colorScheme.surface,
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Wrap(
                        spacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _chip(context, part),
                          Text(task.operation.symbol),
                          _chip(context, task.second),
                          const Text('='),
                          _chip(context, null),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _chip(BuildContext context, int? value) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: value == null
            ? theme.colorScheme.surface
            : theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Text(
          value?.toString() ?? RoundStrings.unknown,
          style: theme.textTheme.titleSmall,
        ),
      ),
    );
  }

  Widget _groups(
    BuildContext context, {
    required int count,
    required int dots,
    required String description,
    int pile = 0,
  }) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(description),
        if (pile > 0) ...[
          const SizedBox(height: 8),
          _symbols(
            context,
            pile,
            0,
            label: RoundStrings.dotsSemantics(pile, 0),
          ),
        ],
        ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var group = 0; group < count; group++)
                  Container(
                    constraints: const BoxConstraints(
                      minWidth: 26,
                      minHeight: 26,
                      maxWidth: 112,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: colors.outline),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.all(5),
                    child: Wrap(
                      spacing: 2,
                      children: [
                        for (var dot = 0; dot < math.min(dots, 12); dot++)
                          Icon(Icons.circle, size: 7, color: colors.primary),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
