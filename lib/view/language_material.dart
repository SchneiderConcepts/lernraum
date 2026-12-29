import 'learning_layout.dart';
import 'focus_steps.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controller/workshop_controller.dart';
import '../model/token_order.dart';
import 'workshop_strings.dart';
import 'read_aloud.dart';
import 'companion_text.dart';
import 'display_typography.dart';

import 'learning_text.dart';

class LanguageMaterial extends StatelessWidget {
  const LanguageMaterial({
    required this.controller,
    required this.readable,
    this.tileAudio = false,
    this.promptOnly = false,
    super.key,
  });

  final WorkshopController controller;
  final bool readable, tileAudio, promptOnly;

  Widget _tileStep(BuildContext context, Widget tiles) =>
      stepByStep(context) ? RevealAction(tiles, fromStart: true) : tiles;

  @override
  Widget build(BuildContext context) {
    final task = controller.languageTask;
    if (task == null) return const SizedBox.shrink();
    final selected = controller.tokens;
    final copyStyle = readable
        ? DisplayTypography.readable(context)
        : Theme.of(context).textTheme.bodyLarge;
    final labels = {for (final tile in task.tiles) tile.id: tile.label};
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: lessonAxis(context),
        children: [
          Semantics(
            header: true,
            child: LearningText.instruction(
              task.title,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          if (task.context case final passage?) ...[
            const SizedBox(height: 14),
            DecoratedBox(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: LearningText.instruction(
                        passage,
                        style: copyStyle,
                      ),
                    ),
                    if (task.activity != 'sounds')
                      ReadAloud(
                        passage,
                        compact: true,
                        onRead: controller.markListening,
                      ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 8),
          LearningText.instruction(
            task.prompt,
            style: copyStyle?.copyWith(fontWeight: FontWeight.w600),
          ),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ReadAloud(
                task.prompt,
                lesson: true,
                autoStart: controller.feedback == null,
                autoKey: controller.attempt,
              ),
              if (task.activity == 'sounds')
                ReadAloud(
                  [task.prompt, ...task.tiles.map((t) => t.label)].join('. '),
                  compact: true,
                  onRead: controller.markListening,
                ),
            ],
          ),
          if (!promptOnly) ...[
            if (!controller.solved) ...[
              const SizedBox(height: 12),
              _tileStep(
                context,
                Wrap(
                  alignment: wideLesson(context)
                      ? WrapAlignment.center
                      : WrapAlignment.start,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final tile in task.tiles)
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          LongPressDraggable<String>(
                            data: tile.id,
                            maxSimultaneousDrags:
                                controller.canEdit &&
                                    !selected.contains(tile.id)
                                ? 1
                                : 0,
                            feedback: Material(
                              child: Chip(
                                label: LearningText.instruction(tile.label),
                              ),
                            ),
                            child: Tooltip(
                              message: WorkshopStrings.addTile(tile.label),
                              child: OutlinedButton(
                                key: ValueKey('language-tile-${tile.id}'),
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(56, 56),
                                  backgroundColor: Theme.of(context)
                                      .colorScheme
                                      .secondaryContainer,
                                  foregroundColor: Theme.of(context)
                                      .colorScheme
                                      .onSecondaryContainer,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                onPressed:
                                    controller.canEdit &&
                                        !selected.contains(tile.id)
                                    ? () => controller.editTokens(
                                        TokenMove.add,
                                        tile.id,
                                      )
                                    : null,
                                child: LearningText.instruction(
                                  tile.label,
                                  style: readable
                                      ? copyStyle
                                      : Theme.of(context).textTheme.titleMedium,
                                ),
                              ),
                            ),
                          ),
                          if (tileAudio ||
                              task.activity == 'sounds' ||
                              task.activity == 'reading')
                            ReadAloud(
                              tile.label,
                              compact: true,
                              onRead: task.activity == 'reading'
                                  ? controller.markListening
                                  : null,
                            ),
                        ],
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            if (selected.isNotEmpty || !controller.solved)
              DragTarget<String>(
                onWillAcceptWithDetails: (details) =>
                    controller.canEdit &&
                    labels.containsKey(details.data) &&
                    !selected.contains(details.data),
                onAcceptWithDetails: (details) =>
                    controller.editTokens(TokenMove.add, details.data),
                builder: (context, pending, _) => Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: pending.isEmpty
                        ? Theme.of(context).colorScheme.surfaceContainerLow
                        : Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: lessonAxis(context),
                    children: [
                      if (task.activity == 'instructions' && !controller.solved)
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            selected.length >= task.requiredTiles
                                ? WorkshopStrings.stepCheck
                                : WorkshopStrings.orderedStep(
                                    selected.length + 1,
                                  ),
                          ),
                        )
                      else if (selected.isEmpty)
                        Text(WorkshopStrings.pickTile)
                      else
                        Text(WorkshopStrings.answerTiles),
                    ],
                  ),
                ),
              ),
            if (task.tiles.every((tile) => tile.label.length <= 4))
              Wrap(
                alignment: wideLesson(context)
                    ? WrapAlignment.center
                    : WrapAlignment.start,
                spacing: 4,
                runSpacing: 4,
                children: [
                  for (final (index, token) in selected.indexed)
                    InputChip(
                      key: ValueKey('language-order-$token'),
                      label: LearningText.instruction(
                        labels[token]!,
                        style: copyStyle,
                      ),
                      deleteButtonTooltipMessage: WorkshopStrings.removeTile(
                        labels[token]!,
                      ),
                      onDeleted: controller.canEdit
                          ? () => controller.editTokens(TokenMove.remove, token)
                          : null,
                      onPressed: !controller.canEdit || selected.length < 2
                          ? null
                          : () async {
                              final move = await showDialog<TokenMove>(
                                context: context,
                                builder: (ctx) => SimpleDialog(
                                  children: [
                                    if (index > 0)
                                      SimpleDialogOption(
                                        onPressed: () => Navigator.pop(
                                          ctx,
                                          TokenMove.earlier,
                                        ),
                                        child: Text(
                                          WorkshopStrings.previousTile(
                                            labels[token]!,
                                          ),
                                        ),
                                      ),
                                    if (index < selected.length - 1)
                                      SimpleDialogOption(
                                        onPressed: () =>
                                            Navigator.pop(ctx, TokenMove.later),
                                        child: Text(
                                          WorkshopStrings.nextTile(
                                            labels[token]!,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              );
                              if (context.mounted && move != null) {
                                controller.editTokens(move, token);
                              }
                            },
                    ),
                ],
              )
            else
              for (final (index, token) in selected.indexed)
                Padding(
                  key: ValueKey('language-order-$token'),
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      LearningText.instruction(
                        '${index + 1}. ${labels[token]}',
                        style: copyStyle,
                      ),
                      if (controller.canEdit) ...[
                        if (index > 0)
                          IconButton(
                            tooltip: WorkshopStrings.previousTile(
                              labels[token]!,
                            ),
                            onPressed: index > 0
                                ? () => controller.editTokens(
                                    TokenMove.earlier,
                                    token,
                                  )
                                : null,
                            icon: const Icon(Icons.arrow_upward),
                          ),
                        if (index < selected.length - 1)
                          IconButton(
                            tooltip: WorkshopStrings.nextTile(labels[token]!),
                            onPressed: index < selected.length - 1
                                ? () => controller.editTokens(
                                    TokenMove.later,
                                    token,
                                  )
                                : null,
                            icon: const Icon(Icons.arrow_downward),
                          ),
                        IconButton(
                          tooltip: WorkshopStrings.removeTile(labels[token]!),
                          onPressed: () =>
                              controller.editTokens(TokenMove.remove, token),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ],
                  ),
                ),
            if (task.activity == 'stories') ...[
              Text(CompanionText.writing),
              TextField(
                key: ValueKey('story-${task.id}'),
                minLines: 3,
                maxLines: 8,
                maxLength: 600,
                maxLengthEnforcement: MaxLengthEnforcement.enforced,
                enableIMEPersonalizedLearning: false,
                autocorrect: false,
                enableSuggestions: false,
                decoration: InputDecoration(labelText: CompanionText.story),
              ),
              ExpansionTile(
                title: Text(CompanionText.discuss),
                children: [Text(CompanionText.review)],
              ),
            ],
            if (controller.canEdit &&
                (controller.canUndo || selected.isNotEmpty))
              Wrap(
                alignment: wideLesson(context)
                    ? WrapAlignment.center
                    : WrapAlignment.start,
                spacing: 8,
                children: [
                  OutlinedButton(
                    onPressed: controller.canUndo ? controller.undo : null,
                    child: Text(WorkshopStrings.undo),
                  ),
                  if (selected.length > 1)
                    TextButton(
                      onPressed: selected.isNotEmpty
                          ? () => controller.editTokens(TokenMove.clear)
                          : null,
                      child: Text(WorkshopStrings.clearTiles),
                    ),
                ],
              ),
          ],
        ],
      ),
    );
  }
}
