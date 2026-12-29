import 'package:flutter/material.dart';

import '../model/messages.dart';
import 'companion_panel.dart';
import 'lesson_scene.dart';
import 'storybook.dart';

/// Local practice uses the same workspace as rounds, without recording hints.
class PracticeSheet extends StatelessWidget {
  const PracticeSheet({
    required this.child,
    this.tip,
    this.activity = 'instructions',
    this.width = 720,
    super.key,
  });
  final Widget child;
  final String? tip;
  final String activity;
  final double width;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LessonScene(
      child: LessonFrame(
        width: width,
        guide: tip == null
            ? null
            : CompanionPanel(
                key: ValueKey(tip),
                activity: activity,
                hint: Messages.text(
                  'Practice_$tip',
                  channel: MessageChannel.help,
                ),
                hintLocale: Messages.help,
                onHelp: () {},
              ),
        lesson: Theme(
          data: theme.copyWith(
            filledButtonTheme: FilledButtonThemeData(
              style: (theme.filledButtonTheme.style ?? const ButtonStyle())
                  .copyWith(
                    minimumSize: const WidgetStatePropertyAll(Size(148, 52)),
                  ),
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

class PracticeSwitch extends StatelessWidget {
  const PracticeSwitch({required this.children, this.label, super.key});
  final List<Widget> children;
  final String? label;

  @override
  Widget build(BuildContext context) =>
      LessonAction(label ?? discoverMore, Icons.swap_horiz, () {
        showDialog<void>(
          context: context,
          builder: (ctx) => SimpleDialog(
            title: Text(label ?? discoverMore),
            children: children,
          ),
        );
      }, showLabel: true);
}

class PracticeOption extends StatelessWidget {
  const PracticeOption(
    this.label,
    this.select, {
    this.selected = false,
    super.key,
  });
  final String label;
  final VoidCallback select;
  final bool selected;

  @override
  Widget build(BuildContext context) => ListTile(
    selected: selected,
    leading: Icon(selected ? Icons.check_circle : Icons.circle_outlined),
    title: Text(label),
    onTap: () {
      Navigator.pop(context);
      select();
    },
  );
}
