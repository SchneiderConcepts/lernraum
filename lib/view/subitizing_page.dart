import 'focus_steps.dart';
import 'practice_sheet.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../model/dot_pattern.dart';
import 'learning_encouragement.dart';
import 'learning_layout.dart';
import 'read_aloud.dart';
import 'subitizing_text.dart';

class SubitizingPage extends StatefulWidget {
  const SubitizingPage({
    this.schoolGrade = 1,
    this.quietSuccess = false,
    super.key,
  });

  final int schoolGrade;
  final bool quietSuccess;

  @override
  State<SubitizingPage> createState() => _SubitizingPageState();
}

class _SubitizingPageState extends State<SubitizingPage> {
  final _answer = TextEditingController();
  var _grouped = false;
  var _visible = true;
  var _described = false;
  int _index = 0;
  int _round = 0, _checkNumber = 0;
  bool _ready = false;
  bool? _correct;

  List<DotPattern> get _patterns =>
      _grouped ? DotPattern.grouped : DotPattern.small;
  DotPattern get _pattern => _patterns[_index];

  @override
  void dispose() {
    _answer.dispose();
    super.dispose();
  }

  void _switchMode(bool grouped) {
    if (_grouped == grouped) return;
    _newPattern(grouped, 0);
  }

  void _newPattern(bool grouped, int index) {
    _answer.clear();
    setState(() {
      _grouped = grouped;
      _index = index;
      _ready = false;
      _round++;
      _visible = true;
      _correct = null;
    });
  }

  void _check() {
    final answer = int.tryParse(_answer.text);
    if (answer != null) {
      FocusManager.instance.primaryFocus?.unfocus();
      setState(() {
        _checkNumber++;
        _correct = _pattern.matches(answer);
      });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(SubitizingText.title),
      actions: [
        PracticeSwitch(
          children: [
            PracticeOption(
              SubitizingText.small,
              () => _switchMode(false),
              selected: !_grouped,
            ),
            PracticeOption(
              SubitizingText.grouped,
              () => _switchMode(true),
              selected: _grouped,
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.skip_next_rounded),
              title: Text(SubitizingText.next),
              onTap: () {
                Navigator.pop(context);
                _newPattern(_grouped, (_index + 1) % _patterns.length);
              },
            ),
          ],
        ),
      ],
    ),
    body: PracticeSheet(
      width: 620,
      tip: 'dots',
      activity: 'quantity',
      child: ListView(
        shrinkWrap: true,
        padding: learningPagePadding(context),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [_workArea(context)],
      ),
    ),
  );
  Widget _workArea(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  _grouped
                      ? SubitizingText.groupPrompt
                      : SubitizingText.smallPrompt,
                  style: theme.textTheme.titleLarge,
                ),
              ),
              ReadAloud(
                SubitizingText.spoken(_grouped ? 'groupPrompt' : 'smallPrompt'),
                autoStart: _correct == null,
                autoKey: _round,
                compact: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Semantics(
          container: true,
          liveRegion: true,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 116),
            child: Align(
              alignment: _described
                  ? AlignmentDirectional.centerStart
                  : AlignmentDirectional.center,
              child: _visible
                  ? Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 14,
                      runSpacing: 12,
                      children: [
                        for (final (index, group) in _pattern.groups.indexed)
                          _DotGroupView(
                            group,
                            index: index,
                            described: _described,
                          ),
                      ],
                    )
                  : Text(SubitizingText.hidden),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: () => setState(() => _visible = !_visible),
              icon: Icon(_visible ? Icons.visibility_off : Icons.visibility),
              label: Text(
                _visible ? SubitizingText.cover : SubitizingText.show,
              ),
            ),
            TextButton(
              onPressed: () => setState(() => _described = !_described),
              child: Text(
                _described
                    ? SubitizingText.picture
                    : SubitizingText.textAlternative,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (stepByStep(context) && !_ready)
          StartStep(() => setState(() => _ready = true))
        else ...[
          TextField(
            textAlign: TextAlign.center,
            key: const ValueKey('subitizing-answer'),
            controller: _answer,
            enabled: _correct != true,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(2),
            ],
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: SubitizingText.answer,
              border: const OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() => _correct = null),
            onSubmitted: (_) => _check(),
          ),
          if (_correct == true)
            LearningEncouragement(
              SubitizingText.correct,
              schoolGrade: widget.schoolGrade,
              quiet: widget.quietSuccess,
            )
          else if (_correct == false)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Semantics(
                liveRegion: true,
                child: Text(SubitizingText.tryAgain),
              ),
            ),
          if (_correct case final correct?)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: ReadAloud(
                SubitizingText.spoken(correct ? 'correct' : 'tryAgain'),
                autoStart: true,
                autoKey: _checkNumber,
                compact: true,
              ),
            ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              if (_correct != true)
                FilledButton(
                  onPressed: _answer.text.isEmpty ? null : _check,
                  child: Text(SubitizingText.check),
                )
              else
                FilledButton(
                  onPressed: () =>
                      _newPattern(_grouped, (_index + 1) % _patterns.length),
                  child: Text(SubitizingText.next),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _DotGroupView extends StatelessWidget {
  const _DotGroupView(
    this.group, {
    required this.index,
    required this.described,
  });

  final DotGroup group;
  final int index;
  final bool described;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final label = [
      SubitizingText.group(index + 1),
      for (final (row, cells) in group.rows.indexed)
        SubitizingText.row(
          row + 1,
          cells
              .split('')
              .map(
                (cell) =>
                    cell == '1' ? SubitizingText.dot : SubitizingText.empty,
              )
              .join(', '),
        ),
    ].join('\n');
    return LearningSurface(
      color: colors.surface,
      padding: const EdgeInsets.all(12),
      child: described
          ? Text(label)
          : Semantics(
              label: label,
              excludeSemantics: true,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var row = 0; row < group.rows.length; row++)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var column = 0; column < group.columns; column++)
                          SizedBox.square(
                            dimension: 24,
                            child: Center(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: group.isFilled(row, column)
                                      ? colors.onSurface
                                      : Colors.transparent,
                                ),
                                child: const SizedBox.square(dimension: 14),
                              ),
                            ),
                          ),
                      ],
                    ),
                ],
              ),
            ),
    );
  }
}
