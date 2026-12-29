import 'focus_steps.dart';
import 'storybook.dart';

import 'package:flutter/material.dart';

import '../model/spelling_notebook.dart';
import '../model/spelling_practice.dart';
import 'learning_layout.dart';
import 'learning_text.dart';
import 'spelling_text.dart';

class SpellingPracticePanel extends StatefulWidget {
  const SpellingPracticePanel({
    required this.grade,
    required this.notebook,
    required this.openNotebook,
    super.key,
  });

  final int grade;
  final SpellingNotebook notebook;
  final VoidCallback openNotebook;

  @override
  State<SpellingPracticePanel> createState() => _SpellingPracticePanelState();
}

class _SpellingPracticePanelState extends State<SpellingPracticePanel> {
  final _answer = TextEditingController();
  var _mode = SpellingMode.copy;
  var _index = 0;
  bool _ready = false;
  var _covered = false;
  var _showSolution = false;
  String? _checked;

  @override
  void dispose() {
    _answer.dispose();
    super.dispose();
  }

  void _select(SpellingMode mode, int index) => setState(() {
    _mode = mode;
    _index = index;
    _ready = false;
    _answer.clear();
    _covered = false;
    _showSolution = false;
    _checked = null;
  });

  void _compare(String value) {
    if (value.trim().isEmpty) return;
    setState(() {
      _checked = value;
      _showSolution = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tasks = SpellingPractice.tasks(_mode, widget.grade, widget.notebook);
    final index = tasks.isEmpty ? 0 : _index % tasks.length;
    final task = tasks.isEmpty ? null : tasks[index];
    final checked = _checked;
    final difference = checked == null ? null : task?.firstDifference(checked);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: StoryChoice<SpellingMode>(
            label: SpellingText.exercises,
            current: _mode,
            values: SpellingMode.values,
            title: SpellingText.mode,
            onChanged: (mode) => _select(mode, 0),
          ),
        ),
        const SizedBox(height: 16),
        if (task == null)
          LearningSurface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(SpellingText.personalWordsEmpty),
                TextButton(
                  onPressed: widget.openNotebook,
                  child: Text(SpellingText.notebook),
                ),
              ],
            ),
          )
        else ...[
          LearningSurface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LearningText.selectedHelp(SpellingText.instruction(_mode)),
                const SizedBox(height: 12),
                if (_covered)
                  Text(SpellingText.covered, style: theme.textTheme.titleLarge)
                else
                  Semantics(
                    label: task.reference.contains('_')
                        ? task.reference.replaceAll(
                            RegExp(r'_+'),
                            ' ${SpellingText.gap} ',
                          )
                        : null,
                    excludeSemantics: task.reference.contains('_'),
                    child: LearningText.instruction(
                      task.reference,
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                if (_mode == SpellingMode.copy ||
                    _mode == SpellingMode.ownWords)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton(
                      onPressed: () => setState(() => _covered = !_covered),
                      child: Text(
                        _covered ? SpellingText.reveal : SpellingText.hide,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (stepByStep(context) && !_ready)
            StartStep(() => setState(() => _ready = true))
          else ...[
            TextField(
              controller: _answer,
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                labelText: SpellingText.answer,
                counterText: '',
              ),
              autocorrect: false,
              enableSuggestions: false,
              enableIMEPersonalizedLearning: false,
              maxLength: 240,
              onChanged: (_) => setState(() => _checked = null),
              onSubmitted: _compare,
            ),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                if (checked == null || difference != null)
                  FilledButton(
                    onPressed: _answer.text.trim().isEmpty
                        ? null
                        : () => _compare(_answer.text),
                    child: Text(SpellingText.compare),
                  ),
                if (checked != null && difference == null)
                  FilledButton(
                    onPressed: () => _select(_mode, (index + 1) % tasks.length),
                    child: Text(SpellingText.next),
                  ),
              ],
            ),
            if (checked != null) ...[
              const SizedBox(height: 16),
              LearningSurface(
                child: Semantics(
                  liveRegion: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        difference == null
                            ? SpellingText.correct
                            : SpellingText.retry,
                        style: theme.textTheme.titleMedium,
                      ),
                      if (difference != null)
                        LearningText.selectedHelp(
                          SpellingText.difference(difference),
                        ),
                      const SizedBox(height: 8),
                      Text(SpellingText.attempt),
                      LearningText.instruction(
                        checked,
                        style: theme.textTheme.bodyLarge,
                      ),
                      if (difference == null || _showSolution) ...[
                        const SizedBox(height: 8),
                        Text(SpellingText.solution),
                        LearningText.instruction(
                          task.answer,
                          style: theme.textTheme.bodyLarge,
                        ),
                      ] else
                        TextButton(
                          onPressed: () => setState(() => _showSolution = true),
                          child: Text(SpellingText.showSolution),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ],
      ],
    );
  }
}
