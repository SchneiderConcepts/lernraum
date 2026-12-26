import 'dart:collection';

import 'learning_observation.dart';

enum ProgressLevel {
  notAssessed,
  exploring,
  emerging,
  developing,
  withSupport,
  independent,
  consolidated,
  transfer,
}

final class ProgressRules {
  const ProgressRules({
    this.version = '1',
    this.independent = 2,
    this.stable = 3,
    this.days = 2,
    this.views = 2,
    this.limit = 240,
    this.difficultyTasks = 2,
    this.recentTasks = 6,
    this.consolidationRevisits = 0,
    this.revisitAfterDays = 1,
    this.recallAfterDays = 3,
    this.consolidationRate = 0,
  });
  factory ProgressRules.fromMap(Map data) => ProgressRules(
    version: data['version'] as String,
    independent: data['independentTasks'] as int,
    stable: data['consolidatedTasks'] as int,
    days: data['consolidationDays'] as int,
    views: data['consolidatedRepresentations'] as int,
    limit: data['maxEvents'] as int,
    difficultyTasks: data['difficultyTasks'] as int? ?? 2,
    recentTasks: data['recentTasks'] as int? ?? 6,
    consolidationRevisits: data['consolidationRevisits'] as int? ?? 0,
    revisitAfterDays: data['revisitAfterDays'] as int? ?? 1,
    recallAfterDays: data['recallAfterDays'] as int? ?? 3,
    consolidationRate: (data['consolidationRate'] as num?)?.toDouble() ?? 0,
  );
  final String version;
  final int independent, stable, days, views, limit;
  final int difficultyTasks,
      recentTasks,
      consolidationRevisits,
      revisitAfterDays;
  final double consolidationRate;
  final int recallAfterDays;
}

final class LearningProgress {
  factory LearningProgress(
    Iterable<LearningObservation> history,
    ProgressRules rules,
  ) {
    // Older answers cannot earn a new level, but their task is no longer
    // unfamiliar. Determine first responses before applying the report window.
    final answered = <String>{};
    final help = <String, String?>{};
    final solvedAttempts = <(String, String)>{};
    final window = Queue<(LearningObservation, bool)>();
    for (final event in history) {
      final id = event.taskId;
      if (event.mode == 'exploration' || id.trim().isEmpty) continue;
      if (event.event == 'help') help[id] = event.attemptId;
      final first = event.answered && answered.add(id);
      final transfer = first && event.transfer && event.mode == 'assessment';
      final assisted =
          event.answered &&
          (event.helpKind != null ||
              (help.containsKey(id) &&
                  (transfer || help[id] == event.attemptId)));
      if (event.answered && event.attemptId == null) help.remove(id);
      // A solved attempt closes once. Journal replay must not turn it
      // into a new independent solution or a delayed revisit.
      if (event.attemptId case final attempt?
          when event.answered && event.correct) {
        if (!solvedAttempts.add((id, attempt))) continue;
      }
      if (event.rules != rules.version) continue;
      final observed = assisted && !event.supported
          ? LearningObservation.fromJson({...event.toJson(), 'supported': true})
          : event;
      window.add((observed, transfer));
      if (window.length > rules.limit) window.removeFirst();
    }
    return LearningProgress._(
      rules,
      [for (final entry in window) entry.$1],
      [
        for (final entry in window)
          if (entry.$2) entry.$1,
      ],
    );
  }

  LearningProgress._(this.rules, this.events, this.transferAttempts);
  final List<LearningObservation> transferAttempts;
  final List<LearningObservation> events;
  final ProgressRules rules;
  late final answers = events.where((e) => e.answered).toList();
  late final assisted = answers.where((e) => e.supported).length;
  late final successes = answers
      .where(
        (e) =>
            e.correct &&
            !e.supported &&
            (e.mode == 'practice' || e.mode == 'assessment'),
      )
      .toList();
  late final tasks = successes.map((e) => e.taskId).toSet();
  late final days = successes
      .map((e) => e.day)
      .nonNulls
      .where((day) => _calendarDay(day) != null)
      .toSet();
  late final views = successes
      .map((e) => e.representation?.trim())
      .nonNulls
      .where((view) => view.isNotEmpty)
      .toSet();
  late final pauses = events.where((e) => e.event == 'pause').length;
  late final skipped = events.where((e) => e.event == 'skip').length;
  bool get sparse =>
      answers.map((e) => e.taskId).toSet().length < rules.independent;
  // An application measures transfer separately. It cannot provide the
  // missing third practice item, second representation or delayed revisit.
  late final _practice = answers
      .where(
        (event) =>
            !event.transfer &&
            const {'practice', 'assessment'}.contains(event.mode),
      )
      .toList();

  late final stable = _hasStableEvidence();

  bool _hasStableEvidence() {
    final successfulDays = <String>{};
    final representations = <String>{};
    final recent = <LearningObservation>[];
    final latestOutcomes = <String, bool>{};
    final revisits = _DelayedRevisits(rules.revisitAfterDays);
    var independent = 0;
    int? confirmedAt;
    for (final (index, event) in _practice.indexed) {
      recent.add(event);
      if (recent.length > rules.stable) recent.removeAt(0);
      final solved = event.correct && !event.supported;
      if (latestOutcomes[event.taskId] == true) independent--;
      latestOutcomes[event.taskId] = solved;
      if (!solved) continue;
      independent++;
      revisits.observe(event);
      if (event.day case final day? when _calendarDay(day) != null) {
        successfulDays.add(day);
      }
      if (event.representation?.trim() case final view? when view.isNotEmpty) {
        representations.add(view);
      }
      if (recent.length == rules.stable &&
          recent.every((event) => event.correct && !event.supported) &&
          independent >= rules.stable &&
          independent >= rules.independent &&
          successfulDays.length >= rules.days &&
          representations.length >= rules.views &&
          revisits.tasks.length >= rules.consolidationRevisits &&
          independent / latestOutcomes.length >= rules.consolidationRate) {
        confirmedAt = index;
      }
    }
    return confirmedAt != null &&
        RepeatedDifficulty.from(
              _practice.skip(confirmedAt + 1).map(PracticeEvidence.from),
              rules,
            ) ==
            null;
  }

  late final independentRevisits = _countRevisits();

  int _countRevisits() {
    final revisits = _DelayedRevisits(rules.revisitAfterDays);
    for (final event in successes) {
      revisits.observe(event);
    }
    return revisits.tasks.length;
  }

  late final transferSuccesses = transferAttempts
      .where((event) => event.correct && !event.supported)
      .length;

  bool get transferred => stable && transferSuccesses > 0;

  late final difficulty = RepeatedDifficulty.from(
    answers.map(PracticeEvidence.from),
    rules,
  );

  late final activityDays = answers.map((e) => e.day).nonNulls.toSet().toList()
    ..sort();

  ProgressLevel get level {
    if (answers.isEmpty) return ProgressLevel.notAssessed;
    if (transferred) return ProgressLevel.transfer;
    if (stable) return ProgressLevel.consolidated;
    if (tasks.length >= rules.independent) return ProgressLevel.independent;
    if (answers.any((e) => e.correct && e.supported)) {
      return ProgressLevel.withSupport;
    }
    if (successes.isNotEmpty) return ProgressLevel.developing;
    return ProgressLevel.emerging;
  }
}

final class _DelayedRevisits {
  _DelayedRevisits(this.days);
  final int days;
  final _first = <String, DateTime>{};
  final tasks = <String>{};

  void observe(LearningObservation event) {
    final day = _calendarDay(event.day);
    if (day == null) return;
    final first = _first.putIfAbsent(event.taskId, () => day);
    if (day.difference(first).inDays >= days) tasks.add(event.taskId);
  }
}

// A compact, transient input to local routing and the protected report.
final class PracticeEvidence {
  const PracticeEvidence(this.task, this.day, this.outcome);
  factory PracticeEvidence.from(LearningObservation event) => PracticeEvidence(
    event.taskId,
    event.day,
    !event.answered || !const {'practice', 'assessment'}.contains(event.mode)
        ? null
        : !event.correct
        ? PracticeOutcome.incorrect
        : event.supported
        ? PracticeOutcome.assisted
        : PracticeOutcome.independent,
  );

  final String task;
  final String? day;
  final PracticeOutcome? outcome;
}

enum PracticeOutcome { incorrect, assisted, independent }

final class RepeatedDifficulty {
  const RepeatedDifficulty._(this.tasks, this.days, this.sample);
  final Set<String> tasks, days;
  final int sample;

  static RepeatedDifficulty? from(
    Iterable<PracticeEvidence> evidence,
    ProgressRules rules,
  ) {
    final latest = <String, PracticeEvidence>{};
    for (final item in evidence) {
      if (item.outcome == null ||
          _calendarDay(item.day) == null ||
          item.task.trim().isEmpty) {
        continue;
      }
      latest.remove(item.task);
      latest[item.task] = item;
    }
    final recent = latest.values
        .toList()
        .reversed
        .take(rules.recentTasks)
        .toList();
    final incorrect = recent.where(
      (item) => item.outcome == PracticeOutcome.incorrect,
    );
    final tasks = incorrect.map((item) => item.task).toSet();
    final days = incorrect.map((item) => item.day!).toSet();
    if (tasks.length < rules.difficultyTasks ||
        days.length < rules.days ||
        tasks.length * 2 < recent.length) {
      return null;
    }
    return RepeatedDifficulty._(tasks, days, recent.length);
  }
}

// Learner views receive a catalog choice. This transient state stays with the
// application controller and contains neither report records nor raw answers.
final class PracticeRouting {
  PracticeRouting(this.rules);
  final ProgressRules rules;
  final _evidence = <String, List<PracticeEvidence>>{};

  void observe(
    LearningObservation event, {
    Iterable<String> variants = const [],
  }) {
    if (event.rules != rules.version) return;
    final item = PracticeEvidence.from(event);
    if (item.outcome == null ||
        _calendarDay(item.day) == null ||
        item.task.trim().isEmpty) {
      return;
    }
    for (final competency in {event.competency, ...variants}) {
      final evidence = _evidence[competency] ??= [];
      evidence.removeWhere((previous) => previous.task == item.task);
      evidence.add(item);
      if (evidence.length > rules.recentTasks) evidence.removeAt(0);
    }
  }

  PracticePrompt? suggest(Iterable<String> available, {String? today}) {
    final ordered = available.toSet();
    String? topic;
    var most = 0;
    for (final competency in ordered) {
      final challenge = RepeatedDifficulty.from(
        _evidence[competency] ?? const [],
        rules,
      );
      if (challenge != null && challenge.tasks.length > most) {
        most = challenge.tasks.length;
        topic = competency;
      }
    }
    if (topic != null) {
      final last = _evidence[topic]!.lastWhere(
        (item) => item.outcome == PracticeOutcome.incorrect,
      );
      return PracticePrompt(topic, retryTask: last.task);
    }
    final current = _calendarDay(today ?? LearningObservation.today());
    if (current == null) return null;
    PracticePrompt? recall;
    var longest = rules.recallAfterDays - 1;
    for (final competency in ordered) {
      final items = _evidence[competency] ?? const [];
      final latest = items.lastOrNull;
      if (latest?.outcome != PracticeOutcome.independent ||
          items
                  .where((item) => item.outcome == PracticeOutcome.independent)
                  .length <
              rules.independent) {
        continue;
      }
      final lastDay = _calendarDay(latest?.day);
      if (lastDay == null) continue;
      final elapsed = current.difference(lastDay).inDays;
      if (elapsed > longest) {
        longest = elapsed;
        recall = PracticePrompt(competency, preferredTask: latest?.task);
      }
    }
    return recall;
  }
}

DateTime? _calendarDay(String? day) {
  if (day == null || day.length != 10) return null;
  final date = DateTime.tryParse('${day}T00:00:00Z');
  // DateTime.tryParse normalizes impossible dates such as February 31.
  return date != null && date.toIso8601String().startsWith(day) ? date : null;
}

final class PracticePrompt {
  const PracticePrompt(this.competency, {this.preferredTask, this.retryTask});
  final String competency;
  final String? preferredTask, retryTask;
}

final class DailyLearningActivity {
  const DailyLearningActivity._({
    required this.tasks,
    required this.independent,
    required this.assisted,
  });

  factory DailyLearningActivity.forDay(
    Iterable<LearningObservation> history,
    ProgressRules rules,
    String day,
  ) {
    final attempted = <(String, String)>{};
    final independent = <(String, String)>{};
    final assisted = <(String, String)>{};
    for (final event in history) {
      if (event.day != day ||
          event.rules != rules.version ||
          !event.answered ||
          event.taskId.trim().isEmpty ||
          !const {'mathematics', 'german'}.contains(event.subject) ||
          !const {'guided', 'practice', 'assessment'}.contains(event.mode)) {
        continue;
      }
      final task = (event.subject, event.taskId);
      attempted.add(task);
      if (event.correct && event.supported) assisted.add(task);
      if (event.correct && !event.supported && event.mode != 'guided') {
        independent.add(task);
      }
    }
    return DailyLearningActivity._(
      tasks: attempted.length,
      independent: independent.length,
      assisted: assisted.difference(independent).length,
    );
  }

  final int tasks, independent, assisted;
}

// Only routing decisions leave the adult session. No historical answers or
// report objects are exposed to lessons or persisted alongside child profiles.
final class FoundationRouting {
  FoundationRouting(this.rules);
  final ProgressRules rules;
  final _rank = <String, ProgressLevel>{};
  final _recent = <String, Set<String>>{};
  void seed(Iterable<LearningObservation> history) {
    final grouped = <String, List<LearningObservation>>{};
    for (final e in history) {
      (grouped[e.competency] ??= []).add(e);
    }
    for (final entry in grouped.entries) {
      final progress = LearningProgress(entry.value, rules);
      _rank[entry.key] = progress.level;
      _recent[entry.key] = progress.tasks.take(rules.independent).toSet();
    }
  }

  void observe(LearningObservation e) {
    if (!e.answered || e.rules != rules.version || e.mode == 'exploration') {
      return;
    }
    final tasks = _recent[e.competency] ??= {};
    final qualified =
        e.correct &&
        !e.supported &&
        (e.mode == 'practice' || e.mode == 'assessment');
    if (qualified && tasks.length < rules.independent) tasks.add(e.taskId);
    final next = tasks.length >= rules.independent
        ? ProgressLevel.independent
        : e.correct && e.supported
        ? ProgressLevel.withSupport
        : tasks.isNotEmpty
        ? ProgressLevel.developing
        : ProgressLevel.emerging;
    if (next.index > (_rank[e.competency]?.index ?? 0)) {
      _rank[e.competency] = next;
    }
  }

  List<String> prioritize(Iterable<String> prerequisites) {
    int score(String key) => _rank[key]?.index ?? 0;
    final result = prerequisites
        .where((key) => score(key) < ProgressLevel.independent.index)
        .toSet()
        .toList();
    result.sort((a, b) => score(a).compareTo(score(b)));
    return result;
  }
}

enum HelpUse { none, opened, answered }

HelpUse helpUse(List<LearningObservation> history, String kind) {
  final index = history.lastIndexWhere(
    (e) => e.event == 'help' && e.helpKind == kind,
  );
  if (index < 0) return HelpUse.none;
  final opened = history[index];
  if (opened.attemptId != null &&
      history
          .skip(index + 1)
          .any(
            (e) =>
                e.answered &&
                e.attemptId == opened.attemptId &&
                e.taskId == opened.taskId,
          )) {
    return HelpUse.answered;
  }
  return HelpUse.opened;
}
