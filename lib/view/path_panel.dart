import 'focus_steps.dart';
import 'practice_sheet.dart';

import 'package:flutter/material.dart';

import '../controller/curriculum_controller.dart';
import '../controller/path_exercise_controller.dart';
import '../model/learning_path.dart';
import '../model/messages.dart';
import 'curriculum_text.dart';
import 'learning_layout.dart';
import 'learning_session_routes.dart';
import 'learning_text.dart';
import 'path_text.dart';
import 'path_language_material.dart';
import 'path_material.dart';
import 'read_aloud.dart';
import 'lesson_audio.dart';

Future<void> showPatternProbe(
  BuildContext context,
  PathQuestion question,
) async {
  final step = PathExerciseController(question: question);
  await Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => _ExercisePage(step, ownsController: true),
    ),
  );
}

class PathPanel extends StatelessWidget {
  const PathPanel(this.controller, {super.key});
  final CurriculumController controller;

  Future<void> _guide(BuildContext context, GuidedRoute route) async {
    while (context.mounted) {
      final guide = await controller.openRoute(route);
      if (guide == null) return;
      if (!context.mounted) {
        guide.dispose();
        return;
      }
      final next = await Navigator.of(context).push<bool>(
        LearningPageRoute.child<bool>(
          context,
          (_) => _ExercisePage(guide, ownsController: true),
        ),
      );
      if (!context.mounted || next != true) return;
      route = controller.routes.firstWhere((other) => other != route);
    }
  }

  @override
  Widget build(BuildContext context) {
    final routes = controller.routes;
    final primary = routes.first;
    final active =
        controller.needsStep ||
        controller.usedRoute ||
        controller.feedback == CurriculumFeedback.retry;
    final theme = Theme.of(context);
    final check = controller.transfer;
    final review = check?.correct != null;
    final showGuide = !controller.readyForTransfer || check?.correct == false;
    Widget button(GuidedRoute route) => Align(
      alignment: AlignmentDirectional.centerStart,
      child: OutlinedButton.icon(
        onPressed: controller.busy ? null : () => _guide(context, route),
        icon: Icon(
          controller.visited(route) ? Icons.replay : Icons.route_outlined,
        ),
        label: LearningText.instruction(route.title),
      ),
    );
    return LearningSurface(
      color: theme.colorScheme.surfaceContainerLowest,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (controller.routeSaveFailed)
            Semantics(liveRegion: true, child: Text(PathText.saveIssue)),
          if (showGuide && active) ...[
            Semantics(
              header: true,
              child: Text(
                controller.isFoundation(primary)
                    ? PathText.foundation
                    : PathText.tryStep,
                style: theme.textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: 6),
            Semantics(
              liveRegion: true,
              child: LearningText.selectedHelp(
                controller.needsStep || controller.usedRoute
                    ? PathText.switchTip
                    : PathText.tip,
              ),
            ),
            const SizedBox(height: 10),
            button(primary),
          ],
          if (showGuide)
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              childrenPadding: const EdgeInsets.only(bottom: 10),
              leading: const Icon(Icons.alt_route_rounded),
              title: Text(active ? PathText.more : PathText.learn),
              children: [
                if (!active) ...[
                  LearningText.selectedHelp(PathText.tip),
                  const SizedBox(height: 10),
                ],
                if (controller.bridgeRoute case final other?) ...[
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(Messages.text('PathText_bridge')),
                  ),
                  button(other),
                  const SizedBox(height: 16),
                ],
                for (final route in routes.skip(active ? 1 : 0)) ...[
                  if (controller.isFoundation(route))
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(PathText.foundation),
                    ),
                  button(route),
                  const SizedBox(height: 8),
                ],
              ],
            ),
          if (check != null) ...[
            FilledButton.tonalIcon(
              onPressed: () => Navigator.of(context).push(
                LearningPageRoute.child<void>(
                  context,
                  (_) => _ExercisePage(check),
                ),
              ),
              icon: Icon(
                review
                    ? Icons.visibility_outlined
                    : Icons.arrow_forward_rounded,
              ),
              label: Text(review ? PathText.transferReview : PathText.transfer),
            ),
            if (controller.solved)
              TextButton(
                onPressed: controller.restartTask,
                child: Text(PathText.repeat),
              ),
          ],
        ],
      ),
    );
  }
}

class _ExercisePage extends StatefulWidget {
  const _ExercisePage(this.controller, {this.ownsController = false});
  final PathExerciseController controller;
  final bool ownsController;
  @override
  State<_ExercisePage> createState() => _ExercisePageState();
}

class _ExercisePageState extends State<_ExercisePage> {
  PathQuestion? _revealed;
  final _feedback = GlobalKey();

  @override
  void dispose() {
    if (widget.ownsController) widget.controller.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    await widget.controller.check();
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_feedback.currentContext case final target?) {
        Scrollable.ensureVisible(target, alignment: .25);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final route = ctrl.route;
    final theme = Theme.of(context);

    return ListenableBuilder(
      listenable: ctrl,
      builder: (context, _) {
        final question = ctrl.current;
        final ready =
            !stepByStep(context) ||
            _revealed == question ||
            ctrl.selection != null ||
            ctrl.correct != null;
        final reading = ctrl.source?.goal.reading == true && route == null;
        return PopScope(
          canPop: !ctrl.busy,
          child: Scaffold(
            appBar: AppBar(
              title: Text(
                ctrl.reason != null ? PathText.apply : PathText.explain,
              ),
            ),
            body: PracticeSheet(
              width: 680,
              child: ListView(
                shrinkWrap: true,
                key: ValueKey(question),
                padding: learningPagePadding(context),
                children: [
                  if (ctrl.linkPrompt case final link?) ...[
                    LearningText.instruction(
                      link,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 14),
                  ],
                  if (route != null) ...[
                    Semantics(
                      header: true,
                      child: LearningText.instruction(
                        route.title,
                        style: theme.textTheme.headlineSmall,
                      ),
                    ),
                    const SizedBox(height: 14),
                    LearningSurface(
                      color: theme.colorScheme.secondaryContainer,
                      child: LearningText.instruction(
                        route.model,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.onSecondaryContainer,
                          height: 1.6,
                        ),
                      ),
                    ),
                    if (ctrl.source case final source?) ...[
                      const SizedBox(height: 12),
                      if (source.goal.id.startsWith('M'))
                        PathMaterial(
                          goalId: source.goal.id,
                          routeIndex: source.routes.indexOf(route),
                        )
                      else
                        PathLanguageMaterial(
                          goalId: source.goal.id,
                          routeIndex: source.routes.indexOf(route),
                        ),
                    ],
                  ] else if (ctrl.initialChoice case final choice?) ...[
                    Semantics(
                      header: true,
                      liveRegion: true,
                      child: Text(
                        PathText.reason,
                        style: theme.textTheme.headlineSmall,
                      ),
                    ),
                    const SizedBox(height: 10),
                    LearningText.instruction(ctrl.question.prompt),
                    const SizedBox(height: 8),
                    Text(PathText.original),
                    LearningText.instruction(
                      choice,
                      style: theme.textTheme.titleMedium,
                    ),
                  ] else
                    LearningText.selectedHelp(PathText.think),
                  const SizedBox(height: 18),
                  Semantics(
                    header: true,
                    child: LearningText.instruction(
                      question.prompt,
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  if (reading && ctrl.correct == null)
                    ReadAloud(
                      LessonAudio.prompt,
                      autoStart: true,
                      compact: true,
                      autoKey: question,
                    ),
                  ReadAloud(
                    [
                      if (ctrl.linkPrompt case final link?) link,
                      if (route != null) route.model,
                      if (ctrl.initialChoice case final choice?) ...[
                        ctrl.question.prompt,
                        choice,
                      ],
                      question.prompt,
                      if (ready) ...ctrl.options,
                    ].join('. '),
                    lesson: true,
                    autoStart: !reading && ctrl.correct == null,
                    autoKey: question,
                    onRead: reading ? ctrl.hearReading : null,
                  ),
                  const SizedBox(height: 8),
                  if (!ready)
                    StartStep(() => setState(() => _revealed = question))
                  else ...[
                    RadioGroup<String>(
                      groupValue: ctrl.selection,
                      onChanged: ctrl.select,
                      child: Column(
                        children: [
                          for (final option in ctrl.options)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: LearningSurface(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 4,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: RadioListTile<String>(
                                        value: option,
                                        enabled: ctrl.editable,
                                        title: LearningText.instruction(option),
                                      ),
                                    ),
                                    ReadAloud(
                                      option,
                                      compact: true,
                                      onRead: reading ? ctrl.hearReading : null,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (ctrl.failed)
                      Semantics(
                        key: _feedback,
                        liveRegion: true,
                        child: Text(
                          CurriculumText.feedback(
                            CurriculumFeedback.writeFailed,
                          ),
                        ),
                      ),
                    if (ctrl.correct case final correct?) ...[
                      LearningSurface(
                        key: _feedback,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Semantics(
                              liveRegion: true,
                              header: true,
                              child: Text(
                                correct
                                    ? PathText.correct
                                    : ctrl.reason == null
                                    ? PathText.wrong
                                    : ctrl.mainAnswerMatches
                                    ? PathText.answerFits
                                    : ctrl.reasonMatches
                                    ? PathText.reasonFits
                                    : PathText.wrong,
                                style: theme.textTheme.titleMedium,
                              ),
                            ),
                            const SizedBox(height: 8),
                            if (ctrl.reason != null) ...[
                              LearningText.instruction(
                                ctrl.question.answer,
                                style: theme.textTheme.titleMedium,
                              ),
                              LearningText.instruction(
                                ctrl.question.explanation,
                              ),
                              const SizedBox(height: 10),
                            ],
                            if (!correct || ctrl.reason != null) ...[
                              LearningText.instruction(
                                question.answer,
                                style: theme.textTheme.titleMedium,
                              ),
                              const SizedBox(height: 6),
                            ],
                            LearningText.instruction(
                              question.explanation,
                              style: theme.textTheme.bodyLarge,
                            ),
                            ReadAloud(
                              [
                                if (ctrl.reason != null) ...[
                                  ctrl.question.answer,
                                  ctrl.question.explanation,
                                ],
                                question.answer,
                                question.explanation,
                              ].join(' '),
                              autoStart: true,
                              lesson: true,
                              autoKey: ctrl.attempt,
                            ),
                          ],
                        ),
                      ),
                      if (ctrl.reflection case final reflection?) ...[
                        const SizedBox(height: 18),
                        Semantics(
                          header: true,
                          child: Text(
                            PathText.reflect,
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                        const SizedBox(height: 6),
                        LearningText.instruction(
                          reflection,
                          style: theme.textTheme.bodyLarge,
                        ),
                        ReadAloud(reflection, lesson: true),
                      ],
                      if (!correct && route != null)
                        OutlinedButton(
                          onPressed: () => Navigator.of(context).pop(true),
                          child: Text(PathText.swap),
                        ),
                    ] else
                      FilledButton(
                        onPressed: ctrl.selection == null || ctrl.busy
                            ? null
                            : _check,
                        child: Text(
                          ctrl.needsReason
                              ? PathText.chooseReason
                              : PathText.check,
                        ),
                      ),
                  ],
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: ctrl.busy
                        ? null
                        : () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_rounded),
                    label: Text(PathText.returnTask),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
