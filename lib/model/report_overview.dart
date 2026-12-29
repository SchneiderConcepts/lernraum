import 'dart:collection';

import 'learning_observation.dart';
import 'learning_progress.dart';

/// Most recent answer per task. Retrying one task cannot inflate the sample.
final class TopicSnapshot {
  TopicSnapshot(LearningProgress progress) {
    for (final answer in progress.practiceAnswers) {
      final evidence = PracticeEvidence.from(answer);
      if (evidence.outcome == null) continue;
      final date = DateTime.tryParse(answer.day ?? '');
      if (date != null &&
          date.toIso8601String().substring(0, 10) == answer.day) {
        (days[date] ??= {})[answer.taskId] = evidence.outcome!;
      }
      _latest.remove(answer.taskId);
      _latest[answer.taskId] = answer;
    }
  }

  final days = SplayTreeMap<DateTime, Map<String, PracticeOutcome>>();
  final _latest = <String, LearningObservation>{};
  List<LearningObservation> get tasks =>
      _latest.values.toList().reversed.toList();
  int get total => _latest.length;
  int get wrong => _latest.values.where((e) => !e.correct).length;
  int get assisted =>
      _latest.values.where((e) => e.correct && e.supported).length;
  int get independent => total - wrong - assisted;
  bool get open => wrong > 0 || assisted > 0;
}

/// Count each opening once, linked only to the next answer in that attempt.
final class HelpResults {
  int opened = 0, answered = 0, correct = 0;

  static Map<String, HelpResults> collect(
    List<LearningObservation> events,
    ProgressRules rules,
  ) {
    final totals = <String, HelpResults>{};
    final pending = <(String, String), List<HelpResults>>{};
    for (final event in events) {
      if (event.rules != rules.version || event.mode == 'exploration') continue;
      final attempt = event.attemptId;
      if (event.event == 'help' && event.helpKind != null) {
        final stat = totals.putIfAbsent(event.helpKind!, HelpResults.new);
        stat.opened++;
        if (attempt != null && attempt.isNotEmpty) {
          (pending[(event.taskId, attempt)] ??= []).add(stat);
        }
      } else if (event.answered && attempt != null) {
        for (final stat
            in pending.remove((event.taskId, attempt)) ??
                const <HelpResults>[]) {
          stat.answered++;
          if (event.correct) stat.correct++;
        }
      }
    }
    return totals;
  }
}
