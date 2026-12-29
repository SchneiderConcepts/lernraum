import 'dart:async';

import 'package:flutter/foundation.dart';

import '../model/learner_profile.dart';
import '../model/learning_observation.dart';
import '../model/learning_recap.dart';
import '../model/learning_session.dart';
import '../model/profile_preferences.dart';

enum StartPace { ready, easy, tired }

class DailyChoice {
  DailyChoice(this.date, this.pace, this.goal);
  final DateTime date;
  final StartPace pace;
  final int goal;
  final _attempted = <(String, String)>{};
  int get count => _attempted.length;
  bool _acknowledged = false;
  bool get acknowledged => _acknowledged;
  bool get reached => goal > 0 && count >= goal && !acknowledged;
}

final class LearningSessionController extends ChangeNotifier {
  LearningSessionController({
    DateTime Function()? now,
    Duration Function()? elapsed,
    this.onCompleted,
    this.preferences,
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
  final ProfilePreferences Function(String)? preferences;
  ProfilePreferences _prefs(String id) =>
      preferences?.call(id) ?? ProfilePreferences.defaultValues;
  final _choices = <String, DailyChoice>{};

  DailyChoice? choice(String id) {
    final item = _choices[id];
    final now = _now();
    if (item == null ||
        item.date.year != now.year ||
        item.date.month != now.month ||
        item.date.day != now.day) {
      return null;
    }
    return item;
  }

  Timer? _midnight;
  bool get offersEarlyHelp {
    final id = _selectedId;
    return id != null &&
        (choice(id)?.pace ?? StartPace.ready) != StartPace.ready;
  }

  void _expireChoices() {
    _choices.removeWhere((id, _) => choice(id) == null);
    if (_choices.isNotEmpty) _scheduleExpiry();
    notifyListeners();
  }

  void _scheduleExpiry() {
    _midnight?.cancel();
    final now = _now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    _midnight = Timer(tomorrow.difference(now), _expireChoices);
  }

  void choose(String id, StartPace pace, int goal) {
    if (id != _selectedId || !const [0, 1, 3].contains(goal)) return;
    _choices[id] = DailyChoice(_now(), pace, goal);
    _scheduleExpiry();
    notifyListeners();
  }

  void acknowledge(String id) {
    choice(id)?._acknowledged = true;
    notifyListeners();
  }

  bool _changed(LearnerProfile p) {
    final time = _sessions[p.id]?.time;
    if (time == null) return false;
    final prefs = _prefs(p.id);
    return time.limit !=
            LearningSession.learningLimit(p.grade, prefs.blockMinutes) ||
        time.pause.inMinutes != prefs.pauseMinutes;
  }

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
    if (_selectedId != selectedId || profiles.any(_changed)) {
      _selectedId = selectedId;
      _update(profiles);
    }
    _choices.removeWhere((id, _) => !profiles.any((p) => p.id == id));
    if (_choices.isEmpty) _midnight?.cancel();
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
      final plan = choice(profileId);
      if (plan != null &&
          plan.goal > 0 &&
          !plan.acknowledged &&
          !plan.reached &&
          event.answered &&
          event.mode != 'exploration' &&
          event.taskId.isNotEmpty &&
          plan._attempted.add((event.subject, event.taskId)) &&
          plan.reached) {
        notifyListeners();
      }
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

  void _complete(String id, _ProfileSession block) {
    block
      ..completedUnit = LearningObservation.newAttempt()
      ..rewardStatus = UnitRewardStatus.hidden;
    unawaited(_award(id, block));
  }

  void _update([List<LearnerProfile> profiles = const []]) {
    _timer?.cancel();
    final now = _now();
    final elapsed = _elapsed();
    if (_running case final running?) {
      final block = running.profile;
      block.time.recordLearning(elapsed - running.since, now);
      if (block.time.learningRemaining == Duration.zero) {
        _complete(running.profileId, block);
      }
      _running = null;
    }

    for (final p in profiles) {
      final block = _sessions[p.id];
      if (block == null || !_changed(p)) {
        continue;
      }
      final wasOnBreak = block.time.breakRemaining(now) != null;
      final prefs = _prefs(p.id);
      block.time.pause = Duration(minutes: prefs.pauseMinutes);
      block.time.changeGrade(p.grade, now, minutes: prefs.blockMinutes);
      if (!wasOnBreak && block.time.breakRemaining(now) != null) {
        _complete(p.id, block);
      }
    }

    if (_activeProfile case final profile?) {
      final session = _sessions.putIfAbsent(
        profile.id,
        () => _ProfileSession(profile.grade, _prefs(profile.id)),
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
    _midnight?.cancel();
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}

final class _ProfileSession {
  _ProfileSession(int grade, ProfilePreferences p)
    : time = LearningSession(
        grade,
        minutes: p.blockMinutes,
        pause: Duration(minutes: p.pauseMinutes),
      );

  final LearningSession time;
  LearningEffortJournal effort = LearningEffortJournal();
  String? completedUnit;
  UnitRewardStatus rewardStatus = UnitRewardStatus.hidden;
}
