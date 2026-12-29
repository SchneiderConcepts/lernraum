import 'focus_steps.dart';
import 'storybook.dart';

import 'package:flutter/material.dart';

import '../model/learning_recap.dart';
import '../model/reward_text.dart';
import '../model/session_text.dart';
import '../model/break_game_text.dart';
import 'break_games.dart';
import 'learning_layout.dart';

class LearningBreakPage extends StatelessWidget {
  const LearningBreakPage({
    required this.grade,
    required this.remaining,
    required this.onResume,
    required this.onLeave,
    required this.recap,
    required this.onRetryReward,
    super.key,
  });

  final int grade;
  final Duration remaining;
  final VoidCallback onResume;
  final VoidCallback onLeave;
  final LearningRecap? recap;
  final VoidCallback onRetryReward;

  String get _countdown {
    final seconds =
        (remaining.inMicroseconds + Duration.microsecondsPerSecond - 1) ~/
        Duration.microsecondsPerSecond;
    return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final ready = remaining == Duration.zero;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: stepByStep(context) ? null : const ForestCanopy(),
        title: Text(SessionText.title),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: ListView(
              padding: learningPagePadding(context),
              children: [
                LearningSurface(
                  color: theme.colorScheme.secondaryContainer,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!ready) ...[
                        Text(_countdown, style: theme.textTheme.headlineLarge),
                        const SizedBox(height: 8),
                      ],
                      Semantics(
                        liveRegion: ready,
                        child: Text(
                          ready ? SessionText.ready : SessionText.description,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (ready)
                            FilledButton(
                              onPressed: onResume,
                              child: Text(SessionText.resume),
                            ),
                          OutlinedButton(
                            onPressed: onLeave,
                            child: Text(SessionText.home),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (recap case final summary?) ...[
                  _Recap(summary: summary, onRetry: onRetryReward),
                  const SizedBox(height: 16),
                ],
                if (stepByStep(context))
                  ExpansionTile(
                    title: Text(BreakGameText.allGames),
                    children: [BreakGames(grade: grade)],
                  )
                else
                  BreakGames(grade: grade),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Recap extends StatelessWidget {
  const _Recap({required this.summary, required this.onRetry});

  final LearningRecap summary;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => LearningSurface(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Semantics(
          header: true,
          child: Text(
            RewardText.recap,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        Text(RewardText.completed),
        for (final effort in summary.efforts) Text(RewardText.effort(effort)),
        if (summary.reward == UnitRewardStatus.earned)
          Semantics(liveRegion: true, child: Text(RewardText.coinEarned)),
        if (summary.reward == UnitRewardStatus.failed) ...[
          Text(RewardText.saveFailed),
          OutlinedButton(onPressed: onRetry, child: Text(RewardText.retry)),
        ],
      ],
    ),
  );
}
