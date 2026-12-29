import 'package:flutter/material.dart';

import '../model/app_text.dart';
import '../model/report_overview.dart';
import 'overview_text.dart';
import '../model/answer_pattern_text.dart';
import '../model/learning_observation.dart';
import '../model/learning_progress.dart';
import '../model/messages.dart';
import '../model/practice_catalog.dart';

abstract final class ReportText {
  static const _competencyKeys = {
    'quantity': 'ReportText_competency_quantity',
    'language.listening.comprehension':
        'ReportText_competency_language_listening_comprehension',
    'decomposition': 'ReportText_competency_decomposition',
    'bundling': 'ReportText_competency_bundling',
    'unbundling': 'ReportText_competency_unbundling',
    'place-value': 'ReportText_competency_place_value',
    'round.math.addition': 'ReportText_competency_round_math_addition',
    'round.math.subtraction': 'ReportText_competency_round_math_subtraction',
    'round.math.multiplication':
        'ReportText_competency_round_math_multiplication',
    'round.math.division': 'ReportText_competency_round_math_division',
    'round.math.measurement': 'ReportText_competency_round_math_measurement',
    'round.math.geometry': 'ReportText_competency_round_math_geometry',
    'round.math.data': 'ReportText_competency_round_math_data',
    'round.reading.detail': 'ReportText_competency_round_reading_detail',
    'round.reading.sequence': 'ReportText_competency_round_reading_sequence',
    'round.reading.inference': 'ReportText_competency_round_reading_inference',
    'round.reading.purpose': 'ReportText_competency_round_reading_purpose',
    'language.grapheme.recognition':
        'ReportText_competency_language_grapheme_recognition',
    'language.syllable.segmentation':
        'ReportText_competency_language_syllable_segmentation',
    'language.word.formation': 'ReportText_competency_language_word_formation',
    'language.vocabulary.comprehension':
        'ReportText_competency_language_vocabulary_comprehension',
    'language.sentence.formation':
        'ReportText_competency_language_sentence_formation',
    'language.instruction.sequencing':
        'ReportText_competency_language_instruction_sequencing',
    'language.reading.comprehension':
        'ReportText_competency_language_reading_comprehension',
    'language.spelling.strategies':
        'ReportText_competency_language_spelling_strategies',
    'language.grammar.word_classes':
        'ReportText_competency_language_grammar_word_classes',
    'language.story.sequencing':
        'ReportText_competency_language_story_sequencing',
    'language.sound.comparison':
        'ReportText_competency_language_sound_comparison',
    'number.neighbors': 'ReportText_competency_number_neighbors',
    'number.compare': 'ReportText_competency_number_compare',
    'number.sequence': 'ReportText_competency_number_sequence',
    'number.round-boundary': 'ReportText_competency_number_round_boundary',
  };

  static Map<String, String> competencyLabels(
    Map<String, String> fallback, {
    MessageChannel channel = MessageChannel.guardian,
  }) => {
    ...fallback,
    for (final MapEntry(key: id, value: key) in _competencyKeys.entries)
      id: Messages.text(key, channel: channel),
  };

  static Map<ProgressLevel, String> get levels => {
    ProgressLevel.notAssessed: Messages.text(
      'ReportText_levels_notAssessed',
      channel: MessageChannel.guardian,
    ),
    ProgressLevel.exploring: Messages.text(
      'ReportText_levels_exploring',
      channel: MessageChannel.guardian,
    ),
    ProgressLevel.emerging: Messages.text(
      'ReportText_levels_emerging',
      channel: MessageChannel.guardian,
    ),
    ProgressLevel.developing: Messages.text(
      'ReportText_levels_developing',
      channel: MessageChannel.guardian,
    ),
    ProgressLevel.withSupport: Messages.text(
      'ReportText_levels_withSupport',
      channel: MessageChannel.guardian,
    ),
    ProgressLevel.independent: Messages.text(
      'ReportText_levels_independent',
      channel: MessageChannel.guardian,
    ),
    ProgressLevel.consolidated: Messages.text(
      'ReportText_levels_consolidated',
      channel: MessageChannel.guardian,
    ),
    ProgressLevel.transfer: Messages.text(
      'ReportText_levels_transfer',
      channel: MessageChannel.guardian,
    ),
  };
  static Map<String, String> get helps => {
    'hint': Messages.text(
      'ReportText_helps_hint',
      channel: MessageChannel.guardian,
    ),
    'visual': Messages.text(
      'ReportText_helps_visual',
      channel: MessageChannel.guardian,
    ),
    'example': Messages.text(
      'ReportText_helps_example',
      channel: MessageChannel.guardian,
    ),
    'bridge': Messages.text(
      'ReportText_helps_bridge',
      channel: MessageChannel.guardian,
    ),
    'foundation': Messages.text(
      'ReportText_helps_foundation',
      channel: MessageChannel.guardian,
    ),
    'companion': Messages.text(
      'ReportText_helps_companion',
      channel: MessageChannel.guardian,
    ),
    'storyUnderstanding': Messages.text(
      'ReportText_helps_storyUnderstanding',
      channel: MessageChannel.guardian,
    ),
  };
  static Map<HelpUse, String> get usage => {
    HelpUse.none: Messages.text(
      'ReportText_usage_none',
      channel: MessageChannel.guardian,
    ),
    HelpUse.opened: Messages.text(
      'ReportText_usage_opened',
      channel: MessageChannel.guardian,
    ),
    HelpUse.answered: Messages.text(
      'ReportText_usage_answered',
      channel: MessageChannel.guardian,
    ),
  };
  static String get explanation =>
      Messages.text('ReportText_explanation', channel: MessageChannel.guardian);
  static String get helpTitle =>
      Messages.text('ReportText_helpTitle', channel: MessageChannel.guardian);
  static String get limited =>
      Messages.text('ReportText_limited', channel: MessageChannel.guardian);
  static String get missing =>
      Messages.text('ReportText_missing', channel: MessageChannel.guardian);
  static String get reversal =>
      Messages.text('ReportText_reversal', channel: MessageChannel.guardian);
  static String get old =>
      Messages.text('ReportText_old', channel: MessageChannel.guardian);
  static String get history =>
      Messages.text('ReportText_history', channel: MessageChannel.guardian);
  static String get today =>
      Messages.text('ReportText_today', channel: MessageChannel.guardian);
  static String get longTerm =>
      Messages.text('ReportText_longTerm', channel: MessageChannel.guardian);
  static String get development =>
      Messages.text('ReportText_development', channel: MessageChannel.guardian);
  static String get strengths =>
      Messages.text('ReportText_strengths', channel: MessageChannel.guardian);
  static String get focus =>
      Messages.text('ReportText_focus', channel: MessageChannel.guardian);
  static String get practiceTopics => Messages.text(
    'ReportText_practiceTopics',
    channel: MessageChannel.guardian,
  );
  static String get choosePractice => Messages.text(
    'ReportText_choosePractice',
    channel: MessageChannel.guardian,
  );
  static String get crossing =>
      Messages.text('ReportText_crossing', channel: MessageChannel.guardian);
  static String get stories =>
      Messages.text('ReportText_stories', channel: MessageChannel.guardian);
  static String get evidence =>
      Messages.text('ReportText_evidence', channel: MessageChannel.guardian);
  static String get pauseAssistance => Messages.text(
    'ReportText_pauseAssistance',
    channel: MessageChannel.guardian,
  );
  static String supportIdea(String id) => switch (id) {
    'place-value' || 'bundling' || 'unbundling' => OverviewText.place,
    'round.math.addition' => OverviewText.add,
    'round.math.multiplication' => OverviewText.times,
    'round.math.division' => OverviewText.divide,
    PracticeCatalog.crossing => Messages.text(
      'ReportText_supportIdea_crossing',
      channel: MessageChannel.guardian,
    ),
    PracticeCatalog.stories => Messages.text(
      'ReportText_supportIdea_stories',
      channel: MessageChannel.guardian,
    ),
    PracticeCatalog.subtraction => Messages.text(
      'ReportText_supportIdea_subtraction',
      channel: MessageChannel.guardian,
    ),
    'round.reading.sequence' => Messages.text(
      'ReportText_supportIdea_sequence',
      channel: MessageChannel.guardian,
    ),
    'round.reading.detail' ||
    'round.reading.inference' ||
    'round.reading.purpose' => Messages.text(
      'ReportText_supportIdea_purpose',
      channel: MessageChannel.guardian,
    ),
    _ => pauseAssistance,
  };
  static String get transferPending => Messages.text(
    'ReportText_transferPending',
    channel: MessageChannel.guardian,
  );
  static String get revisitPending => Messages.text(
    'ReportText_revisitPending',
    channel: MessageChannel.guardian,
  );
  static String revisits(int count) => Messages.text(
    'ReportText_revisits',
    values: {'count': count},
    channel: MessageChannel.guardian,
  );
  static String transfer(int solved, int total) => Messages.text(
    'ReportText_transfer',
    values: {'solved': solved, 'total': total},
    channel: MessageChannel.guardian,
  );
  static String repeated(RepeatedDifficulty difficulty) => Messages.text(
    'ReportText_repeated',
    values: {
      'length': difficulty.tasks.length,
      'sample': difficulty.sample,
      'length2': difficulty.days.length,
    },
    channel: MessageChannel.guardian,
  );
  static String period(int total, int independent, int supported, int wrong) =>
      Messages.text(
        'ReportText_period',
        values: {
          'total': total,
          'independent': independent,
          'supported': supported,
          'wrong': wrong,
        },
        channel: MessageChannel.guardian,
      );
  static String get noActivityToday => Messages.text(
    'ReportText_noActivityToday',
    channel: MessageChannel.guardian,
  );
  static String dailyTasks(int count) => count == 1
      ? Messages.text('ReportText_dailyTasks', channel: MessageChannel.guardian)
      : Messages.text(
          'ReportText_dailyTasks_2',
          values: {'count': count},
          channel: MessageChannel.guardian,
        );
  static String dailyIndependent(int count) => Messages.text(
    'ReportText_dailyIndependent',
    values: {'count': count},
    channel: MessageChannel.guardian,
  );
  static String dailyAssisted(int count) => Messages.text(
    'ReportText_dailyAssisted',
    values: {'count': count},
    channel: MessageChannel.guardian,
  );
  static String summary(LearningProgress p) => Messages.text(
    'ReportText_summary',
    values: {
      'length': p.practiceAnswers.length,
      'assisted': p.practiceAnswers.where((e) => e.supported).length,
      'length2': p.practiceTasks.length,
      'length3': p.practiceDays.length,
      'length4': p.practiceViews.length,
    },
    channel: MessageChannel.guardian,
  );
  static String breaks(LearningProgress p) => Messages.text(
    'ReportText_breaks',
    values: {'pauses': p.pauses, 'skipped': p.skipped},
    channel: MessageChannel.guardian,
  );
}

class ProgressReport extends StatelessWidget {
  const ProgressReport({
    super.key,
    required this.events,
    required this.competencies,
    required this.rules,
    required this.labels,
    this.crossingTasks = const {},
    this.onPractice,
    this.canPractice,
  });
  final List<LearningObservation> events;
  final Map<String, String> competencies, labels;
  final ProgressRules rules;
  final Set<String> crossingTasks;
  final ValueChanged<String>? onPractice;
  final bool Function(String)? canPractice;

  @override
  Widget build(BuildContext context) {
    final groups = <String, List<LearningObservation>>{};
    final byTask = <String, List<LearningObservation>>{};
    for (final e in events) {
      (groups[e.competency] ??= []).add(e);
      (byTask[e.taskId] ??= []).add(e);
    }
    final summaries = {
      for (final entry in groups.entries)
        entry.key: LearningProgress(entry.value, rules),
    };
    final subtraction = groups[PracticeCatalog.subtraction] ?? const [];
    final variants = {
      PracticeCatalog.crossing: LearningProgress(
        subtraction.where((event) => crossingTasks.contains(event.taskId)),
        rules,
      ),
      PracticeCatalog.stories: LearningProgress(
        subtraction.where((event) => event.representation == 'story'),
        rules,
      ),
    };
    final heading = Theme.of(context).textTheme.titleMedium;
    final all = {...variants, ...summaries};
    final snapshots = {
      for (final e in all.entries) e.key: TopicSnapshot(e.value),
    };
    final help = HelpResults.collect(events, rules);
    final repeated = all.keys
        .where((id) => all[id]!.difficulty != null)
        .toList();
    final repeatedSubtraction = {
      for (final id in repeated)
        if (variants.containsKey(id) || id == PracticeCatalog.subtraction)
          ...all[id]!.difficulty!.tasks,
    };
    final early = all.keys.where((id) {
      if (all[id]!.difficulty != null) return false;
      if (!variants.containsKey(id) && id != PracticeCatalog.subtraction) {
        return snapshots[id]!.wrong > 0;
      }
      return snapshots[id]!.tasks.any(
        (task) => !task.correct && !repeatedSubtraction.contains(task.taskId),
      );
    }).toList();
    final assisted = all.keys
        .where((id) => snapshots[id]!.wrong == 0 && snapshots[id]!.assisted > 0)
        .toList();
    if (events.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppText.noObservations),
          Text(OverviewText.empty),
          _curriculum(summaries),
        ],
      );
    }
    final daily = DailyLearningActivity.forDay(
      events,
      rules,
      LearningObservation.today(),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (repeated.isNotEmpty || early.isNotEmpty || assisted.isNotEmpty) ...[
          if (repeated.isNotEmpty && early.isNotEmpty)
            Text(
              OverviewText.first,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          if (repeated.isNotEmpty) ...[
            Semantics(
              header: true,
              child: Text(ReportText.focus, style: heading),
            ),
            for (final id in repeated)
              _focus(
                context,
                id,
                all[id]!,
                snapshots[id]!,
                expanded: id == repeated.first,
              ),
          ],
          if (early.isNotEmpty) ...[
            Semantics(
              header: true,
              child: Text(OverviewText.early, style: heading),
            ),
            Text(OverviewText.earlyInfo),
            for (final id in early)
              _focus(
                context,
                id,
                all[id]!,
                snapshots[id]!,
                expanded: id == early.first,
              ),
          ],
          if (assisted.isNotEmpty) ...[
            Semantics(
              header: true,
              child: Text(OverviewText.assisted, style: heading),
            ),
            Text(OverviewText.assistedInfo),
            for (final id in assisted)
              _focus(
                context,
                id,
                all[id]!,
                snapshots[id]!,
                expanded: id == assisted.first,
              ),
          ],
          Text(OverviewText.basis),
        ] else if (snapshots.values.any((item) => item.total > 0))
          Text(OverviewText.noOpen),
        const SizedBox(height: 12),
        Semantics(header: true, child: Text(ReportText.today, style: heading)),
        if (daily.tasks == 0)
          Text(ReportText.noActivityToday)
        else ...[
          Text(ReportText.dailyTasks(daily.tasks)),
          Text(ReportText.dailyIndependent(daily.independent)),
          Text(ReportText.dailyAssisted(daily.assisted)),
        ],
        const SizedBox(height: 16),
        if (help.isNotEmpty) ...[
          Semantics(
            header: true,
            child: Text(OverviewText.help, style: heading),
          ),
          Text(OverviewText.helpNote),
          for (final entry in help.entries)
            if (ReportText.helps[entry.key] case final title?)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(title),
                subtitle: Text(
                  OverviewText.helpNumbers(
                    entry.value.opened,
                    entry.value.answered,
                    entry.value.correct,
                  ),
                ),
              ),
        ],
        _curriculum(summaries),
        Semantics(
          header: true,
          child: Text(ReportText.longTerm, style: heading),
        ),
        Text(ReportText.evidence),
        if (events.any((e) => e.rules != rules.version)) Text(ReportText.old),
        for (final subject in ['mathematics', 'german'])
          if (events.any((e) => e.subject == subject)) ...[
            const SizedBox(height: 16),
            Text(
              subject == 'mathematics'
                  ? AppText.guardianMath
                  : AppText.guardianGerman,
              style: heading,
            ),
            ..._subject(context, subject, groups, summaries, variants),
          ],
        ExpansionTile(
          title: Text(ReportText.missing),
          children: [
            for (final key in competencies.keys.where(
              (id) => summaries[id]?.answers.isNotEmpty != true,
            ))
              ListTile(title: Text(competencies[key]!)),
          ],
        ),
        const SizedBox(height: 20),
        ExpansionTile(
          title: Text(ReportText.helpTitle, style: heading),
          children: [
            Text(ReportText.explanation),
            for (final task in byTask.entries.toList().reversed)
              ExpansionTile(
                title: Text(
                  labels[task.key] ??
                      competencies[task.value.first.competency] ??
                      AppText.observations,
                ),
                children: [
                  for (final kind in ReportText.helps.keys)
                    if (kind == 'hint' ||
                        kind == 'visual' &&
                            task.value.first.competency.startsWith(
                              'round.math.',
                            ) ||
                        task.value.any((e) => e.helpKind == kind))
                      ListTile(
                        title: Text(ReportText.helps[kind]!),
                        subtitle: Text(
                          ReportText.usage[helpUse(task.value, kind)]!,
                        ),
                      ),
                ],
              ),
          ],
        ),
        ExpansionTile(
          title: Text(ReportText.history),
          children: [
            for (final event
                in events.reversed.where((e) => e.answered).take(rules.limit))
              ListTile(
                title: Text(
                  labels[event.taskId] ??
                      competencies[event.competency] ??
                      AppText.observations,
                ),
                subtitle: Text(
                  [
                    if (event.day case final day?)
                      if (DateTime.tryParse(day) case final date?)
                        MaterialLocalizations.of(context)
                            .formatCompactDate(date)
                      else
                        day,
                    event.correct ? AppText.correct : AppText.needsPractice,
                    if (event.supported) AppText.supported,
                  ].join(' · '),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Iterable<Widget> _subject(
    BuildContext context,
    String subject,
    Map<String, List<LearningObservation>> groups,
    Map<String, LearningProgress> summaries,
    Map<String, LearningProgress> variants,
  ) sync* {
    final keys = groups.keys.where(
      (id) => groups[id]!.first.subject == subject,
    );
    final strong = keys.where(
      (id) =>
          summaries[id]!.level.index >= ProgressLevel.independent.index &&
          !TopicSnapshot(summaries[id]!).open,
    );
    if (strong.isNotEmpty) {
      yield Text(
        ReportText.strengths,
        style: Theme.of(context).textTheme.titleSmall,
      );
      for (final id in strong) {
        yield ListTile(
          title: Text(_label(id)),
          leading: const Icon(Icons.check_circle_outline),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(ReportText.levels[summaries[id]!.level]!),
              if (TopicSnapshot(summaries[id]!) case final snapshot
                  when snapshot.days.length >= 2)
                _comparison(context, snapshot),
            ],
          ),
        );
      }
    }
    for (final id in keys) {
      yield _summary(context, id, groups[id]!, summaries[id]!);
    }
    if (subject == 'mathematics') {
      for (final entry in variants.entries) {
        if (entry.value.answers.isNotEmpty) {
          yield _summary(context, entry.key, entry.value.events, entry.value);
        }
      }
    }
  }

  Widget _curriculum(Map<String, LearningProgress> summaries) {
    final goals = competencies.keys.where(
      (id) => RegExp(r'^curriculum:[MD][1-4]\.').hasMatch(id),
    );
    if (goals.isEmpty) return const SizedBox.shrink();
    return ExpansionTile(
      leading: const Icon(Icons.school_outlined),
      title: Text(OverviewText.curriculum),
      children: [
        for (var grade = 1; grade <= 4; grade++)
          for (final subject in ['M', 'D'])
            if (goals
                    .where((id) => id.startsWith('curriculum:$subject$grade.'))
                    .toList()
                case final items when items.isNotEmpty)
              ExpansionTile(
                title: Text(
                  '${AppText.gradeNumber(grade, channel: MessageChannel.guardian)} · ${subject == 'M' ? AppText.guardianMath : AppText.guardianGerman}',
                ),
                subtitle: Text(
                  OverviewText.goals(
                    items
                        .where(
                          (id) => summaries[id]?.answers.isNotEmpty == true,
                        )
                        .length,
                    items.length,
                  ),
                ),
                children: [
                  for (final id in items)
                    ListTile(
                      title: Text(_label(id)),
                      subtitle: Text(
                        ReportText.levels[summaries[id]?.level ??
                            ProgressLevel.notAssessed]!,
                      ),
                      trailing: canPractice?.call(id) == true
                          ? const Icon(Icons.play_arrow)
                          : null,
                      onTap: canPractice?.call(id) == true
                          ? () => onPractice?.call(id)
                          : null,
                    ),
                ],
              ),
      ],
    );
  }

  String _outcome(LearningObservation answer) => !answer.correct
      ? OverviewText.open
      : answer.supported
      ? AppText.supported
      : OverviewText.solo;

  Widget _comparison(BuildContext context, TopicSnapshot snapshot) {
    final format = MaterialLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          Text(
            OverviewText.solo,
            style: Theme.of(context).textTheme.labelLarge,
          ),
          for (final day
              in snapshot.days.keys.toList().reversed.take(2).toList().reversed)
            Text(
              '${format.formatCompactDate(day)} · ${snapshot.days[day]!.values.where((v) => v == PracticeOutcome.independent).length}/${snapshot.days[day]!.length}',
            ),
        ],
      ),
    );
  }

  Widget _focus(
    BuildContext context,
    String id,
    LearningProgress progress,
    TopicSnapshot snapshot, {
    required bool expanded,
  }) {
    final colors = Theme.of(context).colorScheme;
    final repeated = progress.difficulty;
    final assisted = snapshot.wrong == 0;
    final tasks = snapshot.tasks;
    final date = snapshot.days.lastKey();
    final subject = tasks.first.subject == 'mathematics'
        ? AppText.guardianMath
        : AppText.guardianGerman;
    final patterns = <String, int>{};
    for (final answer in progress.practiceAnswers.where((e) => !e.correct)) {
      if (AnswerPatternText.observation(answer.errorPattern) case final text?) {
        patterns.update(text, (v) => v + 1, ifAbsent: () => 1);
      }
    }
    return Card.filled(
      margin: const EdgeInsets.symmetric(vertical: 8),
      color: assisted ? colors.secondaryContainer : colors.surfaceContainerHigh,
      child: ExpansionTile(
        key: ValueKey(id),
        initiallyExpanded: expanded,
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        leading: Icon(
          assisted
              ? Icons.handshake_outlined
              : repeated != null
              ? Icons.repeat
              : Icons.visibility_outlined,
        ),
        title: Text(
          '$subject · ${_label(id)}',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        subtitle: Text(
          snapshot.total == 1
              ? OverviewText.single(_outcome(tasks.single))
              : OverviewText.counts(
                  snapshot.total,
                  snapshot.independent,
                  snapshot.assisted,
                  snapshot.wrong,
                ),
        ),
        children: [
          if (date != null)
            Text(
              OverviewText.recent(
                MaterialLocalizations.of(context).formatCompactDate(date),
              ),
            ),
          if (repeated != null) Text(ReportText.repeated(repeated)),
          if (snapshot.days.length >= 2) _comparison(context, snapshot),
          if (patterns.values.any((n) => n > 1)) ...[
            Text(
              OverviewText.patterns,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            for (final e in patterns.entries)
              if (e.value > 1) Text('${e.key} × ${e.value}'),
          ],
          if (!assisted) ...[
            const SizedBox(height: 6),
            Text(ReportText.supportIdea(id)),
          ],
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: Text(OverviewText.details),
            children: [
              for (final task in tasks)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(labels[task.taskId] ?? _label(id)),
                  subtitle: Text(_outcome(task)),
                ),
            ],
          ),
          ?_practice(id),
        ],
      ),
    );
  }

  String _label(String id) => switch (id) {
    PracticeCatalog.crossing => ReportText.crossing,
    PracticeCatalog.stories => ReportText.stories,
    _ => competencies[id] ?? AppText.observations,
  };

  Widget? _practice(String id) {
    final open = onPractice;
    if (open == null || canPractice?.call(id) != true) return null;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton.icon(
        onPressed: () => open(id),
        icon: const Icon(Icons.play_arrow_outlined),
        label: Text('${ReportText.choosePractice} · ${_label(id)}'),
      ),
    );
  }

  Widget _summary(
    BuildContext context,
    String competency,
    List<LearningObservation> history,
    LearningProgress progress,
  ) {
    final localizations = MaterialLocalizations.of(context);
    final patterns = <String, int>{};
    for (final event in progress.practiceAnswers.where((e) => !e.correct)) {
      if (AnswerPatternText.observation(event.errorPattern) case final text?) {
        patterns.update(text, (count) => count + 1, ifAbsent: () => 1);
      }
    }
    return ExpansionTile(
      title: Text(_label(competency)),
      subtitle: Text(ReportText.levels[progress.level]!),
      children: [
        ListTile(
          title: Text(ReportText.summary(progress)),
          subtitle: Text(ReportText.breaks(progress)),
        ),
        if (progress.sparse) ListTile(title: Text(ReportText.limited)),
        if (patterns.isNotEmpty)
          ExpansionTile(
            title: Text(
              Messages.text(
                'Pattern_observed',
                channel: MessageChannel.guardian,
              ),
            ),
            subtitle: Text(
              Messages.text('Pattern_note', channel: MessageChannel.guardian),
            ),
            children: [
              for (final entry in patterns.entries)
                ListTile(
                  title: Text(entry.key),
                  trailing: Text('× ${entry.value}'),
                ),
            ],
          ),
        ?_practice(competency),
        if (progress.activityDays.isNotEmpty)
          ExpansionTile(
            title: Text(ReportText.development),
            children: [
              for (final day in progress.activityDays.reversed)
                _day(localizations, day, progress.practiceAnswers),
            ],
          ),
        ListTile(
          title: Text(
            progress.independentRevisits == 0
                ? ReportText.revisitPending
                : ReportText.revisits(progress.independentRevisits),
          ),
        ),
        ListTile(
          title: Text(
            progress.transferAttempts.isEmpty
                ? ReportText.transferPending
                : ReportText.transfer(
                    progress.transferSuccesses,
                    progress.transferAttempts.length,
                  ),
          ),
        ),
      ],
    );
  }

  Widget _day(
    MaterialLocalizations localizations,
    String day,
    List<LearningObservation> answers,
  ) {
    final outcomes = {
      for (final event in answers.where((event) => event.day == day))
        event.taskId: event,
    };
    final date = DateTime.tryParse(day);
    return ListTile(
      title: Text(date == null ? day : localizations.formatCompactDate(date)),
      subtitle: Text(
        ReportText.period(
          outcomes.length,
          outcomes.values
              .where(
                (event) =>
                    event.correct && !event.supported && event.mode != 'guided',
              )
              .length,
          outcomes.values
              .where(
                (event) =>
                    event.correct &&
                    (event.supported || event.mode == 'guided'),
              )
              .length,
          outcomes.values.where((event) => !event.correct).length,
        ),
      ),
    );
  }
}
