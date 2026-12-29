import '../controller/number_trail_controller.dart';

import 'package:flutter/material.dart';

import '../controller/practice_cursor.dart';
import '../model/messages.dart';
import '../model/number_trail.dart';
import 'number_house.dart';
import 'read_aloud.dart';
import 'storybook.dart';
import 'focus_steps.dart';

String trailName(TrailKind kind) => Messages.text('Trail_${kind.name}');

class NumberTrailPage extends StatefulWidget {
  const NumberTrailPage({
    required this.grade,
    required this.initial,
    required this.cursor,
    this.onSolved,
    super.key,
  });
  final int grade;
  final TrailKind initial;
  final PracticeCursor cursor;
  final VoidCallback? onSolved;
  @override
  State<NumberTrailPage> createState() => _NumberTrailPageState();
}

class _NumberTrailPageState extends State<NumberTrailPage> {
  late final _controller = NumberTrailController(
    widget.grade,
    widget.initial,
    widget.cursor,
    widget.onSolved,
  );
  TrailTask get task => _controller.task;
  bool? get result => _controller.result;
  void _select(TrailKind kind) => setState(() => _controller.select(kind));
  void _check(int value) => setState(() => _controller.check(value));

  String _question(MessageChannel channel) => switch (task.kind) {
    TrailKind.house => Messages.text(
      channel: channel,
      'Trail_houseAsk',
      values: {'left': task.left, 'sum': task.left + task.right},
    ),
    TrailKind.line => Messages.text(
      channel: channel,
      'Trail_lineAsk',
      values: {'step': task.unit},
    ),
    TrailKind.compare => Messages.text(
      channel: channel,
      task.larger ? 'Trail_bigger' : 'Trail_smaller',
    ),
    TrailKind.series => Messages.text(
      channel: channel,
      'Trail_seriesAsk',
      values: {
        'a': task.left,
        'b': task.left + task.seriesStep,
        'c': task.left + 2 * task.seriesStep,
      },
    ),
    TrailKind.story => Messages.text(
      channel: channel,
      const [
        'Trail_gain',
        'Trail_spend',
        'Trail_collect',
        'Trail_leave',
        'Trail_read',
        'Trail_give',
      ][task.index % 6],
      values: {
        'a': task.takeAway ? task.left + task.right : task.left,
        'b': task.right,
      },
    ),
  };
  @override
  Widget build(BuildContext context) {
    final next = _controller.next;
    final question = _question(MessageChannel.ui);
    final spoken = _question(MessageChannel.instruction);
    final axis = Messages.text(
      'Trail_lineHear',
      channel: MessageChannel.instruction,
      values: {'start': task.start, 'n': task.mark},
    );
    return Scaffold(
      appBar: AppBar(title: Text(trailName(task.kind))),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 580),
            child: StepViewport(
              action: result == true
                  ? FilledButton(
                      onPressed: () => _select(next),
                      child: Text(
                        Messages.text(
                          'Trail_next',
                          values: {'name': trailName(next)},
                        ),
                      ),
                    )
                  : null,
              child: SingleChildScrollView(
                key: ValueKey(task),
                padding: const EdgeInsets.all(16),
                child: Column(
                  spacing: 12,
                  children: [
                    Text(
                      question,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    ReadAloud(
                      task.kind == TrailKind.line ? '$spoken $axis' : spoken,
                      lesson: true,
                      autoStart: result == null,
                      autoKey: task,
                    ),
                    if (task.kind == TrailKind.house)
                      NumberHouse(task: task.house, solved: result == true),
                    if (task.kind == TrailKind.line)
                      Semantics(
                        label: axis,
                        child: ExcludeSemantics(
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  for (int i = 0; i <= 5; i++)
                                    Expanded(
                                      child: Center(
                                        child: i == task.mark
                                            ? Icon(
                                                Icons.arrow_downward,
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .primary,
                                              )
                                            : const SizedBox(),
                                      ),
                                    ),
                                ],
                              ),
                              Stack(
                                alignment: Alignment.center,
                                children: [
                                  const Divider(thickness: 2),
                                  Row(
                                    children: [
                                      for (int i = 0; i <= 5; i++)
                                        Expanded(
                                          child: Center(
                                            child: Container(
                                              width: 2,
                                              height: 16,
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .onSurface,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                              Row(
                                children: [
                                  for (int i = 0; i <= 5; i++)
                                    Expanded(
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          i == task.mark && result != true
                                              ? '?'
                                              : i == 0 ||
                                                    i == 5 ||
                                                    i == task.mark
                                              ? '${task.start + i * task.interval}'
                                              : '',
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleLarge,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    if (result != true)
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          for (final n in task.options)
                            FilledButton.tonal(
                              onPressed: () => _check(n),
                              child: Text(
                                '$n',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                            ),
                        ],
                      ),
                    if (result != null)
                      RevealAction(
                        key: ValueKey(result),
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Semantics(
                              liveRegion: true,
                              child: Text(
                                result == true
                                    ? '${Messages.text("Trail_yes")} ${task.answer}'
                                    : Messages.text('Trail_no'),
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                            ReadAloud(
                              result == true
                                  ? '${Messages.text("Trail_yes", channel: MessageChannel.instruction)} ${task.answer}'
                                  : Messages.text(
                                      'Trail_no',
                                      channel: MessageChannel.instruction,
                                    ),
                              compact: true,
                              autoStart: true,
                              autoKey: (task, result),
                            ),
                          ],
                        ),
                      ),
                    TextButton.icon(
                      icon: const Icon(Icons.swap_horiz),
                      label: Text(discoverMore),
                      onPressed: () async {
                        final choice = await showDialog<TrailKind>(
                          context: context,
                          builder: (dialog) => SimpleDialog(
                            title: Text(discoverMore),
                            children: [
                              for (final kind in TrailKind.values)
                                SimpleDialogOption(
                                  onPressed: () => Navigator.pop(dialog, kind),
                                  child: Text(trailName(kind)),
                                ),
                            ],
                          ),
                        );
                        if (mounted && choice != null) _select(choice);
                      },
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
