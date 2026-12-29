import 'package:flutter/material.dart';

import '../controller/discovery_controller.dart';
import '../model/discovery_tasks.dart';
import '../model/messages.dart';
import 'learning_text.dart';
import 'read_aloud.dart';

class DiscoveryInputs extends StatelessWidget {
  const DiscoveryInputs(this.c, {this.compact = false, super.key});
  final bool compact;
  final DiscoveryController c;
  @override
  Widget build(BuildContext context) {
    final format = c.task.format;
    if (format == DiscoveryFormat.number) {
      return Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: _number(context),
        ),
      );
    }
    final multiple = format != DiscoveryFormat.pair;
    final retryLabel = compact && !multiple && c.phase == DiscoveryPhase.retry;
    final english = multiple && c.task.english != null;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Column(
      spacing: compact ? 3 : 6,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Semantics(
                liveRegion: true,
                child: Text(
                  retryLabel
                      ? Messages.text('Explore_retry')
                      : Messages.text(
                          'Explore_progress',
                          values: {
                            'n': c.picked.length,
                            'total': c.task.solution.length,
                          },
                        ),
                  style: theme.textTheme.labelLarge,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            if (!retryLabel) _undo(),
            FilledButton(
              onPressed: c.selectionComplete ? c.checkSelection : null,
              child: Text(Messages.text('Explore_check')),
            ),
          ],
        ),
        for (final choice in c.choices)
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  key: ValueKey(('choice', choice)),
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.surfaceContainerLow,
                    foregroundColor: colors.onSurface,
                    disabledBackgroundColor: c.picked.contains(choice)
                        ? colors.secondaryContainer
                        : colors.surfaceContainerLow,
                    disabledForegroundColor: c.picked.contains(choice)
                        ? colors.onSecondaryContainer
                        : colors.onSurfaceVariant,
                    side: c.picked.contains(choice)
                        ? BorderSide(color: colors.primary, width: 2)
                        : MediaQuery.highContrastOf(context)
                        ? BorderSide(color: colors.outline, width: 2)
                        : null,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    minimumSize: Size(48, compact ? 48 : 56),
                    padding: EdgeInsets.symmetric(
                      horizontal: compact ? 6 : 12,
                      vertical: compact ? 2 : 8,
                    ),
                  ),
                  onPressed:
                      (multiple && c.selectionComplete) ||
                          c.picked.contains(choice)
                      ? null
                      : () => c.choose(choice),
                  child: Row(
                    spacing: compact ? 6 : 12,
                    children: [
                      if (!compact || multiple)
                        if (c.picked.contains(choice) && !multiple)
                          const Icon(Icons.radio_button_checked, size: 22)
                        else if (c.picked.contains(choice))
                          SizedBox(
                            width: 22,
                            child: Text(
                              '${c.picked.indexOf(choice) + 1}',
                              textAlign: TextAlign.center,
                            ),
                          )
                        else
                          Icon(
                            multiple
                                ? Icons.add_circle_outline
                                : Icons.radio_button_unchecked,
                            size: 22,
                          ),
                      Expanded(
                        child: LearningText(
                          choice,
                          style:
                              (compact
                                      ? theme.textTheme.labelLarge?.copyWith(
                                          height: 1.2,
                                        )
                                      : theme.textTheme.bodyLarge)
                                  ?.copyWith(
                                    color: c.picked.contains(choice)
                                        ? colors.onSecondaryContainer
                                        : colors.onSurface,
                                  ),
                          locale: english ? 'en_GB' : 'de_AT',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              ReadAloud(
                choice,
                english: english,
                compact: true,
                key: ValueKey((english, choice)),
              ),
            ],
          ),
      ],
    );
  }

  Widget _undo() => IconButton(
    onPressed: c.picked.isEmpty ? null : c.undo,
    icon: const Icon(Icons.backspace_outlined),
    tooltip: Messages.text('Explore_undo'),
  );
  Widget _number(BuildContext context) => Column(
    spacing: compact ? 4 : 10,
    children: [
      Row(
        children: [
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: InputDecorator(
                isEmpty: c.picked.isEmpty,
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  labelText: Messages.text('Explore_number'),
                  border: const OutlineInputBorder(),
                ),
                child: Text(
                  c.picked.join(),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ),
          ),
          _undo(),
          FilledButton(
            onPressed: c.picked.isEmpty ? null : c.checkNumber,
            child: Text(Messages.text('Explore_check')),
          ),
        ],
      ),
      for (final row in [
        [1, 2, 3, 4, 5],
        [6, 7, 8, 9, 0],
      ])
        Row(
          spacing: 4,
          children: [
            for (final digit in row)
              Expanded(
                child: FilledButton.tonal(
                  key: ValueKey(('digit', digit)),
                  style: FilledButton.styleFrom(padding: EdgeInsets.zero),
                  onPressed: c.picked.length == 2 ? null : () => c.digit(digit),
                  child: Text('$digit'),
                ),
              ),
          ],
        ),
    ],
  );
}

class DiscoveryMap extends StatelessWidget {
  const DiscoveryMap({super.key});
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      children: [
        Semantics(
          image: true,
          label: Messages.text('Explore_plan'),
          child: ExcludeSemantics(
            child: Container(
              decoration: BoxDecoration(
                color: colors.secondaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  const Icon(Icons.change_history, size: 38),
                  Expanded(
                    child: Divider(
                      thickness: 3,
                      color: colors.onSecondaryContainer,
                    ),
                  ),
                  const Icon(Icons.circle_outlined, size: 32),
                ],
              ),
            ),
          ),
        ),
        Wrap(
          spacing: 14,
          children: [
            for (final entry in [
              (Icons.change_history, 'Explore_mountain'),
              (Icons.circle_outlined, 'Explore_well'),
            ])
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [Icon(entry.$1), Text(Messages.text(entry.$2))],
              ),
          ],
        ),
      ],
    );
  }
}
