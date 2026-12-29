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

  // Report practice separately without changing the level or routing rules.
  late final practiceAnswers = answers.where((e) => !e.transfer).toList();
  late final practiceSuccesses = successes.where((e) => !e.transfer);
  late final practiceTasks = practiceSuccesses.map((e) => e.taskId).toSet();
  late final practiceDays = practiceSuccesses
      .map((e) => e.day)
      .nonNulls
      .where((day) => _calendarDay(day) != null)
      .toSet();
  late final practiceViews = practiceSuccesses
      .map((e) => e.representation?.trim())
      .nonNulls
      .where((view) => view.isNotEmpty)
      .toSet();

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
    for (final event in practiceSuccesses) {
      revisits.observe(event);
    }
    return revisits.tasks.length;
  }

  late final transferSuccesses = transferAttempts
      .where((event) => event.correct && !event.supported)
      .length;

  bool get transferred => stable && transferSuccesses > 0;

  late final difficulty = RepeatedDifficulty.from(
    practiceAnswers.map(PracticeEvidence.from),
    rules,
  );

  late final activityDays =
      practiceAnswers.map((e) => e.day).nonNulls.toSet().toList()..sort();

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

// Evidence is transient. Learner views receive only the selected catalog choice.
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
      final resumed = !_evidence.containsKey(competency);
      final evidence = _evidence[competency] ??= [];
      evidence.removeWhere((previous) => previous.task == item.task);
      evidence.add(item);
      if (evidence.length > rules.recentTasks) evidence.removeAt(0);
      final previous = _plan.remove(competency);
      final challenge = RepeatedDifficulty.from(evidence, rules);
      if (challenge != null) {
        _restoredRetries.remove(competency);
        final task = evidence
            .lastWhere((e) => e.outcome == PracticeOutcome.incorrect)
            .task;
        _plan[competency] = (
          task: task,
          priority: challenge.tasks.length,
          due: null,
        );
      } else if (previous != null &&
          previous.due == null &&
          evidence.length < rules.recentTasks &&
          (item.task != previous.task ||
              item.outcome == PracticeOutcome.incorrect) &&
          _restoredRetries.contains(competency)) {
        _plan[competency] = previous;
      } else if (item.outcome == PracticeOutcome.independent &&
          ((resumed && previous?.due != null) ||
              evidence
                      .where((e) => e.outcome == PracticeOutcome.independent)
                      .length >=
                  rules.independent)) {
        final due = _calendarDay(item.day)!
            .add(Duration(days: rules.recallAfterDays));
        _plan[competency] = (task: item.task, priority: 0, due: due);
      }
    }
  }

  // Persist only catalog choices, never the evidence used to select them.
  final _restoredRetries = <String>{};
  final _plan = <String, ({String task, int priority, DateTime? due})>{};

  Map<String, dynamic> get plan => {
    for (final entry in _plan.entries)
      entry.key: {
        'task': entry.value.task,
        'priority': entry.value.priority,
        if (entry.value.due case final date?)
          'due': date.toIso8601String().substring(0, 10),
      },
  };

  void restorePlan(Object? data) {
    if (data is! Map<String, dynamic>) return;
    for (final entry in data.entries) {
      if (entry.value case {
        'task': final String task,
        'priority': final int priority,
      }) {
        if (task.trim().isEmpty ||
            priority < 0 ||
            priority > rules.recentTasks) {
          continue;
        }
        final day = entry.value['due'];
        final due = day is String ? _calendarDay(day) : null;
        if (priority == 0
            ? due == null
            : day != null || priority < rules.difficultyTasks) {
          continue;
        }
        if (priority > 0) _restoredRetries.add(entry.key);
        _plan[entry.key] = (task: task, priority: priority, due: due);
      }
    }
  }

  PracticePrompt? suggest(Iterable<String> available, {String? today}) {
    final current = _calendarDay(today ?? LearningObservation.today());
    PracticePrompt? result;
    var priority = 0;
    DateTime? earliest;
    for (final topic in available) {
      final choice = _plan[topic];
      if (choice == null) continue;
      if (choice.priority > priority) {
        priority = choice.priority;
        result = PracticePrompt(topic, retryTask: choice.task);
      } else if (priority == 0 &&
          current != null &&
          choice.due != null &&
          !choice.due!.isAfter(current) &&
          (earliest == null || choice.due!.isBefore(earliest))) {
        earliest = choice.due;
        result = PracticePrompt(topic, preferredTask: choice.task);
      }
    }
    return result;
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
      if (event.transfer ||
          event.day != day ||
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
  List<String> get skipped => [
    for (final entry in _rank.entries)
      if (entry.value.index >= ProgressLevel.independent.index) entry.key,
  ];

  void restoreSkipped(Object? data) {
    if (data is! List) return;
    for (final topic in data.whereType<String>()) {
      _rank[topic] = ProgressLevel.independent;
    }
  }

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
