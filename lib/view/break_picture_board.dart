import 'package:flutter/material.dart';

import '../model/break_game.dart';
import '../model/break_game_text.dart';

class BreakPictureBoard extends StatelessWidget {
  const BreakPictureBoard({
    super.key,
    required this.picture,
    required this.foundCell,
    required this.onCellPressed,
  });

  final BreakPicture picture;
  final bool Function(int) foundCell;
  final ValueChanged<int> onCellPressed;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final first = _panel(context, interactive: false);
      final second = _panel(context, interactive: true);
      if (constraints.maxWidth >= 520) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Expanded(child: first),
            Expanded(child: second),
          ],
        );
      }
      return Column(spacing: 12, children: [first, second]);
    },
  );

  Widget _panel(BuildContext context, {required bool interactive}) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 4,
          children: [
            Semantics(
              header: true,
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Text(BreakGameText.pictureTitle(interactive)),
              ),
            ),
            for (
              var start = 0;
              start < picture.cells.length;
              start += picture.columns
            )
              Row(
                spacing: 4,
                children: [
                  for (var column = 0; column < picture.columns; column++)
                    Expanded(
                      child: _cell(context, start + column, interactive),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _cell(BuildContext context, int index, bool interactive) {
    final cell = picture.cells[index];
    final item = interactive ? cell.second : cell.first;
    final selected = interactive && foundCell(index);
    final colors = Theme.of(context).colorScheme;
    final label = BreakGameText.cellLabel(
      index ~/ picture.columns + 1,
      index % picture.columns + 1,
      item,
    );
    final icon = Icon(
      _icon(item),
      size: 28,
      color: selected ? colors.onSecondaryContainer : colors.onSurface,
    );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8),
    );
    final content = SizedBox(
      height: 56,
      child: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            icon,
            if (selected)
              PositionedDirectional(
                end: 0,
                bottom: 0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.secondaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check,
                    color: colors.onSecondaryContainer,
                    size: 16,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    final tile = Material(
      shape: shape,
      color: selected ? colors.secondaryContainer : colors.surface,
      child: interactive
          ? InkWell(
              customBorder: shape,
              onTap: () => onCellPressed(index),
              child: content,
            )
          : content,
    );
    return Semantics(
      key: ValueKey((interactive, index)),
      container: true,
      label: label,
      button: interactive,
      selected: interactive ? selected : null,
      child: tile,
    );
  }

  static IconData _icon(BreakPictureItem item) => switch (item) {
    BreakPictureItem.tree => Icons.park_outlined,
    BreakPictureItem.flower => Icons.local_florist_outlined,
    BreakPictureItem.bird => Icons.flutter_dash,
    BreakPictureItem.sunshine => Icons.wb_sunny_outlined,
    BreakPictureItem.cloud => Icons.cloud_outlined,
    BreakPictureItem.grass => Icons.grass,
    BreakPictureItem.leaf => Icons.eco_outlined,
    BreakPictureItem.bee => Icons.emoji_nature,
    BreakPictureItem.rain => Icons.water_drop_outlined,
    BreakPictureItem.basket => Icons.shopping_basket_outlined,
    BreakPictureItem.egg => Icons.egg_outlined,
    BreakPictureItem.cookie => Icons.cookie_outlined,
    BreakPictureItem.iceCream => Icons.icecream_outlined,
    BreakPictureItem.fridge => Icons.kitchen_outlined,
    BreakPictureItem.cake => Icons.cake_outlined,
    BreakPictureItem.pizza => Icons.local_pizza_outlined,
    BreakPictureItem.glass => Icons.local_drink_outlined,
    BreakPictureItem.cup => Icons.coffee_outlined,
  };
}
