import 'trail_progress.dart';

import 'package:flutter/material.dart';

import '../controller/learning_session_controller.dart';
import '../model/learner_profile.dart';
import 'learning_break_page.dart';
import 'day_plan.dart';

final class LearningSessionObserver extends NavigatorObserver {
  LearningSessionObserver(this.controller);

  final LearningSessionController controller;

  @override
  void didChangeTop(Route<dynamic> topRoute, Route<dynamic>? previousTopRoute) {
    if (topRoute case LearningPageRoute<dynamic> route) {
      controller.showLearningFor(route.profile, paused: route._paused);
    } else {
      controller.showLearningFor(null);
    }
  }
}

class LearningSessionScope extends InheritedWidget {
  const LearningSessionScope({
    required this.controller,
    required super.child,
    super.key,
  });

  final LearningSessionController controller;

  static LearningSessionController? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<LearningSessionScope>()
      ?.controller;

  @override
  bool updateShouldNotify(LearningSessionScope oldWidget) =>
      oldWidget.controller != controller;
}

class LearningPageRoute<T> extends MaterialPageRoute<T> {
  LearningPageRoute({
    required this.profile,
    required super.builder,
    this.ownPath = false,
  });
  final bool ownPath;

  final LearnerProfile profile;
  bool _paused = false;

  static MaterialPageRoute<T> child<T>(
    BuildContext context,
    WidgetBuilder builder,
  ) {
    final parent = ModalRoute.of(context);
    return parent is LearningPageRoute<dynamic>
        ? LearningPageRoute<T>(profile: parent.profile, builder: builder)
        : MaterialPageRoute<T>(builder: builder);
  }

  static void setPaused(BuildContext context, bool paused) {
    final route = ModalRoute.of(context);
    if (route is! LearningPageRoute<dynamic> || route._paused == paused) return;
    route._paused = paused;
    if (route.isCurrent) {
      LearningSessionScope.maybeOf(context)
          ?.showLearningFor(route.profile, paused: paused);
    }
  }

  @override
  Widget buildContent(BuildContext context) {
    final content = super.buildContent(context);
    final session = LearningSessionScope.maybeOf(context);
    if (session == null) return content;

    return ListenableBuilder(
      listenable: session,
      child: content,
      builder: (context, child) {
        final remaining = ModalRoute.isCurrentOf(context) == true
            ? session.breakRemaining(profile.id)
            : null;
        return Stack(
          fit: StackFit.expand,
          children: [
            Visibility(
              visible: remaining == null,
              maintainState: true,
              child: Column(
                children: [
                  if (!ownPath) const TrailProgress(),
                  Expanded(child: child!),
                  if (remaining == null &&
                      ModalRoute.isCurrentOf(context) == true &&
                      session.choice(profile.id)?.reached == true)
                    GoalBar(session, profile.id),
                ],
              ),
            ),
            if (remaining != null)
              LearningBreakPage(
                remaining: remaining,
                grade: profile.grade,
                recap: session.recapFor(profile.id),
                onRetryReward: () => session.retryReward(profile.id),
                onResume: () => session.resume(profile.id),
                onLeave: () =>
                    Navigator.of(context).popUntil((route) => route.isFirst),
              ),
          ],
        );
      },
    );
  }
}
