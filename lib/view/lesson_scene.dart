import 'focus_steps.dart';

import 'package:flutter/material.dart';

import 'adventure_art.dart';
import 'companion_panel.dart';
import 'day_plan.dart';
import 'round_strings.dart';

/// Keep the busy foreground of the map (the nest) outside the reading area.
class LessonScene extends StatelessWidget {
  const LessonScene({required this.child, this.quiet = false, super.key});
  final bool quiet;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final app = CompanionScope.of(context)?.notifier;
    final id = app?.selected?.id;
    final world = id == null ? null : app!.worldFor(id);
    final theme = Theme.of(context);
    final plain =
        quiet ||
        stepByStep(context) ||
        MediaQuery.highContrastOf(context) ||
        world?.quiet == true;
    final dark = theme.brightness == Brightness.dark;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (!plain) ...[
          ExcludeSemantics(
            child: ClipRect(
              child: FractionallySizedBox(
                heightFactor: 1.75,
                alignment: Alignment.topCenter,
                child: ColorFiltered(
                  colorFilter: paperTone,
                  child: Image.asset(
                    sceneAsset(world?.interest),
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                  ),
                ),
              ),
            ),
          ),
          ColoredBox(
            color: theme.colorScheme.surface.withValues(
              alpha: dark ? .67 : .43,
            ),
          ),
        ],
        SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: MediaQuery.sizeOf(context).height > 600 ? 18 : 4,
            ),
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1360),
                child: child,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class LessonAction extends StatelessWidget {
  const LessonAction(
    this.label,
    this.icon,
    this.action, {
    super.key,
    this.active = false,
    this.showLabel = false,
  });
  final String label;
  final IconData icon;
  final VoidCallback? action;
  final bool active, showLabel;
  @override
  Widget build(BuildContext context) {
    final compact =
        MediaQuery.sizeOf(context).width <
        MediaQuery.textScalerOf(context).scale(660);
    if (compact && showLabel) {
      return Tooltip(
        message: label,
        child: TextButton.icon(
          onPressed: action,
          icon: Icon(icon),
          label: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width * .39,
            ),
            child: FittedBox(fit: BoxFit.scaleDown, child: Text(label)),
          ),
        ),
      );
    }
    if (compact) {
      return IconButton(
        tooltip: label,
        onPressed: action,
        icon: Icon(icon),
        isSelected: active,
      );
    }
    return TextButton.icon(
      onPressed: action,
      icon: Icon(icon),
      label: Text(label),
    );
  }
}

class LessonPause extends StatelessWidget {
  const LessonPause({required this.resume, super.key});
  final VoidCallback? resume;
  @override
  Widget build(BuildContext context) => Material(
    child: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Semantics(
          header: true,
          child: Text(
            RoundStrings.pauseTitle,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
        const SizedBox(height: 8),
        Text(RoundStrings.pauseBody),
        const SizedBox(height: 16),
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton(
            onPressed: resume,
            child: Text(RoundStrings.resume),
          ),
        ),
        const PauseChoices(),
      ],
    ),
  );
}
