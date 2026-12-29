import 'package:flutter/material.dart';

import '../controller/discovery_controller.dart';
import '../model/companion_identity.dart';
import '../model/discovery_tasks.dart';
import '../model/messages.dart';
import 'companion_panel.dart';
import 'companion_portrait.dart';
import 'companion_text.dart';
import 'discovery_inputs.dart';
import 'learning_encouragement.dart';
import 'learning_layout.dart';
import 'learning_text.dart';
import 'read_aloud.dart';

Widget discoveryGuide(
  DiscoveryController c,
  int grade, {
  bool asSheet = false,
}) {
  final task = c.task;
  return CompanionPanel(
    key: ValueKey((task, c.errors)),
    schoolGrade: grade,
    asSheet: asSheet,
    activity: switch (c.area) {
      DiscoveryArea.german => 'sentences',
      DiscoveryArea.english => 'words',
      DiscoveryArea.math => 'quantity',
      _ => 'instructions',
    },
    hint: c.errors == 0 ? task.hint : task.scaffold,
    // These optional exercises do not produce assessment events.
    onHelp: () {},
  );
}

class DiscoveryHelpButton extends StatelessWidget {
  const DiscoveryHelpButton(this.c, this.grade, {super.key});
  final DiscoveryController c;
  final int grade;

  @override
  Widget build(BuildContext context) {
    final app = CompanionScope.of(context)?.notifier;
    final id = app?.selected?.id;
    final show = app?.preferencesFor(id).showCompanion ?? true;
    final animal = id == null ? null : app?.companionFor(id)?.animal;
    return IconButton(
      key: const ValueKey('discovery-help'),
      tooltip: show ? CompanionText.open : CompanionText.openTips,
      icon: show
          ? CompanionPortrait(animal ?? CompanionAnimal.fox, size: 34)
          : const Icon(Icons.lightbulb_outline),
      onPressed: () => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        builder: (_) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: discoveryGuide(c, grade, asSheet: true),
          ),
        ),
      ),
    );
  }
}

class DiscoveryLesson extends StatelessWidget {
  const DiscoveryLesson(
    this.c, {
    required this.quiet,
    required this.grade,
    required this.nextSubject,
    super.key,
  });
  final DiscoveryController c;
  final bool quiet;
  final int grade;
  final String nextSubject;

  @override
  Widget build(BuildContext context) {
    final t = c.task;
    final theme = Theme.of(context);
    final project = c.phase == DiscoveryPhase.project;
    final solved = c.phase == DiscoveryPhase.solved;
    final retry = c.phase == DiscoveryPhase.retry;
    final prompt = project
        ? t.steps[c.step]
        : solved
        ? t.reason
        : t.question;
    final label = project
        ? Messages.text(
            'Explore_stepCount',
            values: {'n': c.step + 1, 'total': t.steps.length},
          )
        : Messages.text(
            'Explore_step',
            values: {'i': c.index + 1, 'n': c.tasks.length},
          );
    final id = (t, c.phase, c.step, c.errors);
    return LayoutBuilder(
      builder: (context, box) {
        final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
        final tight = box.maxHeight < 485 * scale || box.maxWidth < 340 * scale;
        final gap = tight ? 6.0 : 14.0;
        final style = theme.textTheme.bodyLarge;
        final question = LearningText.instruction(
          prompt,
          style: c.active
              ? style?.copyWith(fontWeight: FontWeight.bold)
              : style,
        );
        final read = ReadAloud(
          solved
              ? "${Messages.text('Trail_yes', channel: MessageChannel.instruction)} $prompt"
              : prompt,
          compact: tight,
          lesson: !tight,
          autoStart: !retry,
          autoKey: (t, c.phase, c.step, c.visit),
        );
        return Padding(
          padding: tight
              ? const EdgeInsets.symmetric(horizontal: 12, vertical: 4)
              : learningPagePadding(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Keep the choices by the prompt. When the copy needs to scroll,
              // reserve room for answers and feedback on short displays.
              Flexible(
                child: SingleChildScrollView(
                  key: ValueKey(id),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: gap,
                    children: [
                      if (retry)
                        _retry(context, t, tight)
                      else if (solved)
                        LearningEncouragement(
                          Messages.text('Trail_yes'),
                          quiet: quiet,
                          schoolGrade: grade,
                        )
                      else ...[
                        if (!tight || project)
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              label,
                              style: theme.textTheme.labelLarge,
                            ),
                          ),
                        if (!project || !tight)
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 8,
                            children: [
                              Semantics(
                                header: true,
                                child: LearningText.instruction(
                                  t.title,
                                  style: tight
                                      ? theme.textTheme.titleMedium
                                      : theme.textTheme.titleLarge,
                                ),
                              ),
                              if (c.repeat && !quiet)
                                Text(
                                  Messages.text('Explore_again'),
                                  style: theme.textTheme.labelMedium,
                                ),
                            ],
                          ),
                      ],
                      if (tight)
                        Row(
                          children: [
                            Expanded(child: question),
                            read,
                          ],
                        )
                      else ...[
                        question,
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: read,
                        ),
                      ],
                      if (t.english case final passage?)
                        _english(context, passage, t, project),
                      if (c.active && t.showMap) const DiscoveryMap(),
                      if (solved && !quiet)
                        Text(
                          Messages.text(
                            c.repeat
                                ? 'Explore_again'
                                : c.completed == c.total
                                ? 'Explore_complete'
                                : 'Explore_first',
                          ),
                          style: theme.textTheme.labelLarge,
                        ),
                      if (solved && !quiet && c.completed == c.total)
                        Text(Messages.text('Trail_newWorld')),
                    ],
                  ),
                ),
              ),
              SizedBox(height: gap),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight:
                      box.maxHeight *
                      (tight && retry && t.format == DiscoveryFormat.pair
                          ? .59
                          : tight
                          ? .68
                          : .6),
                ),
                child: SingleChildScrollView(
                  key: ValueKey(('actions', id)),
                  primary: false,
                  child: c.active
                      ? DiscoveryInputs(c, compact: tight)
                      : _actions(context, project, tight),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _retry(BuildContext context, DiscoveryTask t, bool tight) {
    final hint = c.errors == 1 ? t.hint : t.scaffold;
    final theme = Theme.of(context);
    final label = Text(
      Messages.text('Explore_retry'),
      style: theme.textTheme.labelLarge?.copyWith(
        color: theme.colorScheme.onSecondaryContainer,
      ),
    );
    final help = LearningText.instruction(
      hint,
      style: theme.textTheme.bodyMedium?.copyWith(
        height: 1.25,
        color: theme.colorScheme.onSecondaryContainer,
      ),
    );
    final read = ReadAloud(
      "${Messages.text('Explore_retry', channel: MessageChannel.instruction)} $hint",
      compact: true,
      autoStart: true,
      autoKey: (t, c.errors, c.visit),
    );
    // Compact single-choice retries put the status beside the check
    // button, leaving the full prompt area for the hint.
    return Semantics(
      liveRegion: true,
      child: LearningSurface(
        padding: EdgeInsets.all(tight ? 3 : 12),
        color: theme.colorScheme.secondaryContainer,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!tight || t.format != DiscoveryFormat.pair) label,
            Row(
              children: [
                Expanded(child: help),
                read,
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _english(
    BuildContext context,
    String passage,
    DiscoveryTask task,
    bool project,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (!project)
        ReadAloud(
          passage,
          english: true,
          key: ValueKey(('en', task)),
          playLabel: Messages.text('Explore_audio'),
          lesson: true,
        ),
      if (c.index != 0 && !task.transfer || c.transcript || !c.active)
        LearningText(
          passage,
          locale: 'en_GB',
          style: Theme.of(context).textTheme.bodyLarge,
        )
      else
        TextButton(
          onPressed: c.showText,
          child: Text(Messages.text('Explore_show')),
        ),
    ],
  );

  Widget _actions(BuildContext context, bool project, bool tight) => Column(
    crossAxisAlignment: wideLesson(context)
        ? CrossAxisAlignment.center
        : CrossAxisAlignment.stretch,
    children: [
      if (!project)
        FilledButton.icon(
          icon: const Icon(Icons.play_arrow_rounded),
          onPressed: c.project,
          label: Text(Messages.text('Explore_project')),
        ),
      if (project && !c.lastStep)
        FilledButton(
          key: const ValueKey('practice-next'),
          onPressed: () => c.moveStep(1),
          child: Text(Messages.text('Explore_more')),
        )
      else ...[
        if (!project) SizedBox(height: tight ? 6 : 12),
        OutlinedButton(
          key: const ValueKey('discovery-next'),
          onPressed: () => c.next(),
          child: Text(
            c.area == c.nextArea
                ? Messages.text('FocusSteps_next')
                : Messages.text('Trail_next', values: {'name': nextSubject}),
          ),
        ),
      ],
      if (project)
        Wrap(
          spacing: 8,
          alignment: WrapAlignment.spaceBetween,
          children: [
            if (c.step > 0)
              IconButton(
                icon: const Icon(Icons.arrow_back),
                tooltip: Messages.text('Explore_previous'),
                onPressed: () => c.moveStep(-1),
              ),
            if (!c.lastStep)
              TextButton(
                onPressed: () => c.next(skip: true),
                child: Text(Messages.text('Explore_skip')),
              ),
          ],
        ),
    ],
  );
}
