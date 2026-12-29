import '../model/open_task_review.dart';
import 'focus_steps.dart';
import 'lesson_scene.dart';
import 'storybook.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controller/curriculum_controller.dart';
import '../model/curriculum.dart';
import '../model/learning_path.dart';
import 'path_panel.dart';
import 'path_text.dart';
import '../model/help_translations.dart';
import '../model/messages.dart';
import 'curriculum_text.dart';
import 'companion_panel.dart';
import 'early_story_picture.dart';
import 'learning_encouragement.dart';
import 'learning_layout.dart';
import 'learning_text.dart';
import 'read_aloud.dart';
import 'lesson_audio.dart';
import 'workshop_strings.dart';

class CurriculumPage extends StatefulWidget {
  const CurriculumPage({
    required this.controller,
    this.focused = false,
    this.openSuggestion,
    this.buildVisual,
    this.schoolGrade = 1,
    this.quietSuccess = false,
    super.key,
  });

  final CurriculumController controller;
  final bool focused;
  final Future<void> Function(PathSuggestion)? openSuggestion;
  final int schoolGrade;
  final bool quietSuccess;
  final Widget Function(String)? buildVisual;

  @override
  State<CurriculumPage> createState() => _CurriculumPageState();
}

class _CurriculumPageState extends State<CurriculumPage> {
  late final _controller = widget.controller;
  late bool _inLesson = widget.focused;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _controller,
    builder: (context, _) => PopScope(
      canPop: !_inLesson || (widget.focused && !_controller.busy),
      onPopInvokedWithResult: (popped, _) {
        if (!popped && _inLesson && !widget.focused && !_controller.busy) {
          setState(() => _inLesson = false);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          flexibleSpace: _inLesson ? null : const ForestCanopy(),
          title: Text(CurriculumText.title(_controller.catalog.subject)),
          leading: _inLesson && !widget.focused
              ? BackButton(
                  onPressed: _controller.busy
                      ? null
                      : () => setState(() => _inLesson = false),
                )
              : null,
        ),
        body: _inLesson && _controller.goal != null
            ? LessonScene(child: _lesson(context))
            : SafeArea(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: _overview(context),
                  ),
                ),
              ),
      ),
    ),
  );

  Widget _overview(BuildContext context) {
    final theme = Theme.of(context);
    final grouped = <String, List<CurriculumGoal>>{};
    for (final goal in _controller.catalog.goals.where(
      (goal) => goal.grade == _controller.grade,
    )) {
      grouped.putIfAbsent(goal.area, () => []).add(goal);
    }
    return ListView(
      key: const ValueKey('curriculum-topics'),
      padding: learningPagePadding(context),
      children: [
        Semantics(
          header: true,
          child: Text(
            CurriculumText.pick,
            style: theme.textTheme.headlineSmall,
          ),
        ),
        const SizedBox(height: 14),
        StoryChoice<int>(
          label: CurriculumText.grade,
          current: _controller.grade,
          values: _controller.catalog.grades,
          title: CurriculumText.gradeOption,
          onChanged: _controller.selectGrade,
        ),
        if (_controller.suggestion case final choice?
            when widget.openSuggestion != null) ...[
          const SizedBox(height: 14),
          LearningSurface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    choice.recall ? PathText.recall : PathText.recommend,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                const SizedBox(height: 8),
                LearningText.instruction(
                  choice.goal.title,
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () async {
                    await widget.openSuggestion!(choice);
                    if (mounted) setState(() {});
                  },
                  icon: const Icon(Icons.route_outlined),
                  label: Text(PathText.practise),
                ),
              ],
            ),
          ),
        ],
        if (_controller.goal != null) ...[
          const SizedBox(height: 14),
          FilledButton.tonalIcon(
            onPressed: () => setState(() => _inLesson = true),
            icon: const Icon(Icons.play_arrow_rounded),
            label: Text(CurriculumText.resume),
          ),
        ],
        const SizedBox(height: 18),
        for (final (index, group) in grouped.entries.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: LearningSurface(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
              child: ExpansionTile(
                key: ValueKey('curriculum-${_controller.grade}-${group.key}'),
                initiallyExpanded: index == 0,
                title: Row(
                  children: [
                    Expanded(
                      child: LearningText.instruction(
                        group.key,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    ReadAloud(group.key, compact: true),
                  ],
                ),
                children: [
                  for (final goal in group.value)
                    ListTile(
                      key: ValueKey(goal.id),
                      title: LearningText.instruction(goal.title),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ReadAloud(goal.title, compact: true),
                          const Icon(Icons.chevron_right),
                        ],
                      ),
                      onTap: () {
                        _controller.selectGoal(goal);
                        setState(() => _inLesson = true);
                      },
                    ),
                ],
              ),
            ),
          ),
        if (grouped.isEmpty) Text(CurriculumText.empty),
      ],
    );
  }

  Widget _lesson(BuildContext context) {
    final goal = _controller.goal!;
    final index = _controller.index;
    final hint = _taskHint(_controller);
    return LessonFrame(
      width: 720,
      guide:
          _controller.needsStep && !_controller.solved && hint.text.isNotEmpty
          ? CompanionPanel(
              key: ValueKey(_controller.attempt),
              activity: goal.reading
                  ? 'reading'
                  : _controller.goal!.id.startsWith('M')
                  ? 'quantity'
                  : 'words',
              hint: hint.text,
              hintLocale: hint.locale,
              schoolGrade: widget.schoolGrade,
              onHelp: _controller.useCompanion,
            )
          : null,
      lesson: ListView(
        shrinkWrap: true,
        key: ValueKey(goal.taskId(index)),
        padding: learningPagePadding(context),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          Semantics(
            header: true,
            child: LearningText.instruction(
              goal.title,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          const SizedBox(height: 6),
          Text(CurriculumText.progress(index, goal.tasks.length)),
          const SizedBox(height: 14),
          _CurriculumActivity(
            key: ValueKey('activity-${_controller.attempt}'),
            controller: _controller,
            buildVisual: widget.buildVisual,
            schoolGrade: widget.schoolGrade,
            quietSuccess: widget.quietSuccess,
          ),
          if (_controller.path != null) ...[
            const SizedBox(height: 16),
            PathPanel(_controller),
          ],
          const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              if (index > 0)
                TextButton(
                  onPressed: _controller.busy
                      ? null
                      : () => _controller.selectTask(index - 1),
                  child: Text(CurriculumText.previous),
                ),
              if (index + 1 < goal.tasks.length)
                FilledButton.tonalIcon(
                  icon: const Icon(Icons.arrow_forward_rounded),
                  onPressed: _controller.busy
                      ? null
                      : () => _controller.selectTask(index + 1),
                  label: Text(CurriculumText.next),
                ),
              if (widget.focused)
                TextButton(
                  onPressed: _controller.busy
                      ? null
                      : () => Navigator.of(context).pop(),
                  child: Text(PathText.returnTask),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

LocalizedHelp _taskHint(CurriculumController controller) {
  final task = controller.task!;
  return task.hintTr != null && Messages.help == 'tr_TR'
      ? (text: task.hintTr!, locale: 'tr_TR')
      : HelpTranslations.resolve(
          '${controller.goal!.id}.${controller.index + 1}',
          task.hint,
        );
}

class _CurriculumActivity extends StatefulWidget {
  const _CurriculumActivity({
    required this.controller,
    this.buildVisual,
    required this.schoolGrade,
    required this.quietSuccess,
    super.key,
  });

  final CurriculumController controller;
  final int schoolGrade;
  final bool quietSuccess;
  final Widget Function(String)? buildVisual;

  @override
  State<_CurriculumActivity> createState() => _CurriculumActivityState();
}

class _CurriculumActivityState extends State<_CurriculumActivity>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive =>
      widget.controller.task?.kind == CurriculumTaskKind.writing;
  bool _ready = false;
  late final _number = TextEditingController(text: widget.controller.input);

  @override
  void dispose() {
    _number.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final controller = widget.controller;
    final task = controller.task!;
    final hint = _taskHint(controller);
    final theme = Theme.of(context);
    final feedback = controller.feedback;
    final canEdit = !controller.busy && !controller.solved;
    final reading = controller.goal!.reading;
    final reveal =
        _ready ||
        feedback != null ||
        controller.input.isNotEmpty ||
        controller.order.isNotEmpty ||
        SpeechScope.of(context)?.preferences.focusSteps != true;
    final material = [
      if (task.context case final passage?) passage,
      ...task.cards,
    ].join('. ');
    final choices = task.kind == CurriculumTaskKind.order
        ? controller.orderTiles
        : task.options;
    final showReading = reading && material.isNotEmpty;
    final instruction = [
      if (!reading && material.isNotEmpty) material,
      if (showReading) LessonAudio.prompt,
      task.prompt,
      if (!reveal) LessonAudio.focus,
      if (reveal && !_ready && task.closed) LessonAudio.action(task.kind),
      if (reveal && !_ready && !reading) ...choices,
    ].join('. ');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (task.context case final passage?
              when passage.trim().isNotEmpty) ...[
            LearningSurface(
              color: theme.colorScheme.surface,
              child: LearningText.instruction(
                passage,
                style: theme.textTheme.bodyLarge,
              ),
            ),
            const SizedBox(height: 14),
          ],
          Semantics(
            header: true,
            child: LearningText.instruction(
              task.prompt,
              style: theme.textTheme.titleLarge,
            ),
          ),
          const SizedBox(height: 8),
          ReadAloud(
            instruction,
            lesson: true,
            autoStart: feedback == null && !_ready,
            autoKey: (controller.attempt, reveal),
          ),
          if (showReading)
            Row(
              children: [
                ReadAloud(
                  material,
                  compact: true,
                  onRead: controller.hearReading,
                ),
                Expanded(child: Text(Messages.text('Listen_text'))),
              ],
            ),
          if (EarlyStoryPicture.forTask(
                controller.goal!.taskId(controller.index),
              )
              case final picture?) ...[
            const SizedBox(height: 12),
            picture,
          ],
          if (task.cards.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final card in task.cards)
                  LearningSurface(
                    color: theme.colorScheme.secondaryContainer,
                    child: LearningText.instruction(
                      card,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.onSecondaryContainer,
                      ),
                    ),
                  ),
              ],
            ),
          ],
          if (task.visual case final spec?
              when spec.isNotEmpty && widget.buildVisual != null) ...[
            const SizedBox(height: 10),
            widget.buildVisual!(spec),
          ],
          const SizedBox(height: 14),
          if (!reveal)
            FilledButton.icon(
              onPressed: () => setState(() => _ready = true),
              icon: const Icon(Icons.arrow_forward_rounded),
              label: Text(Messages.text('Listen_continue')),
            )
          else ...[
            if (_ready && task.closed)
              ReadAloud(
                [
                  LessonAudio.action(task.kind),
                  if (!reading) ...choices,
                ].join('. '),
                compact: true,
                autoStart: feedback == null,
                autoKey: controller.attempt,
              ),
            switch (task.kind) {
              CurriculumTaskKind.choice => RadioGroup<String>(
                groupValue: controller.input,
                onChanged: (choice) {
                  if (choice != null) controller.setInput(choice);
                },
                child: Column(
                  children: [
                    for (final choice in task.options)
                      Row(
                        children: [
                          Expanded(
                            child: RadioListTile<String>(
                              value: choice,
                              enabled: canEdit,
                              title: LearningText.instruction(choice),
                            ),
                          ),
                          ReadAloud(
                            choice,
                            compact: true,
                            onRead: reading ? controller.hearReading : null,
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              CurriculumTaskKind.number => TextField(
                controller: _number,
                enabled: canEdit,
                inputFormatters: [
                  TextInputFormatter.withFunction(
                    (old, next) =>
                        CurriculumTask.validNumberDraft(next.text) ? next : old,
                  ),
                ],
                keyboardType: const TextInputType.numberWithOptions(
                  signed: true,
                ),
                decoration: InputDecoration(
                  labelText: CurriculumText.answer,
                  border: OutlineInputBorder(),
                ),
                onChanged: controller.setInput,
                onSubmitted: (_) => controller.submit(),
              ),
              CurriculumTaskKind.order => _order(canEdit),
              CurriculumTaskKind.work ||
              CurriculumTaskKind.writing => _openTask(task),
            },
            if (feedback != null) ...[
              const SizedBox(height: 8),
              if (controller.solved)
                RevealAction(
                  LearningEncouragement(
                    CurriculumText.feedback(feedback),
                    schoolGrade: widget.schoolGrade,
                    quiet: widget.quietSuccess,
                  ),
                )
              else
                Semantics(
                  liveRegion: true,
                  child: RevealAction(Text(CurriculumText.feedback(feedback))),
                ),
            ],
            if (feedback != null && feedback != CurriculumFeedback.writeFailed)
              ReadAloud(
                LessonAudio.feedback(
                  controller.solved,
                  feedback == CurriculumFeedback.incomplete,
                  controller.solved ? task.explanation : null,
                ),
                compact: true,
                autoStart: true,
                autoKey: controller.attempt,
              ),
            if (controller.solved && task.explanation.trim().isNotEmpty)
              LearningText.instruction(task.explanation),
            if (canEdit) ...[
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (task.closed)
                    FilledButton.icon(
                      icon: const Icon(Icons.check_rounded),
                      onPressed: controller.submit,
                      label: Text(CurriculumText.check),
                    ),
                  if (hint.text.trim().isNotEmpty &&
                      (!controller.needsStep || controller.hintOpen))
                    OutlinedButton.icon(
                      onPressed: controller.toggleHint,
                      icon: const Icon(Icons.lightbulb_outline),
                      label: LearningText.selectedHelp(
                        controller.hintOpen
                            ? CurriculumText.hideHint
                            : CurriculumText.hint,
                      ),
                    ),
                ],
              ),
              if (controller.hintOpen) ...[
                const SizedBox(height: 8),
                Semantics(liveRegion: true, child: LearningText.help(hint)),
                if (hint.locale == 'de_AT')
                  ReadAloud(
                    hint.text,
                    compact: true,
                    autoStart: true,
                    autoKey: controller.attempt,
                  ),
              ],
            ],
          ],
        ],
      ),
    );
  }

  Widget _order(bool canEdit) {
    final controller = widget.controller;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final option in controller.orderTiles)
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  OutlinedButton(
                    onPressed: canEdit && !controller.order.contains(option)
                        ? () => controller.toggleTile(option)
                        : null,
                    child: LearningText.instructionAction(
                      option,
                      actionLabel: WorkshopStrings.addTile(option),
                      instruction: option,
                    ),
                  ),
                  ReadAloud(
                    option,
                    compact: true,
                    onRead: controller.goal!.reading
                        ? controller.hearReading
                        : null,
                  ),
                ],
              ),
          ],
        ),
        const SizedBox(height: 12),
        Semantics(
          header: true,
          liveRegion: true,
          attributedValue: controller.order.isEmpty
              ? null
              : LearningText.instructionLabel(controller.order.join('. ')),
          child: Text(
            CurriculumText.order,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        if (controller.order.isEmpty)
          Text(CurriculumText.orderChoose)
        else ...[
          if (canEdit) Text(CurriculumText.reorder),
          for (final (index, option) in controller.order.indexed)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: canEdit ? () => controller.toggleTile(option) : null,
                icon: Icon(canEdit ? Icons.close_rounded : Icons.check_rounded),
                label: canEdit
                    ? LearningText.instructionAction(
                        '${index + 1}. $option',
                        actionLabel:
                            '${index + 1}. ${WorkshopStrings.removeTile(option)}',
                        instruction: option,
                      )
                    : LearningText.instruction('${index + 1}. $option'),
              ),
            ),
        ],
      ],
    );
  }

  Widget _openTask(CurriculumTask task) {
    final controller = widget.controller;
    final review =
        openTaskReview['${controller.goal!.id}.${controller.index + 1}'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (task.kind == CurriculumTaskKind.writing) ...[
          Text(CurriculumText.writingPrivacy),
          const SizedBox(height: 10),
          TextField(
            maxLength: 900,
            maxLengthEnforcement: MaxLengthEnforcement.enforced,
            minLines: 3,
            maxLines: 8,
            enableIMEPersonalizedLearning: false,
            enableSuggestions: false,
            autocorrect: false,
            decoration: InputDecoration(
              labelText: CurriculumText.writing,
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
        ],
        Text(
          CurriculumText.checklist,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        for (final (index, step) in task.steps.indexed)
          Row(
            children: [
              Expanded(
                child: CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: LearningText.instruction(step),
                  value: controller.checked(index),
                  onChanged: (value) =>
                      controller.setChecked(index, value ?? false),
                ),
              ),
              ReadAloud(step, compact: true),
            ],
          ),
        if (task.explanation.trim().isNotEmpty)
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: Text(CurriculumText.selfCheck),
            children: [
              if (review != null)
                Row(
                  children: [
                    Expanded(
                      child: LearningText.instruction(
                        review,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    ReadAloud(review, compact: true),
                  ],
                ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: LearningText.instruction(task.explanation),
              ),
            ],
          ),
      ],
    );
  }
}
