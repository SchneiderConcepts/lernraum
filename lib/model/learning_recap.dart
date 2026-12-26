import 'learning_observation.dart';

enum LearningEffort { tried, keptTrying, usedHelp, planned }

enum UnitRewardStatus { pending, earned, hidden, failed }

final class LearningRecap {
  const LearningRecap(this.efforts, this.reward);

  final Set<LearningEffort> efforts;
  final UnitRewardStatus reward;
}

final class LearningEffortJournal {
  final _efforts = <LearningEffort>{};
  final _tasksToRetry = <String>{};

  Set<LearningEffort> get efforts => Set.unmodifiable(_efforts);

  void observe(LearningObservation event) {
    if (event.answered) {
      _efforts.add(LearningEffort.tried);
      if (_tasksToRetry.remove(event.taskId)) {
        _efforts.add(LearningEffort.keptTrying);
      }
      if (!event.correct) _tasksToRetry.add(event.taskId);
    }
    if (event.event == 'help' || event.supported) {
      _efforts.add(LearningEffort.usedHelp);
    }
  }

  void plan() => _efforts.add(LearningEffort.planned);
}
