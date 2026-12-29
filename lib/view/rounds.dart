import 'focus_steps.dart';
import 'retry_steps.dart';
import 'lesson_scene.dart';
import 'storybook.dart';

import 'package:flutter/material.dart';

import 'display_typography.dart';

import 'package:flutter/services.dart';

import '../controller/round_controller.dart';
import '../model/round_task.dart';
import '../model/reward_text.dart';
import '../model/help_translations.dart';
import 'round_math_visual.dart';
import 'round_strings.dart';
import 'round_topic_display.dart';
import 'companion_panel.dart';
import 'companion_text.dart';
import '../model/learning_world.dart';
import 'learning_encouragement.dart';
import 'learning_layout.dart';
import 'learning_session_routes.dart';
import 'learning_text.dart';
import 'world_text.dart';
import 'path_text.dart';
import 'path_panel.dart';
import '../model/messages.dart';
import '../model/answer_pattern_text.dart';
import '../model/learning_path.dart';
import 'read_aloud.dart';
import 'lesson_audio.dart';
import '../model/math_story.dart';
import 'math_story_bridge.dart';

export '../model/round_task.dart' show RoundKind;

class RoundPage extends StatefulWidget {
  const RoundPage({
    required this.grade,
    this.schoolGrade,
    required this.kind,
    required this.tasks,
    required this.onObservation,
    this.roundSize,
    this.interestId,
    this.initialCheckpoint,
    this.onCheckpoint,
    this.onLeave,
    this.openFoundation,
    this.linkedGoal,
    this.openGoal,
    this.practiceSuggestion,
    this.storyPractice = false,
    this.practiceTopics,
    this.openPracticeTopic,
    this.onPracticeSuggested,
    this.onDiscovery,
    this.quietSuccess = false,
    super.key,
  });

  final PathTarget? Function(String taskId)? linkedGoal;
  final ValueChanged<PathTarget>? openGoal;
  final int grade;
  final int? schoolGrade;
  final RoundKind kind;
  final List<Map<String, dynamic>> tasks;
  final RoundObservationWriter onObservation;
  final int? roundSize;
  final String? interestId;
  final Map<String, dynamic>? initialCheckpoint;
  final RoundCheckpointWriter? onCheckpoint, onLeave;
  final void Function(int, String)? openFoundation;
  final String? practiceSuggestion;
  final bool storyPractice;
  final Map<String, String> Function(int)? practiceTopics;
  final void Function(int, String)? openPracticeTopic;
  final VoidCallback? onPracticeSuggested;
  final ValueChanged<Discovery>? onDiscovery;
  final bool quietSuccess;

  @override
  State<RoundPage> createState() => _RoundPageState();
}

class _RoundPageState extends State<RoundPage> {
  late final RoundController _controller;
  final _answer = TextEditingController();
  var _readable = false;
  bool _settings = false;

  final _solvedHere = <String>{};
  final _triedAgain = <String>{};
  String? _revealed;
  bool get _ready =>
      !stepByStep(context) ||
      _revealed == _controller.attempt ||
      _controller.solved ||
      _controller.choice != null ||
      _answer.text.isNotEmpty;

  var _pauseChosen = false;
  var _stepChosen = false;

  Future<void> _submit(String answer) async {
    final task = _controller.task;
    if (task == null || _controller.busy || _controller.solved) return;
    FocusManager.instance.primaryFocus?.unfocus();
    await _controller.submit(numberAnswer: answer);
    if (!mounted) return;
    if (_controller.feedback == RoundFeedback.tryAgain) {
      _triedAgain.add(task.id);
    }
    if (_controller.solved && _solvedHere.add(task.id)) {
      widget.onDiscovery?.call(
        widget.kind == RoundKind.math ? Discovery.maths : Discovery.reading,
      );
    }
  }

  void _pauseRound() {
    _pauseChosen = true;
    widget.onDiscovery?.call(Discovery.pause);
    _setPaused(true);
  }

  void _setPaused(bool paused) {
    _controller.setPaused(paused);
    LearningPageRoute.setPaused(context, _controller.paused);
  }

  void _planStep() {
    _stepChosen = true;
    widget.onDiscovery?.call(Discovery.strategy);
  }

  void _changeRound(VoidCallback action) {
    _solvedHere.clear();
    _triedAgain.clear();
    _pauseChosen = false;
    _stepChosen = false;
    _change(action);
  }

  @override
  void initState() {
    super.initState();
    _controller = RoundController(
      preferredGrade: widget.grade,
      kind: widget.kind,
      tasks: widget.tasks,
      configuredRoundSize: widget.roundSize,
      interestId: widget.interestId,
      onObservation: widget.onObservation,
      initialCheckpoint: widget.initialCheckpoint,
      onCheckpoint: widget.onCheckpoint,
    );
    final draft = widget.initialCheckpoint;
    if (draft != null && draft['attemptId'] == _controller.attempt) {
      if (draft['pendingNumber'] case final String text) _answer.text = text;
      if (draft['pendingChoice'] case final int choice) {
        _controller.selectChoice(choice);
      }
      if (_controller.choice != null || _answer.text.isNotEmpty) {
        _revealed = _controller.attempt;
      }
    }
  }

  void _leave(bool popped, Object? result) {
    if (!popped || widget.onLeave == null) return;
    if (_controller.task == null || _controller.solved) {
      widget.onLeave!(null);
      return;
    }
    widget.onCheckpoint?.call(_controller.checkpoint);
    widget.onLeave!({
      ..._controller.checkpoint,
      if (_answer.text.isNotEmpty) 'pendingNumber': _answer.text,
      'pendingChoice': ?_controller.choice,
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _answer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _controller,
    builder: (context, _) => PopScope<Object?>(
      onPopInvokedWithResult: _leave,
      child: Scaffold(
        appBar: AppBar(
          title: Text(RoundStrings.title(widget.kind)),
          actions: [
            if (!_controller.paused) ...[
              if (_controller.grades.isNotEmpty)
                LessonAction(
                  Messages.text('Story_round'),
                  _settings ? Icons.close : Icons.tune_rounded,
                  () => setState(() => _settings = !_settings),
                  active: _settings,
                  showLabel: true,
                ),
              if (_controller.task != null)
                LessonAction(
                  RoundStrings.pause,
                  Icons.pause_circle_outline,
                  _controller.busy ? null : _pauseRound,
                ),
            ],
          ],
        ),
        body: LessonScene(
          child: _controller.paused
              ? LessonPause(
                  resume: _controller.busy ? null : () => _setPaused(false),
                )
              : _content(context),
        ),
      ),
    ),
  );

  Widget? _stepAction(BuildContext context, RoundTask? task) {
    if (task == null ||
        !stepByStep(context) ||
        _controller.solved ||
        _settings) {
      return null;
    }
    if (!_ready) return StartStep(_start);
    // The text field has its own check icon while the keyboard is open.
    if (task is MathRoundTask && MediaQuery.viewInsetsOf(context).bottom > 0) {
      return null;
    }
    return _checkButton();
  }

  void _start() => setState(() => _revealed = _controller.attempt);

  Widget _content(BuildContext context) {
    final current = _controller.task;
    return LessonFrame(
      width: 720,
      guide: current != null && !_controller.solved ? _guide(current) : null,
      lesson: StepViewport(
        action: _stepAction(context, current),
        child: SingleChildScrollView(
          key: ValueKey((_controller.attempt, _settings)),
          padding: learningPagePadding(context),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_settings) ...[
                LearningFields(
                  children: [
                    if (_controller.grades.isNotEmpty) ...[
                      _picker<int>(
                        key: ValueKey('round-grade-${_controller.grade}'),
                        label: RoundStrings.grade,
                        value: _controller.grade,
                        values: _controller.grades,
                        title: RoundStrings.gradeOption,
                        change: (value) =>
                            _changeRound(() => _controller.selectGrade(value)),
                      ),
                      _picker<int>(
                        key: ValueKey(
                          'round-choice-${_controller.grade}-${_controller.round}',
                        ),
                        label: RoundStrings.round,
                        value: _controller.round,
                        values: List.generate(
                          _controller.numberOfRounds,
                          (index) => index,
                        ),
                        title: (index) => RoundStrings.roundOption(
                          index,
                          _controller.roundTopic(index),
                        ),
                        change: (value) =>
                            _changeRound(() => _controller.selectRound(value)),
                      ),
                    ],
                    if (_controller.roundTopic(_controller.round) == null &&
                        _controller.themes.isNotEmpty) ...[
                      _picker<String>(
                        key: ValueKey('round-theme-${_controller.interestId}'),
                        label: RoundStrings.theme,
                        value:
                            _controller.themes.contains(_controller.interestId)
                            ? _controller.interestId!
                            : '',
                        values: ['', ..._controller.themes],
                        title: (value) =>
                            RoundStrings.themes[value] ?? RoundStrings.neutral,
                        change: (value) => _controller.selectTheme(
                          value.isEmpty ? null : value,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                if ((widget.grade == _controller.grade
                        ? widget.practiceSuggestion
                        : null)
                    case final String suggestion)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: OutlinedButton(
                      onPressed: _controller.busy
                          ? null
                          : widget.onPracticeSuggested,
                      child: Text(RoundStrings.practiceSuggestion(suggestion)),
                    ),
                  ),
                if (widget.practiceTopics?.call(_controller.grade)
                    case final topics? when topics.isNotEmpty)
                  ExpansionTile(
                    title: Text(RoundStrings.practiceTopics),
                    children: [
                      for (final entry in topics.entries)
                        ListTile(
                          title: Text(entry.value),
                          enabled: !_controller.busy,
                          onTap: () => widget.openPracticeTopic?.call(
                            _controller.grade,
                            entry.key,
                          ),
                        ),
                    ],
                  ),
                if (current is ReadingRoundTask)
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(RoundStrings.enlarge),
                    value: _readable,
                    onChanged: (value) =>
                        setState(() => _readable = value ?? false),
                  ),
                if (current != null && !_controller.solved)
                  TextButton(
                    onPressed: _controller.busy
                        ? null
                        : () {
                            setState(() => _settings = false);
                            _change(_controller.next);
                          },
                    child: Text(RoundStrings.skip),
                  ),
                const Divider(height: 24),
              ],
              if (current == null)
                _finished(context)
              else ...[
                Semantics(
                  liveRegion: true,
                  child: Text(
                    RoundStrings.progress(
                      widget.kind,
                      _controller.position,
                      _controller.length,
                    ),
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                ),
                const SizedBox(height: 10),
                _taskCard(context, current),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _guide(RoundTask task) {
    final localizedHint = HelpTranslations.resolve(
      'round.${task.id}',
      task.hint,
    );
    return CompanionPanel(
      key: ValueKey('companion-${task.id}'),
      schoolGrade: widget.schoolGrade ?? widget.grade,
      activity: switch (task) {
        MathRoundTask(
          operation: ArithmeticOperation.multiplication ||
              ArithmeticOperation.division,
        ) =>
          'bundle',
        MathRoundTask() => 'decomposition',
        TopicRoundTask(topic: MathTopic.data) => 'quantity',
        TopicRoundTask() => 'math-topic',
        _ => 'reading',
      },
      hint: localizedHint.text,
      hintLocale: localizedHint.locale,
      example: task is TopicRoundTask ? task.example : null,
      tools: task is MathRoundTask
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!widget.storyPractice) _storyHelp(task),
                OutlinedButton.icon(
                  icon: const Icon(Icons.grid_view_rounded),
                  onPressed: _controller.busy
                      ? null
                      : () => _controller.toggleHelp(RoundHelp.visual),
                  label: LearningText.selectedHelp(
                    _controller.helpVisible(RoundHelp.visual)
                        ? RoundStrings.closePicture
                        : RoundStrings.picture,
                  ),
                ),
              ],
            )
          : null,
      onPlan: _planStep,
      onHelp: _controller.useCompanion,
      enabled: !_controller.busy,
    );
  }

  Widget _finished(BuildContext context) {
    if (!_controller.finished) return Text(RoundStrings.empty);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          liveRegion: true,
          child: Text(
            RoundStrings.finished,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        const SizedBox(height: 8),
        if (!widget.quietSuccess) Text(RewardText.roundFinished),
        if (_solvedHere.isNotEmpty || _pauseChosen || _stepChosen)
          LearningEncouragement(
            [
              if (_solvedHere.isNotEmpty)
                RoundStrings.solvedInRound(widget.kind, _solvedHere.length),
              if (_pauseChosen) RoundStrings.pauseChosen,
              if (_stepChosen) CompanionText.choseStep,
            ].join(' '),
            quiet: widget.quietSuccess,
            schoolGrade: widget.schoolGrade ?? widget.grade,
          ),
        Text(WorldText.roundEnd),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: () => Navigator.maybePop(context),
          child: Text(WorldText.leave),
        ),
        TextButton(
          onPressed: () => _changeRound(_controller.nextRound),
          child: Text(
            _controller.round + 1 < _controller.numberOfRounds
                ? RoundStrings.another
                : RoundStrings.repeat,
          ),
        ),
      ],
    );
  }

  Widget _picker<T>({
    required Key key,
    required String label,
    required T value,
    required Iterable<T> values,
    required String Function(T) title,
    required ValueChanged<T> change,
  }) => StoryChoice<T>(
    key: key,
    label: label,
    current: value,
    values: values,
    title: title,
    onChanged: _controller.busy ? null : change,
    showLabel: true,
  );
  Widget _checkButton() => FilledButton(
    style: FilledButton.styleFrom(minimumSize: const Size(156, 54)),
    onPressed: _controller.busy ? null : () => _submit(_answer.text),
    child: Text(RoundStrings.check),
  );

  Widget _taskCard(BuildContext context, RoundTask current) {
    final feedback = _controller.feedback;
    final solved = _controller.solved;
    Widget nextAction() => FilledButton(
      onPressed: _controller.busy ? null : () => _change(_controller.next),
      child: Text(
        _controller.position + 1 == _controller.length
            ? RoundStrings.finish
            : RoundStrings.next,
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: lessonAxis(context),
        children: [
          if (current is MathRoundTask) _math(context, current),
          if (current is ReadingRoundTask) _reading(context, current),
          if (current is TopicRoundTask) _topic(context, current),
          if (!solved &&
              feedback == null &&
              _controller.incorrect == 0 &&
              LearningSessionScope.maybeOf(context)?.offersEarlyHelp == true)
            RetryOffer.round(_controller, current),
          if (!_ready && _settings)
            StartStep(_start)
          else if (_ready &&
              !solved &&
              (!stepByStep(context) || _settings)) ...[
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 6, children: [_checkButton()]),
          ],
          if (feedback == RoundFeedback.correct)
            LearningEncouragement(
              [
                if (_triedAgain.contains(current.id)) RoundStrings.triedAgain,
                switch (current) {
                  MathRoundTask() => RoundStrings.solvedEquation(current),
                  ReadingRoundTask() => RoundStrings.checkedQuestion,
                  _ => RoundStrings.checkedDisplay,
                },
              ].join(' '),
              quiet: widget.quietSuccess,
              schoolGrade: widget.schoolGrade ?? widget.grade,
            )
          else if (feedback != null && feedback != RoundFeedback.tryAgain)
            RevealAction(_notice(RoundStrings.feedback(feedback))),
          if (feedback == RoundFeedback.tryAgain && _controller.incorrect > 0)
            RevealAction(
              key: ValueKey(_controller.incorrect),
              RetryOffer.round(_controller, current),
            ),
          if (!_settings &&
              (feedback == RoundFeedback.tryAgain ||
                  feedback == RoundFeedback.incomplete))
            RevealAction(
              TextButton.icon(
                onPressed: _controller.busy
                    ? null
                    : () => _change(_controller.next),
                icon: const Icon(Icons.skip_next),
                label: Text(RoundStrings.skip),
              ),
            ),
          if (feedback != null && feedback != RoundFeedback.notSaved)
            ReadAloud(
              LessonAudio.feedback(
                solved,
                feedback == RoundFeedback.incomplete,
              ),
              compact: true,
              autoStart: true,
              autoKey: _controller.attempt,
            ),
          if (AnswerPatternText.probe(_controller.pattern) case final probe?
              when feedback == RoundFeedback.tryAgain &&
                  _controller.offersFoundation)
            OutlinedButton.icon(
              icon: const Icon(Icons.route_outlined),
              label: Text(Messages.text('Pattern_probe')),
              onPressed: _controller.busy
                  ? null
                  : () async {
                      await _controller.useFoundation();
                      if (context.mounted) {
                        await showPatternProbe(context, probe);
                      }
                    },
            ),
          if (current is TopicRoundTask &&
              _controller.helpVisible(RoundHelp.foundation))
            _notice(current.example, locale: 'de_AT')
          else if (_controller.offersFoundation && current is TopicRoundTask)
            OutlinedButton(
              onPressed: _controller.busy ? null : _controller.useFoundation,
              child: Text(RoundStrings.example),
            )
          else if (widget.openFoundation != null &&
              _controller.offersFoundation) ...[
            _notice(RoundStrings.foundationPrompt),
            OutlinedButton(
              onPressed: _controller.busy ? null : _openFoundation,
              child: Text(
                _controller.incorrect >= 4
                    ? Messages.text('Day_another')
                    : RoundStrings.foundation(widget.kind),
              ),
            ),
          ],
          if (solved) RevealAction(nextAction()),
          if (widget.linkedGoal?.call(current.id) case final goal?
              when widget.openGoal != null &&
                  (_controller.offersFoundation || solved)) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _controller.busy
                  ? null
                  : () async {
                      if (!solved) await _controller.useFoundation();
                      if (mounted) widget.openGoal!(goal);
                    },
              icon: const Icon(Icons.route_outlined),
              label: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(solved ? PathText.practiceLink : PathText.link),
                  LearningText.instruction(goal.source.goal.title),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _storyHelp(MathRoundTask task) => Column(
    children: [
      if ((task.storyFor(_controller.interestId), _controller.solved) case (
        final story?,
        false,
      ))
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: OutlinedButton.icon(
            onPressed: _controller.busy ? null : () => _openStory(story),
            icon: const Icon(Icons.short_text),
            label: Text(MathStoryText.open),
          ),
        ),
    ],
  );
  Widget _math(BuildContext context, MathRoundTask task) => Column(
    crossAxisAlignment: lessonAxis(context),
    children: [
      LearningText.instruction(
        task.taskCopy(_controller.interestId),
        style: Theme.of(context).textTheme.titleMedium,
      ),
      const SizedBox(height: 16),
      if (!widget.storyPractice ||
          !task.contexts.containsKey(_controller.interestId))
        Semantics(
          header: true,
          child: Text(
            RoundStrings.equation(
              task.first,
              task.operation.symbol,
              task.second,
            ),
            key: const ValueKey('practice-equation'),
            semanticsLabel: RoundStrings.spokenEquation(task),
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
      ReadAloud(
        lesson: true,
        RoundStrings.arithmeticSpeech(
          task,
          _controller.interestId,
          includeEquation:
              !widget.storyPractice ||
              !task.contexts.containsKey(_controller.interestId),
        ),
        autoStart: _controller.feedback == null,
        autoKey: _controller.attempt,
        key: ValueKey('math-speech-${task.id}'),
      ),
      if (widget.storyPractice) _storyHelp(task),
      _guidance(task),
      if (_ready)
        RevealAction(
          enabled: stepByStep(context),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: wideLesson(context) ? 340 : double.infinity,
            ),
            child: TextField(
              textAlign: wideLesson(context)
                  ? TextAlign.center
                  : TextAlign.start,
              key: const ValueKey('practice-answer'),
              controller: _answer,
              onChanged: (_) => _controller.editAnswer(),
              textInputAction: TextInputAction.done,
              enabled: !_controller.busy && !_controller.solved,
              style: Theme.of(context).textTheme.headlineSmall,
              decoration: InputDecoration(
                labelText: RoundStrings.answer,
                suffixIcon:
                    MediaQuery.viewInsetsOf(context).bottom > 0 &&
                        !_controller.solved
                    ? IconButton(
                        tooltip: RoundStrings.check,
                        icon: const Icon(Icons.check),
                        onPressed: _controller.busy
                            ? null
                            : () => _submit(_answer.text),
                      )
                    : null,
                filled: true,
                fillColor: Theme.of(context).colorScheme.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              autocorrect: false,
              enableSuggestions: false,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(7),
              ],
              onSubmitted: _submit,
            ),
          ),
        ),
      const SizedBox(height: 8),
    ],
  );

  Widget _reading(BuildContext context, ReadingRoundTask task) {
    final theme = Theme.of(context);
    final style = _readable
        ? DisplayTypography.readable(context)
        : theme.textTheme.bodyLarge;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: LearningText.instruction(
            task.title,
            style: theme.textTheme.titleLarge,
          ),
        ),
        Row(
          children: [
            ReadAloud(
              task.paragraphs.join(' '),
              compact: true,
              onRead: _controller.markListening,
            ),
            Expanded(child: Text(Messages.text('Listen_text'))),
          ],
        ),
        for (final paragraph in task.paragraphs)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: LearningText.instruction(paragraph, style: style),
          ),
        const SizedBox(height: 12),
        Semantics(
          header: true,
          child: LearningText.instruction(
            task.question,
            style: style?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        ReadAloud(
          '${LessonAudio.prompt} ${task.question}',
          lesson: true,
          autoStart: _controller.feedback == null,
          autoKey: _controller.attempt,
        ),
        _guidance(task),
        if (_ready) _choiceStep(context, task, style),
      ],
    );
  }

  Widget _topic(BuildContext context, TopicRoundTask task) {
    final style = Theme.of(context).textTheme.bodyLarge;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: LearningText.instruction(task.question, style: style),
        ),
        if (task.display case final display?)
          RoundTopicDisplay(key: ValueKey(task.id), display: display),
        ReadAloud(
          lesson: true,
          RoundStrings.topicSpeech(task),
          autoStart: _controller.feedback == null,
          autoKey: _controller.attempt,
          key: ValueKey('topic-speech-${task.id}'),
        ),
        _guidance(task),
        if (_ready) _choiceStep(context, task, style),
      ],
    );
  }

  Widget _choiceStep(
    BuildContext context,
    ChoiceRoundTask task,
    TextStyle? style,
  ) {
    final choices = _choices(context, task, style);
    return stepByStep(context)
        ? RevealAction(choices, fromStart: true)
        : choices;
  }

  Widget _choices(
    BuildContext context,
    ChoiceRoundTask task,
    TextStyle? style,
  ) => RadioGroup<int>(
    groupValue: _controller.choice,
    onChanged: _controller.selectChoice,
    child: Column(
      children: [
        for (final (index, choice) in task.choices.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                Expanded(
                  child: RadioListTile<int>(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    tileColor: Theme.of(context)
                        .colorScheme
                        .surfaceContainerLow,
                    selectedTileColor: Theme.of(context)
                        .colorScheme
                        .secondaryContainer,
                    selected: _controller.choice == index,
                    key: ValueKey('practice-choice-$index'),
                    value: index,
                    enabled: !_controller.busy && !_controller.solved,
                    title: LearningText.instruction(choice, style: style),
                    contentPadding: const EdgeInsetsDirectional.only(end: 12),
                  ),
                ),
                ReadAloud(
                  choice,
                  compact: true,
                  onRead: task is ReadingRoundTask
                      ? _controller.markListening
                      : null,
                ),
              ],
            ),
          ),
      ],
    ),
  );

  Widget _guidance(RoundTask task) {
    final hint = _controller.helpVisible(RoundHelp.hint);
    final visual = _controller.helpVisible(RoundHelp.visual);
    final localizedHint = HelpTranslations.resolve(
      'round.${task.id}',
      task.hint,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (task is MathRoundTask && visual) RoundMathVisual(task: task),
        if (hint) ...[
          _notice(localizedHint.text, locale: localizedHint.locale),
          if (localizedHint.locale == 'de_AT')
            ReadAloud(
              localizedHint.text,
              compact: true,
              autoStart: true,
              autoKey: _controller.attempt,
            ),
        ],
        if (_controller.helpSaveFailed) _notice(RoundStrings.helpSaveFailed),
      ],
    );
  }

  Widget _notice(String text, {String? locale}) => Semantics(
    liveRegion: true,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: locale == null ? Text(text) : LearningText(text, locale: locale),
    ),
  );

  Future<void> _openStory(MathStory story) async {
    FocusManager.instance.primaryFocus?.unfocus();
    await _controller.useStoryUnderstanding();
    if (!mounted) return;
    await Navigator.of(context).push(
      LearningPageRoute.child<void>(context, (_) => MathStoryBridge(story)),
    );
  }

  Future<void> _openFoundation() async {
    await _controller.useFoundation();
    if (mounted && _controller.task != null) {
      widget.openFoundation?.call(
        _controller.grade,
        _controller.task!.competency,
      );
    }
  }

  void _change(VoidCallback action) {
    _answer.clear();
    action();
  }
}
