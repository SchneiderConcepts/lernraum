import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/controller/learning_session_controller.dart';
import 'package:lernraum/model/learner_profile.dart';
import 'package:lernraum/model/learning_observation.dart';
import 'package:lernraum/model/profile_preferences.dart';

const first = LearnerProfile(id: 'demo', name: 'Mond', grade: 1);
const other = LearnerProfile(id: 'other', name: 'Stern', grade: 4);
void main() {
  testWidgets(
    'Individual limits count elapsed learning and preserve an ongoing break',
    (t) async {
      var prefs = const ProfilePreferences(blockMinutes: 5, pauseMinutes: 5);
      final time = t.binding.clock;
      final start = time.now();
      final c = LearningSessionController(
        now: time.now,
        elapsed: () => time.now().difference(start),
        preferences: (id) =>
            id == first.id ? prefs : ProfilePreferences.defaultValues,
      );
      addTearDown(c.dispose);
      c.updateProfiles(first.id, [first, other]);
      c.showLearningFor(first);
      await t.pump(const Duration(minutes: 4));
      c.showLearningFor(first, paused: true);
      await t.pump(const Duration(minutes: 2));
      expect(c.breakRemaining(first.id), isNull);
      c.showLearningFor(first);
      await t.pump(const Duration(minutes: 1));
      expect(c.breakRemaining(first.id), const Duration(minutes: 5));
      prefs = prefs.copyWith(pauseMinutes: 15);
      c.updateProfiles(first.id, [first, other]);
      expect(c.breakRemaining(first.id), const Duration(minutes: 5));
      await t.pump(const Duration(minutes: 5));
      c.resume(first.id);
      await t.pump(const Duration(minutes: 5));
      expect(c.breakRemaining(first.id), const Duration(minutes: 15));
      c.updateProfiles(other.id, [first, other]);
      c.showLearningFor(other);
      await t.pump(const Duration(minutes: 6));
      expect(c.breakRemaining(other.id), isNull);
    },
  );
  test('Goals count distinct responses and expire without saving a mood', () {
    var now = DateTime(2026, 1, 1);
    final c = LearningSessionController(now: () => now);
    addTearDown(c.dispose);
    c.updateProfiles(first.id, [first, other]);
    c.choose(first.id, StartPace.easy, 3);
    c.showLearningFor(first);
    void event(String id, [String type = 'answer']) => c.observe(
      first.id,
      LearningObservation(
        subject: 'german',
        taskId: id,
        competency: 'demo',
        correct: false,
        supported: false,
        mode: 'practice',
        event: type,
      ),
    );
    event('a', 'help');
    event('a', 'skip');
    event('b', 'pause');
    expect(c.choice(first.id)!.count, 0);
    event('a');
    event('a');
    event('b');
    expect(c.choice(first.id)!.count, 2);
    event('c');
    expect(c.choice(first.id)!.reached, isTrue);
    c.acknowledge(first.id);
    expect(c.choice(first.id)!.reached, isFalse);
    expect(c.choice(other.id), isNull);
    now = DateTime(2026, 1, 2);
    expect(c.choice(first.id), isNull);
    c.choose(first.id, StartPace.tired, 1);
    c.updateProfiles(other.id, [other]);
    expect(c.choice(first.id), isNull);
  });
  test('Saved time preferences accept older profiles and reject malformed durations', () {
    final data = const ProfilePreferences(
      blockMinutes: 5,
      pauseMinutes: 15,
    ).toMap();
    expect(ProfilePreferences.fromTransfer(data).pauseMinutes, 15);
    expect(ProfilePreferences.fromMap(data).blockMinutes, 5);
    expect(
      () => ProfilePreferences.fromTransfer({...data, 'blockMinutes': -2}),
      throwsFormatException,
    );
    expect(
      () => ProfilePreferences.fromTransfer({...data, 'pauseMinutes': 0}),
      throwsFormatException,
    );
    data
      ..remove('blockMinutes')
      ..remove('pauseMinutes');
    expect(ProfilePreferences.fromTransfer(data).pauseMinutes, 10);
    expect(ProfilePreferences.fromTransfer(data).blockMinutes, 0);
  });
}
