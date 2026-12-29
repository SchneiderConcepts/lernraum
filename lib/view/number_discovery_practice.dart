import 'focus_steps.dart';
import 'learning_layout.dart';
import 'storybook.dart';

import 'package:flutter/material.dart';

import '../controller/number_discovery_controller.dart';
import '../model/messages.dart';
import '../model/number_board.dart';
import '../model/number_discovery.dart';
import '../model/number_discovery_text.dart';
import 'dienes_material.dart';
import 'learning_text.dart';
import 'number_discovery_controls.dart';
import 'read_aloud.dart';

class DiscoveryStrategies extends StatelessWidget {
  const DiscoveryStrategies(this.controller, {super.key});

  final NumberDiscoveryController controller;

  @override
  Widget build(BuildContext context) {
    final exercise = controller.exercise;
    return Column(
      crossAxisAlignment: lessonAxis(context),
      spacing: 12,
      children: [
        StoryChoice<NumberStrategy>(
          label: NumberDiscoveryText.text('chooseStrategy'),
          current: controller.strategy,
          values: NumberStrategy.values,
          title: NumberDiscoveryText.strategy,
          onChanged: controller.chooseStrategy,
        ),
        if (controller.strategy == NumberStrategy.magic)
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final total in NumberDiscovery.magicTotals)
                ChoiceChip(
                  label: Text(
                    NumberDiscoveryText.text(
                      'magicTarget',
                      values: {'number': total},
                    ),
                  ),
                  selected: controller.magicTotal == total,
                  onSelected: (_) => controller.chooseMagicTotal(total),
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                ),
            ],
          ),
        Semantics(
          liveRegion: true,
          child: Text(
            exercise.equation,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
        ReadAloud(
          exercise.equation,
          lesson: true,
          autoStart: controller.result == null,
        ),
        StepContent(
          key: ValueKey(exercise.equation),
          children: [
            DiscoveryNumberEntry(
              key: ValueKey(exercise.equation),
              label: NumberDiscoveryText.text('answer'),
              action: NumberDiscoveryText.text('check'),
              maximum: controller.grade < 3 ? 100 : 1000,
              onEdit: controller.clearResult,
              onSubmit: controller.check,
            ),
            DiscoveryFeedback(controller.result),
            TextButton(
              onPressed: controller.nextStrategy,
              child: Text(NumberDiscoveryText.text('another')),
            ),
            ExpansionTile(
              key: ValueKey(('strategy-material', exercise.equation)),
              title: Text(NumberDiscoveryText.text('showMaterial')),
              expandedCrossAxisAlignment: lessonAxis(context),
              children: [
                for (final amount in [exercise.first, exercise.second]) ...[
                  Text(
                    NumberDiscoveryText.text(
                      'group',
                      values: {'number': amount},
                    ),
                  ),
                  DienesMaterial(board: NumberBoard.canonical(amount)),
                ],
              ],
            ),
            for (final (index, label) in [(0, 'firstWay'), (1, 'secondWay')])
              _ReadSolution(
                key: ValueKey((label, exercise.equation)),
                title: NumberDiscoveryText.text(label),
                text: NumberDiscoveryText.way(exercise, index),
                passage: NumberDiscoveryText.way(exercise, index, spoken: true),
              ),
          ],
        ),
      ],
    );
  }
}

class DiscoveryEveryday extends StatelessWidget {
  const DiscoveryEveryday(this.grade, {super.key});

  final int grade;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: lessonAxis(context),
    spacing: 12,
    children: [
      Text(NumberDiscoveryText.text('optional')),
      for (var index = 0; index < 2; index++)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Text(NumberDiscoveryText.text('everyday_${grade}_$index')),
          ),
        ),
    ],
  );
}

class DiscoveryStories extends StatelessWidget {
  const DiscoveryStories(this.controller, {super.key});

  final NumberDiscoveryController controller;

  @override
  Widget build(BuildContext context) {
    final story = 'story_${controller.grade}_${controller.storyRound}';
    return Column(
      crossAxisAlignment: lessonAxis(context),
      spacing: 12,
      children: [
        Text(
          NumberDiscoveryText.text(story),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        ReadAloud(
          NumberDiscoveryText.instruction(story),
          key: ValueKey(('story-speech', story)),
          autoStart: controller.result == null,
        ),
        StepContent(
          key: ValueKey(story),
          children: [
            DiscoveryNumberEntry(
              key: ValueKey(story),
              label: NumberDiscoveryText.text('answer'),
              action: NumberDiscoveryText.text('check'),
              maximum: 1000,
              onEdit: controller.clearResult,
              onSubmit: controller.check,
            ),
            DiscoveryFeedback(controller.result),
            TextButton(
              onPressed: controller.nextStory,
              child: Text(NumberDiscoveryText.text('another')),
            ),
            _ReadSolution(
              key: ValueKey(('story-way', story)),
              title: NumberDiscoveryText.text('showWay'),
              text: NumberDiscoveryText.text('${story}_way'),
              passage: NumberDiscoveryText.instruction('${story}_way'),
            ),
            _WriteStory(grade: controller.grade),
          ],
        ),
      ],
    );
  }
}

class _WriteStory extends StatefulWidget {
  const _WriteStory({required this.grade});

  final int grade;

  @override
  State<_WriteStory> createState() => _WriteStoryState();
}

class _WriteStoryState extends State<_WriteStory> {
  final _review = <String>{};
  DiscoveryResult? _result;

  @override
  Widget build(BuildContext context) {
    final template = NumberDiscovery.ownStory(widget.grade);
    return ExpansionTile(
      title: Text(NumberDiscoveryText.text('writeStory')),
      maintainState: true,
      expandedCrossAxisAlignment: lessonAxis(context),
      childrenPadding: const EdgeInsets.only(bottom: 12),
      children: [
        Text(NumberDiscoveryText.text('writePrompt')),
        Text(template.equation, style: Theme.of(context).textTheme.titleLarge),
        TextField(
          key: const ValueKey('own-story-draft'),
          decoration: InputDecoration(
            labelText: NumberDiscoveryText.text('storyDraft'),
          ),
          minLines: 3,
          maxLines: 7,
          maxLength: 500,
          onChanged: (_) {
            if (_result != null) setState(() => _result = null);
          },
          keyboardType: TextInputType.multiline,
        ),
        for (final item in ['allNumbers', 'matchingQuestion'])
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(NumberDiscoveryText.text(item)),
            value: _review.contains(item),
            onChanged: (checked) {
              setState(() {
                if (checked == true) {
                  _review.add(item);
                } else {
                  _review.remove(item);
                }
              });
            },
          ),
        DiscoveryNumberEntry(
          key: const ValueKey('own-story-result'),
          label: NumberDiscoveryText.text('storyResult'),
          action: NumberDiscoveryText.text('check'),
          maximum: 1000,
          onEdit: () {
            if (_result != null) setState(() => _result = null);
          },
          onSubmit: (value) => setState(() {
            _result = value == template.result
                ? DiscoveryResult.match
                : DiscoveryResult.retry;
          }),
        ),
        DiscoveryFeedback(_result),
      ],
    );
  }
}

class _ReadSolution extends StatelessWidget {
  const _ReadSolution({
    required this.title,
    required this.text,
    required this.passage,
    super.key,
  });

  final String title;
  final String text;
  final String passage;

  @override
  Widget build(BuildContext context) => ExpansionTile(
    title: Text(title),
    expandedCrossAxisAlignment: lessonAxis(context),
    childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
    children: [
      LearningText(text, locale: Messages.ui),
      ReadAloud(passage, lesson: true),
    ],
  );
}
