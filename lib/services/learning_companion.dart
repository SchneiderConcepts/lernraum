// A provider can choose an approved strategy. It cannot supply learner-facing
// text, change an answer key or access a profile, tool or report.
enum Strategy { inspect, compare, breakDown, explain, pause }

enum HelpGoal {
  amount,
  grouping,
  words,
  sentences,
  instructions,
  reading,
  general,
}

abstract interface class CompanionProvider {
  Object? select(HelpGoal goal, bool retry);
}

final class LocalCompanion implements CompanionProvider {
  const LocalCompanion();
  @override
  Object select(HelpGoal goal, bool retry) => switch (goal) {
    HelpGoal.amount || HelpGoal.grouping => retry ? 'breakDown' : 'compare',
    HelpGoal.words || HelpGoal.sentences => retry ? 'compare' : 'inspect',
    HelpGoal.instructions ||
    HelpGoal.reading => retry ? 'explain' : 'breakDown',
    HelpGoal.general => retry ? 'pause' : 'inspect',
  };
}

final class LearningCompanion {
  const LearningCompanion([this.provider = const LocalCompanion()]);
  final CompanionProvider provider;
  Strategy suggest(String activity, {bool retry = false}) {
    final goal = goalFor(activity);
    try {
      final proposed = provider.select(goal, retry);
      if (proposed is String) {
        return Strategy.values
                .where((strategy) => strategy.name == proposed)
                .firstOrNull ??
            Strategy.inspect;
      }
    } catch (_) {
      return Strategy.inspect;
    }
    return Strategy.inspect;
  }

  static HelpGoal goalFor(String activity) => switch (activity) {
    'quantity' || 'decomposition' || 'build' => HelpGoal.amount,
    'place' || 'bundle' || 'unbundle' => HelpGoal.grouping,
    'words' ||
    'letters' ||
    'sounds' ||
    'syllables' ||
    'spelling' => HelpGoal.words,
    'sentences' || 'grammar' => HelpGoal.sentences,
    'instructions' => HelpGoal.instructions,
    'stories' || 'reading' => HelpGoal.reading,
    _ => HelpGoal.general,
  };
}
