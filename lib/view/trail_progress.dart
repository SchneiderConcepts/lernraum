import 'package:flutter/material.dart';

import '../model/messages.dart';
import 'companion_panel.dart';
import 'dino_path.dart';

class TrailProgress extends StatelessWidget {
  const TrailProgress({super.key, this.home = false, this.compact = false});
  final bool home, compact;
  @override
  Widget build(BuildContext context) {
    final app = CompanionScope.of(context)?.notifier;
    final profile = app?.selected;
    if (app == null ||
        profile == null ||
        !app.canPersonalizeCompanion ||
        app.worldFor(profile.id).quiet) {
      return const SizedBox.shrink();
    }
    final d = app.dinoFor(profile.id);
    final left = 3 - d.steps % 3;
    final target = d.steps == 15
        ? Messages.text('Trail_complete')
        : left == 1
        ? Messages.text('Trail_one')
        : Messages.text('Trail_target', values: {'n': left});
    final progress = Messages.text('Trail_progress', values: {'n': d.steps});
    final colors = Theme.of(context).colorScheme;
    final title = Messages.text('Trail_path');
    return Material(
      color: colors.secondaryContainer,
      borderRadius: BorderRadius.circular(home ? 14 : 0),
      child: InkWell(
        key: const ValueKey('trail-progress'),
        onTap: () => showDialog<void>(
          context: context,
          builder: (dialog) => AlertDialog(
            scrollable: true,
            title: Text(title),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox.square(
                  dimension: 140,
                  child: pathStage(app.worldFor(profile.id).interest, d.stage),
                ),
                Text(progress),
                Text(target),
                const SizedBox(height: 8),
                Text(
                  Messages.text(
                    d.steps == 15 ? 'Trail_newWorld' : 'Trail_explain',
                  ),
                ),
              ],
            ),
            actions: [
              if (home)
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialog);
                    startDino(context, app, profile, null);
                  },
                  child: Text(Messages.text('Dino_13')),
                ),
              FilledButton(
                onPressed: () => Navigator.pop(dialog),
                child: Text(
                  home
                      ? Messages.text('SessionText_home')
                      : Messages.text('Trail_continue'),
                ),
              ),
            ],
          ),
        ),
        child: SafeArea(
          top: !home,
          bottom: false,
          child: Semantics(
            liveRegion: true,
            label: '$title. $progress. $target',
            child: ExcludeSemantics(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TrailMeter(
                      title: title,
                      completed: d.steps,
                      total: 15,
                      group: 3,
                    ),
                    if (home && !compact)
                      Text(
                        target,
                        style: TextStyle(color: colors.onSecondaryContainer),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The two paths share their display, while keeping independent counters.
class TrailMeter extends StatelessWidget {
  const TrailMeter({
    required this.title,
    required this.completed,
    required this.total,
    required this.group,
    super.key,
  });
  final String title;
  final int completed, total, group;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(
          Icons.route_outlined,
          size: 20,
          color: colors.onSecondaryContainer,
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: colors.onSecondaryContainer),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: LayoutBuilder(
            builder: (_, box) {
              if (box.maxWidth < total * 5) {
                return LinearProgressIndicator(
                  value: completed / total,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                  backgroundColor: colors.surface,
                  color: colors.primary,
                );
              }
              return Row(
                children: [
                  for (var i = 1; i <= total; i++)
                    Expanded(
                      child: Container(
                        margin: EdgeInsets.only(right: i % group == 0 ? 4 : 1),
                        height: i % group == 0 ? 12 : 7,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4),
                          color: i <= completed
                              ? colors.primary
                              : colors.surface,
                          border: Border.all(color: colors.outline),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
        Text(
          '${completed}/$total',
          style: TextStyle(color: colors.onSecondaryContainer),
        ),
      ],
    );
  }
}
