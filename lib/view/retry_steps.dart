import 'package:flutter/material.dart';

import '../controller/round_controller.dart';
import '../model/help_translations.dart';
import '../model/messages.dart';
import '../model/round_task.dart';
import 'learning_text.dart';
import 'read_aloud.dart';
import 'round_math_visual.dart';
import 'round_strings.dart';

class RetryOffer extends StatelessWidget {
  const RetryOffer({
    required this.count,
    required this.onOpen,
    required this.prompt,
    required this.hint,
    required this.example,
    this.exampleLabel,
    super.key,
  });

  factory RetryOffer.round(RoundController controller, RoundTask task) {
    final count = controller.incorrect;
    final help = count <= 1
        ? RoundHelp.hint
        : count == 2 && task is MathRoundTask
        ? RoundHelp.visual
        : RoundHelp.foundation;
    return RetryOffer(
      count: count,
      onOpen: () => controller.openRetry(help),
      prompt: switch (task) {
        MathRoundTask() => RoundStrings.equation(
          task.first,
          task.operation.symbol,
          task.second,
        ),
        ReadingRoundTask() => task.question,
        TopicRoundTask() => task.question,
        _ => task.hint,
      },
      hint: HelpTranslations.resolve('round.${task.id}', task.hint),
      exampleLabel: switch (task) {
        MathRoundTask() => Messages.text('Day_picture'),
        ReadingRoundTask() => Messages.text('Day_read'),
        _ => null,
      },
      example: () => switch (task) {
        MathRoundTask() => RoundMathVisual(task: task),
        ReadingRoundTask() => LearningText.instruction(
          task.paragraphs.join('\n\n'),
        ),
        TopicRoundTask() => LearningText.instruction(task.example),
        _ => LearningText.instruction(task.hint),
      },
    );
  }
  final int count;
  final VoidCallback onOpen;
  final String prompt;
  final LocalizedHelp hint;
  final Widget Function() example;
  final String? exampleLabel;

  String get label => count == 0
      ? Messages.text("Day_before")
      : count == 1
      ? Messages.text('Day_hint')
      : count == 2
      ? exampleLabel ?? Messages.text('Day_example')
      : Messages.text('Day_together');

  @override
  Widget build(BuildContext context) => OutlinedButton(
    key: const ValueKey('retry-offer'),
    onPressed: () {
      onOpen();
      var step = count >= 3
          ? 0
          : count == 0
          ? 1
          : count;
      showDialog<void>(
        context: context,
        builder: (dialog) => StatefulBuilder(
          builder: (context, change) => AlertDialog(
            scrollable: true,
            title: Text(
              step == 0
                  ? Messages.text('Day_first')
                  : step == 1
                  ? Messages.text('Day_before')
                  : exampleLabel ?? Messages.text('Day_example'),
            ),
            content: Semantics(
              liveRegion: true,
              child: switch (step) {
                0 => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    LearningText.instruction(prompt),
                    ReadAloud(prompt, compact: true),
                  ],
                ),
                1 => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    LearningText.help(hint),
                    if (hint.locale == 'de_AT')
                      ReadAloud(hint.text, compact: true),
                  ],
                ),
                _ => example(),
              },
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialog),
                child: Text(Messages.text('Day_try')),
              ),
              if (count >= 3 && step < 2)
                FilledButton(
                  onPressed: () => change(() => step++),
                  child: Text(Messages.text('Day_next')),
                ),
            ],
          ),
        ),
      );
    },
    child: Semantics(liveRegion: true, child: Text(label)),
  );
}
