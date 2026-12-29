import 'package:flutter/material.dart';

import '../controller/learning_session_controller.dart';
import '../model/messages.dart';
import '../model/profile_preferences.dart';
import '../model/learning_session.dart';
import '../model/session_text.dart';
import '../model/app_text.dart';
import 'read_aloud.dart';

class TimePreferences extends StatelessWidget {
  const TimePreferences(this.preferences, this.onChanged, {super.key});
  final ProfilePreferences preferences;
  final ValueChanged<ProfilePreferences> onChanged;
  @override
  Widget build(BuildContext context) {
    final grade = SpeechScope.of(context)?.grade;
    final limit = grade == null
        ? 50
        : LearningSession.learningLimit(grade).inMinutes;
    Widget menu(
      String label,
      List<int> values,
      int selected,
      ValueChanged<int> update,
    ) => DropdownButtonFormField<int>(
      key: ValueKey((label, selected)),
      initialValue: selected,
      isExpanded: true,
      itemHeight: null,
      decoration: InputDecoration(
        labelText: label,
        floatingLabelBehavior: FloatingLabelBehavior.always,
      ),
      items: [
        for (final v in values)
          DropdownMenuItem(
            value: v,
            child: Text(
              v == 0
                  ? Messages.text('Day_standard')
                  : Messages.text('Day_minutes', values: {'n': v}),
            ),
          ),
      ],
      onChanged: (v) {
        if (v != null) update(v);
      },
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        menu(
          Messages.text('Day_duration'),
          ProfilePreferences.blocks.where((m) => m < limit).toList(),
          preferences.blockMinutes >= limit ? 0 : preferences.blockMinutes,
          (v) => onChanged(preferences.copyWith(blockMinutes: v)),
        ),
        const SizedBox(height: 12),
        menu(
          Messages.text('Day_break'),
          ProfilePreferences.pauses,
          preferences.pauseMinutes,
          (v) => onChanged(preferences.copyWith(pauseMinutes: v)),
        ),
      ],
    );
  }
}

Future<void> showDayPlan(
  BuildContext context,
  LearningSessionController sessions,
  String id,
) async {
  final current = sessions.choice(id);
  var pace = current?.pace ?? StartPace.ready;
  var goal = current?.goal ?? 0;
  await showDialog<void>(
    context: context,
    builder: (dialog) => StatefulBuilder(
      builder: (context, change) => AlertDialog(
        scrollable: true,
        title: Text(Messages.text('Day_question')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RadioGroup<StartPace>(
              groupValue: pace,
              onChanged: (value) {
                if (value == null) return;
                change(() {
                  pace = value;
                  goal = switch (pace) {
                    StartPace.ready => 0,
                    StartPace.easy => 3,
                    StartPace.tired => 1,
                  };
                });
              },
              child: Column(
                children: [
                  for (final option in StartPace.values)
                    RadioListTile<StartPace>(
                      contentPadding: EdgeInsets.zero,
                      value: option,
                      title: Text(switch (option) {
                        StartPace.ready => Messages.text('Day_ready'),
                        StartPace.easy => Messages.text('Day_easy'),
                        StartPace.tired => Messages.text('Day_tired'),
                      }),
                    ),
                ],
              ),
            ),
            const Divider(),
            Text(Messages.text('Day_amount')),
            Wrap(
              spacing: 6,
              children: [
                for (final n in [1, 3, 0])
                  ChoiceChip(
                    label: Text(n == 0 ? Messages.text('Day_open') : '$n'),
                    selected: goal == n,
                    onSelected: (_) => change(() => goal = n),
                  ),
              ],
            ),
            Text(
              Messages.text('Day_private'),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: Text(AppText.cancel),
          ),
          FilledButton(
            onPressed: () {
              if (current == null ||
                  current.pace != pace ||
                  current.goal != goal ||
                  current.acknowledged) {
                sessions.choose(id, pace, goal);
              }
              Navigator.pop(dialog);
            },
            child: Text(Messages.text('Day_apply')),
          ),
        ],
      ),
    ),
  );
}

class GoalBar extends StatelessWidget {
  const GoalBar(this.session, this.id, {super.key});
  final LearningSessionController session;
  final String id;
  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.secondaryContainer,
    child: SafeArea(
      top: false,
      child: Row(
        children: [
          Expanded(
            child: TextButton.icon(
              onPressed: () {
                session.acknowledge(id);
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              icon: const Icon(Icons.check_circle_outline),
              label: Text(Messages.text('Day_finished')),
            ),
          ),
          IconButton(
            onPressed: () => session.acknowledge(id),
            tooltip: SessionText.resume,
            icon: const Icon(Icons.close),
          ),
        ],
      ),
    ),
  );
}

class PauseChoices extends StatelessWidget {
  const PauseChoices({super.key});
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      TextButton.icon(
        icon: const Icon(Icons.home_outlined),
        label: Text(Messages.text('Day_stop')),
        onPressed: () {
          final messenger = ScaffoldMessenger.maybeOf(context);
          Navigator.of(context).popUntil((route) => route.isFirst);
          messenger?.showSnackBar(
            SnackBar(content: Text(Messages.text('Day_done'))),
          );
        },
      ),
      ExpansionTile(
        tilePadding: EdgeInsets.zero,
        title: Text(Messages.text('Day_move')),
        children: [ListTile(title: Text(Messages.text('Day_stretch')))],
      ),
    ],
  );
}
