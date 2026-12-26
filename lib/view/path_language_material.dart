import 'package:flutter/material.dart';

import '../model/path_language_text.dart';
import 'learning_text.dart';

/// Presents the route's source material without scoring or playing audio.
class PathLanguageMaterial extends StatelessWidget {
  const PathLanguageMaterial({
    required this.goalId,
    required this.routeIndex,
    super.key,
  });

  final String goalId;
  final int routeIndex;

  @override
  Widget build(BuildContext context) {
    final rows = PathLanguageText.forRoute(goalId, routeIndex);
    if (rows == null) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textStyle = theme.textTheme.titleLarge?.copyWith(
      color: colors.onSurface,
    );
    final border = MediaQuery.highContrastOf(context)
        ? colors.onSurface
        : colors.outline;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            for (final row in rows)
              _ReadingRow(row: row, border: border, textStyle: textStyle),
          ],
        ),
      ),
    );
  }
}

class _ReadingRow extends StatelessWidget {
  const _ReadingRow({
    required this.row,
    required this.border,
    required this.textStyle,
  });

  final LanguageMaterialRow row;
  final Color border;
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    final cue = row.cue;
    final heading = row.heading;
    final pieces = Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final piece in row.pieces)
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(color: border),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: LearningText.instruction(piece, style: textStyle),
            ),
          ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        if (heading != null || cue != null)
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (cue != null)
                ExcludeSemantics(
                  child: Icon(_icon(cue), size: 28, color: textStyle?.color),
                ),
              if (heading != null)
                Semantics(
                  header: true,
                  child: LearningText.instruction(
                    heading,
                    style: textStyle?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
            ],
          ),
        if (row.wholeWord case final word?)
          Semantics(
            container: true,
            excludeSemantics: true,
            attributedLabel: LearningText.instructionLabel(word),
            child: pieces,
          )
        else
          pieces,
      ],
    );
  }

  IconData _icon(LanguageCue cue) => switch (cue) {
    LanguageCue.arrow => Icons.arrow_forward_outlined,
    LanguageCue.audio => Icons.headphones_outlined,
    LanguageCue.bird => Icons.flutter_dash_outlined,
    LanguageCue.book => Icons.menu_book_outlined,
    LanguageCue.box => Icons.inventory_2_outlined,
    LanguageCue.bubble => Icons.bubble_chart_outlined,
    LanguageCue.chair => Icons.chair_alt_outlined,
    LanguageCue.clock => Icons.schedule_outlined,
    LanguageCue.draw => Icons.draw_outlined,
    LanguageCue.eye => Icons.visibility_outlined,
    LanguageCue.flower => Icons.local_florist_outlined,
    LanguageCue.food => Icons.restaurant_outlined,
    LanguageCue.hand => Icons.pan_tool_outlined,
    LanguageCue.letters => Icons.abc_outlined,
    LanguageCue.listen => Icons.hearing_outlined,
    LanguageCue.magnet => Icons.science_outlined,
    LanguageCue.moon => Icons.bedtime_outlined,
    LanguageCue.note => Icons.description_outlined,
    LanguageCue.pencil => Icons.edit_outlined,
    LanguageCue.people => Icons.groups_outlined,
    LanguageCue.person => Icons.person_outline,
    LanguageCue.pet => Icons.pets_outlined,
    LanguageCue.pin => Icons.place_outlined,
    LanguageCue.question => Icons.help_outline,
    LanguageCue.scissors => Icons.content_cut_outlined,
    LanguageCue.search => Icons.search_outlined,
    LanguageCue.speak => Icons.chat_bubble_outline,
    LanguageCue.table => Icons.table_restaurant_outlined,
    LanguageCue.train => Icons.train_outlined,
    LanguageCue.tree => Icons.park_outlined,
    LanguageCue.water => Icons.water_drop_outlined,
    LanguageCue.window => Icons.window_outlined,
  };
}
