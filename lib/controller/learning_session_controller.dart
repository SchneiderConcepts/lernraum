import 'dart:async';

import 'package:flutter/foundation.dart';

import '../model/learner_profile.dart';
import '../model/learning_observation.dart';
import '../model/learning_recap.dart';
import '../model/learning_session.dart';

final class LearningSessionController extends ChangeNotifier {
  LearningSessionController({
    DateTime Function()? now,
    Duration Function()? elapsed,
    this.onCompleted,
  }) : _now = now ?? DateTime.now,
       _elapsed = elapsed ?? _startClock();

  static Duration Function() _startClock() {
    final stopwatch = Stopwatch()..start();
    return () => stopwatch.elapsed;
  }

  final DateTime Function() _now;
  final Duration Function() _elapsed;
  final Future<bool> Function(String profileId, String unit)? onCompleted;
  final _sessions = <String, _ProfileSession>{};
  Timer? _timer;
  ({String profileId, _ProfileSession profile, Duration since})? _running;
  LearnerProfile? _visibleProfile;
  String? _selectedId;
  bool _foreground = true;
  bool _manuallyPaused = false;
  bool _disposed = false;

  LearnerProfile? get _activeProfile =>
      _foreground && _visibleProfile?.id == _selectedId
      ? _visibleProfile
      : null;

  void showLearningFor(LearnerProfile? profile, {bool paused = false}) {
    if (_visibleProfile == profile && _manuallyPaused == paused) return;
    _visibleProfile = profile;
    _manuallyPaused = paused;
    _update();
  }

  void updateProfiles(String? selectedId, List<LearnerProfile> profiles) {
    if (_selectedId != selectedId) {
      _selectedId = selectedId;
      _update();
    }
    _sessions.removeWhere(
      (id, _) => !profiles.any((profile) => profile.id == id),
    );
  }

  void setForeground(bool foreground) {
    if (_foreground == foreground) return;
    _foreground = foreground;
    _update();
  }

  Duration? breakRemaining(String profileId) =>
      _sessions[profileId]?.time.breakRemaining(_now());

  LearningRecap? recapFor(String profileId) {
    final block = _sessions[profileId];
    if (block == null || block.completedUnit == null) return null;
    return LearningRecap(block.effort.efforts, block.rewardStatus);
  }

  void observe(String profileId, LearningObservation event) {
    if (_running?.profileId == profileId) {
      _running?.profile.effort.observe(event);
    }
  }

  void plan(String profileId) {
    if (_running?.profileId == profileId) _running?.profile.effort.plan();
  }

  void resume(String profileId) {
    final block = _sessions[profileId];
    if (_activeProfile?.id == profileId && block?.time.resume(_now()) == true) {
      block!
        ..completedUnit = null
        ..effort = LearningEffortJournal();
      _update();
    }
  }

  void retryReward(String profileId) {
    final block = _sessions[profileId];
    if (block != null && block.rewardStatus == UnitRewardStatus.failed) {
      unawaited(_award(profileId, block));
      notifyListeners();
    }
  }

  Future<void> _award(String profileId, _ProfileSession block) async {
    final callback = onCompleted;
    final unit = block.completedUnit;
    if (callback == null || unit == null) return;
    block.rewardStatus = UnitRewardStatus.pending;
    var status = UnitRewardStatus.failed;
    try {
      status = await callback(profileId, unit)
          ? UnitRewardStatus.earned
          : UnitRewardStatus.hidden;
    } on Exception {
      // The completed unit stays available for another save attempt.
    }
    if (_disposed || block.completedUnit != unit) return;
    block.rewardStatus = status;
    notifyListeners();
  }

  void _update() {
    _timer?.cancel();
    final now = _now();
    final elapsed = _elapsed();
    if (_running case final running?) {
      final block = running.profile;
      block.time.recordLearning(elapsed - running.since, now);
      if (block.time.learningRemaining == Duration.zero) {
        block
          ..completedUnit = LearningObservation.newAttempt()
          ..rewardStatus = UnitRewardStatus.hidden;
        unawaited(_award(running.profileId, block));
      }
      _running = null;
    }

    if (_activeProfile case final profile?) {
      final session = _sessions.putIfAbsent(
        profile.id,
        () => _ProfileSession(profile.grade),
      );
      final remaining = session.time.breakRemaining(now);
      if (remaining == null && !_manuallyPaused) {
        _running = (profileId: profile.id, profile: session, since: elapsed);
        _timer = Timer(session.time.learningRemaining, _update);
      } else if (remaining != null && remaining > Duration.zero) {
        final nextSecond =
            remaining.inMicroseconds % Duration.microsecondsPerSecond;
        _timer = Timer(
          nextSecond == 0
              ? const Duration(seconds: 1)
              : Duration(microseconds: nextSecond),
          _update,
        );
      }
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}

final class _ProfileSession {
  _ProfileSession(int grade) : time = LearningSession(grade);

  final LearningSession time;
  LearningEffortJournal effort = LearningEffortJournal();
  String? completedUnit;
  UnitRewardStatus rewardStatus = UnitRewardStatus.hidden;
}
