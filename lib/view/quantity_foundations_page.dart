import 'focus_steps.dart';
import 'practice_sheet.dart';

import 'package:flutter/material.dart';

import '../controller/quantity_foundations_controller.dart';
import '../model/messages.dart';
import '../model/quantity_foundations.dart';
import 'learning_layout.dart';
import 'learning_text.dart';
import 'read_aloud.dart';

abstract final class QuantityFoundationsText {
  static String get open => Messages.text('QuantityFoundations_open');

  static String ui(String key, [Map<String, int> values = const {}]) =>
      Messages.text('QuantityFoundations_$key', values: values);

  static String lesson(String key, [Map<String, int> values = const {}]) =>
      Messages.text(
        'QuantityFoundations_$key',
        channel: MessageChannel.instruction,
        values: values,
      );

  static String task(QuantityFoundationsController c) => lesson(
    '${c.activity.name}Ask',
    {'total': c.task.total, 'target': c.task.target, 'size': c.groupSize},
  );

  static String feedback(QuantityFoundationsController c) =>
      lesson(c.result!.name, {
        'total': c.task.total,
        'a': c.activity == QuantityActivity.compare ? c.task.left : c.moved,
        'b': c.activity == QuantityActivity.compare
            ? c.task.right
            : c.task.total - c.moved,
        'count': c.moved,
        'size': c.groupSize,
        'rest': c.rest,
      });

  static String beads(int size) => lesson(
    switch (size) {
      0 => 'empty',
      1 => 'one',
      _ => 'row',
    },
    {'n': size},
  );
}

class QuantityFoundationsPage extends StatefulWidget {
  const QuantityFoundationsPage({required this.grade, super.key});
  final int grade;

  @override
  State<QuantityFoundationsPage> createState() =>
      _QuantityFoundationsPageState();
}

class _QuantityFoundationsPageState extends State<QuantityFoundationsPage> {
  late final c = QuantityFoundationsController(widget.grade);
  final _scroll = ScrollController();
  final _feedback = GlobalKey();
  int _checks = 0;
  bool _showNumbers = false;

  @override
  void dispose() {
    _scroll.dispose();
    c.dispose();
    super.dispose();
  }

  bool _ready = false;
  void _start(VoidCallback action) {
    _ready = false;
    action();
    _scroll.jumpTo(0);
  }

  void _check([QuantityComparison? choice]) {
    _checks++;
    c.check(choice);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_feedback.currentContext case final target?) {
        Scrollable.ensureVisible(target, alignment: .35);
      }
    });
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c,
    builder: (context, _) {
      final style = Theme.of(context).textTheme;
      final ui = QuantityFoundationsText.ui;
      final prompt = QuantityFoundationsText.task(c);
      final feedback = c.result == null
          ? null
          : QuantityFoundationsText.feedback(c);
      final complete = const {
        QuantityResult.splitOk,
        QuantityResult.compareOk,
        QuantityResult.packOk,
      }.contains(c.result);
      return Scaffold(
        appBar: AppBar(
          title: Text(QuantityFoundationsText.open),
          actions: [
            PracticeSwitch(
              children: [
                for (final type in QuantityActivity.values)
                  PracticeOption(
                    ui(type.name),
                    () => _start(() => c.select(type)),
                    selected: type == c.activity,
                  ),
                const Divider(),
                SwitchListTile(
                  title: Text(ui('describe')),
                  value: _showNumbers,
                  onChanged: (value) {
                    Navigator.of(context).pop();
                    setState(() => _showNumbers = value);
                  },
                ),
                if (c.canUndo || feedback != null)
                  ListTile(
                    leading: const Icon(Icons.refresh),
                    title: Text(ui('reset')),
                    onTap: () {
                      Navigator.pop(context);
                      _start(c.reset);
                    },
                  ),
                ListTile(
                  leading: const Icon(Icons.skip_next),
                  title: Text(ui('next')),
                  onTap: () {
                    Navigator.pop(context);
                    _start(c.next);
                  },
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(ui('quiet')),
                ),
              ],
            ),
          ],
        ),
        body: PracticeSheet(
          tip: c.activity.name,
          activity: c.activity == QuantityActivity.regroup
              ? 'bundle'
              : 'quantity',
          child: SingleChildScrollView(
            controller: _scroll,
            padding: learningPagePadding(context),
            child: Column(
              crossAxisAlignment: lessonAxis(context),
              spacing: 14,
              children: [
                Semantics(
                  header: true,
                  child: LearningText.instruction(
                    prompt,
                    style: style.titleLarge,
                  ),
                ),
                ReadAloud(
                  prompt,
                  lesson: true,
                  autoStart: true,
                  autoKey: 'quantity-${c.revision}',
                ),
                if (stepByStep(context) && !_ready)
                  StartStep(() => setState(() => _ready = true))
                else ...[
                  _board(),
                  if (c.activity == QuantityActivity.compare && c.moved > 0)
                    LearningText.instruction(
                      QuantityFoundationsText.lesson('matched', {'n': c.moved}),
                    ),
                  if (!complete) ...[
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 10,
                      runSpacing: 10,
                      children: _actions(),
                    ),
                    if (c.activity == QuantityActivity.compare) ...[
                      for (final choice in QuantityComparison.values)
                        _choice(choice),
                    ] else
                      FilledButton(onPressed: _check, child: Text(ui('check'))),
                  ],
                  if (feedback != null)
                    LearningSurface(
                      key: _feedback,
                      color: Theme.of(context).colorScheme.secondaryContainer,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 10,
                        children: [
                          Semantics(
                            liveRegion: true,
                            child: LearningText.instruction(
                              feedback,
                              style: style.titleMedium,
                            ),
                          ),
                          ReadAloud(
                            feedback,
                            compact: true,
                            autoStart: true,
                            autoKey: 'feedback-$_checks',
                          ),
                        ],
                      ),
                    ),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 10,
                    children: [
                      if (c.canUndo)
                        TextButton.icon(
                          icon: const Icon(Icons.undo),
                          onPressed: c.undo,
                          label: Text(ui('undo')),
                        ),
                      if (complete)
                        FilledButton(
                          onPressed: () => _start(c.next),
                          child: Text(ui('next')),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    },
  );

  Widget _board() {
    final task = c.task;
    final (first, second) = switch (c.activity) {
      QuantityActivity.split => (c.moved, task.total - c.moved),
      QuantityActivity.compare => (task.left - c.moved, task.right - c.moved),
      QuantityActivity.regroup => (c.moved * c.groupSize, c.rest),
    };
    final grouping = c.activity == QuantityActivity.regroup;
    return LearningFields(
      children: [
        _Tray(
          label: grouping ? 'ready' : 'trayA',
          count: first,
          size: grouping ? c.groupSize : task.step,
          showNumbers: _showNumbers,
        ),
        _Tray(
          label: grouping ? 'loose' : 'trayB',
          count: second,
          size: grouping ? 1 : task.step,
          showNumbers: _showNumbers,
        ),
      ],
    );
  }

  List<Widget> _actions() {
    final ui = QuantityFoundationsText.ui;
    Widget move(String label, int n) => OutlinedButton(
      key: ValueKey('beads-$n'),
      onPressed: c.canMove(n) ? () => c.move(n) : null,
      child: Text(ui(label, {'n': n.abs()})),
    );
    return switch (c.activity) {
      QuantityActivity.split => [
        for (final n in [1, c.task.step]) ...[
          if (c.canMove(n)) move('addA', n),
          if (c.canMove(-n)) move('addB', -n),
        ],
      ],
      QuantityActivity.compare => [
        if (c.canMove(1)) move('takePair', 1),
        if (c.canMove(c.task.step)) move('takePairs', c.task.step),
      ],
      QuantityActivity.regroup => [
        if (c.canMove(1)) move('pack', 1),
        if (c.canMove(-1)) move('unpack', -1),
        TextButton(
          onPressed: () => _start(c.regroup),
          child: Text(ui('repack', {'size': c.nextGroupSize})),
        ),
      ],
    };
  }

  Widget _choice(QuantityComparison choice) {
    final label = QuantityFoundationsText.lesson(choice.name);
    return Wrap(
      spacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        FilledButton.tonal(
          onPressed: () => _check(choice),
          child: LearningText.instruction(label),
        ),
        ReadAloud(label, compact: true),
      ],
    );
  }
}

class _Tray extends StatelessWidget {
  const _Tray({
    required this.label,
    required this.count,
    required this.size,
    required this.showNumbers,
  });
  final String label;
  final int count, size;
  final bool showNumbers;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final strong = MediaQuery.highContrastOf(context);
    final groups = beadGroups(count, size);
    final rows = size == 1 || count == 0 ? [count] : groups;
    final description = rows.map(QuantityFoundationsText.beads).join(', ');
    final spoken = '${QuantityFoundationsText.lesson(label)}. $description.';
    Widget bead() => DecoratedBox(
      decoration: BoxDecoration(
        color: colors.primary,
        shape: BoxShape.circle,
        border: Border.all(
          color: strong ? colors.onSurface : colors.primary,
          width: 1.5,
        ),
      ),
      child: const SizedBox.square(dimension: 17),
    );
    Widget group(int n) => DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(
          color: strong ? colors.onSurface : colors.outline,
          width: strong ? 2 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 101),
          child: Wrap(
            spacing: 4,
            runSpacing: 4,
            children: [for (var i = 0; i < n; i++) bead()],
          ),
        ),
      ),
    );
    return LearningSurface(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              LearningText.instruction(
                QuantityFoundationsText.lesson(label),
                style: theme.textTheme.titleMedium,
              ),
              ReadAloud(spoken, compact: true),
            ],
          ),
          Semantics(
            liveRegion: true,
            excludeSemantics: true,
            attributedLabel: LearningText.instructionLabel(spoken),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 56),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final n in groups)
                        if (size == 1) bead() else group(n),
                      if (count == 0) LearningText.instruction(description),
                    ],
                  ),
                ),
                if (showNumbers && count != 0)
                  LearningText.instruction(description),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
