import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/controller/learning_session_controller.dart';
import 'package:lernraum/model/learner_profile.dart';
import 'package:lernraum/model/learning_observation.dart';
import 'package:lernraum/model/learning_recap.dart';
import 'package:lernraum/model/learning_session.dart';
import 'package:lernraum/view/learning_session_routes.dart';

const _first = LearnerProfile(id: 'demo-one', name: 'Wolke', grade: 1);
const _second = LearnerProfile(id: 'demo-two', name: 'Stern', grade: 4);
const _profiles = [_first, _second];

LearningSessionController _controller(
  WidgetTester tester, {
  Future<bool> Function(String, String)? onCompleted,
}) {
  final clock = tester.binding.clock;
  final start = clock.now();
  return LearningSessionController(
    now: clock.now,
    elapsed: () => clock.now().difference(start),
    onCompleted: onCompleted,
  )..updateProfiles(_first.id, _profiles);
}

void main() {
  testWidgets(
    'Grade changes count elapsed minutes and preserve a running break',
    (tester) async {
      final c = _controller(tester);
      addTearDown(c.dispose);
      c.updateProfiles(_second.id, _profiles);
      c.showLearningFor(_second);
      await tester.pump(const Duration(minutes: 1));
      c.showLearningFor(null);
      final younger = _second.withGrade(1);
      c.updateProfiles(younger.id, [_first, younger]);
      c.showLearningFor(younger);
      await tester.pump(const Duration(minutes: 9));
      expect(c.breakRemaining(younger.id), const Duration(minutes: 10));
      await tester.pump(const Duration(minutes: 2));
      c.updateProfiles(_second.id, _profiles);
      expect(c.breakRemaining(_second.id), const Duration(minutes: 8));
      await tester.pump(const Duration(minutes: 8));
      c.resume(_second.id);
      await tester.pump(const Duration(minutes: 49));
      expect(c.breakRemaining(_second.id), isNull);
      await tester.pump(const Duration(minutes: 1));
      expect(c.breakRemaining(_second.id), const Duration(minutes: 10));
    },
  );

  testWidgets(
    'Shortening a completed limit triggers just one break for that profile',
    (tester) async {
      var count = 0;
      final c = _controller(
        tester,
        onCompleted: (_, _) async {
          count++;
          return true;
        },
      );
      addTearDown(c.dispose);
      c.showLearningFor(_first);
      await tester.pump(const Duration(minutes: 6));
      final older = _first.withGrade(4);
      c.updateProfiles(older.id, [older, _second]);
      await tester.pump(const Duration(minutes: 5));
      expect(c.breakRemaining(_first.id), isNull);
      c.updateProfiles(_first.id, _profiles);
      c.updateProfiles(_first.id, _profiles);
      expect(c.breakRemaining(_first.id), const Duration(minutes: 10));
      expect(c.breakRemaining(_second.id), isNull);
      expect(count, 1);
    },
  );

  test(
    'Each school grade has its own learning limit and a ten-minute break',
    () {
      final beginning = DateTime.utc(2026, 12, 1, 10);
      for (final (index, minutes) in const [10, 30, 45, 50].indexed) {
        final session = LearningSession(index + 1);
        final almost = Duration(minutes: minutes, milliseconds: -1);
        session.recordLearning(almost, beginning.add(almost));
        expect(session.learningRemaining, const Duration(milliseconds: 1));
        expect(session.breakRemaining(beginning.add(almost)), isNull);

        final deadline = beginning.add(Duration(minutes: minutes));
        session.recordLearning(const Duration(milliseconds: 1), deadline);
        expect(session.breakRemaining(deadline), const Duration(minutes: 10));
        expect(
          session.resume(deadline.add(const Duration(minutes: 9))),
          isFalse,
        );
        expect(
          session.resume(deadline.add(const Duration(minutes: 10))),
          isTrue,
        );
        expect(session.learningRemaining, Duration(minutes: minutes));
      }
    },
  );

  testWidgets(
    'Only foreground learning counts and profiles retain their time',
    (tester) async {
      final controller = _controller(tester);
      addTearDown(controller.dispose);
      controller.showLearningFor(_first);
      await tester.pump(const Duration(minutes: 4));
      controller.showLearningFor(_first, paused: true);
      await tester.pump(const Duration(minutes: 12));
      expect(controller.breakRemaining(_first.id), isNull);

      controller.showLearningFor(_first);
      await tester.pump(const Duration(minutes: 2));
      controller.setForeground(false);
      await tester.pump(const Duration(minutes: 12));
      expect(controller.breakRemaining(_first.id), isNull);
      controller.setForeground(true);

      controller.showLearningFor(null);
      controller.updateProfiles(_second.id, _profiles);
      controller.showLearningFor(_second);
      await tester.pump(const Duration(minutes: 11));
      expect(controller.breakRemaining(_second.id), isNull);

      controller.showLearningFor(null);
      controller.updateProfiles(_first.id, _profiles);
      controller.showLearningFor(_first);
      await tester.pump(const Duration(minutes: 4));
      expect(controller.breakRemaining(_first.id), const Duration(minutes: 10));
      controller.resume(_first.id);
      expect(controller.breakRemaining(_first.id), const Duration(minutes: 10));

      controller.setForeground(false);
      await tester.pump(const Duration(minutes: 10));
      controller.setForeground(true);
      expect(controller.breakRemaining(_first.id), Duration.zero);
      controller.resume(_first.id);
      expect(controller.breakRemaining(_first.id), isNull);
      controller.showLearningFor(null);
    },
  );

  testWidgets('A learning block reflects effort and earns a single reward', (
    tester,
  ) async {
    final completed = <({String profileId, String unit})>[];
    final controller = _controller(
      tester,
      onCompleted: (profile, unit) async {
        completed.add((profileId: profile, unit: unit));
        return true;
      },
    );
    addTearDown(controller.dispose);
    const answer = LearningObservation(
      subject: 'math',
      taskId: 'demo-task',
      competency: 'number',
      correct: false,
      supported: true,
      mode: 'practice',
    );
    controller.showLearningFor(_first);
    controller.observe(_first.id, answer);
    controller.observe(_first.id, answer);
    controller.plan(_first.id);
    await tester.pump(const Duration(minutes: 10));
    final result = controller.recapFor(_first.id)!;
    expect(result.efforts, LearningEffort.values.toSet());
    expect(result.reward, UnitRewardStatus.earned);
    controller.showLearningFor(null);
    controller.showLearningFor(_first);
    await tester.pump(const Duration(minutes: 10));
    expect(completed, hasLength(1));
    expect(completed.single.profileId, _first.id);
    controller.resume(_first.id);
    expect(controller.recapFor(_first.id), isNull);
    controller.showLearningFor(null);
  });

  testWidgets('A break preserves input and stays due after leaving a lesson', (
    tester,
  ) async {
    final controller = _controller(tester);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        navigatorObservers: [LearningSessionObserver(controller)],
        builder: (_, child) =>
            LearningSessionScope(controller: controller, child: child!),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(
                LearningPageRoute<void>(
                  profile: _first,
                  builder: (context) => Scaffold(
                    body: TextButton(
                      onPressed: () => Navigator.of(context).push(
                        LearningPageRoute.child<void>(
                          context,
                          (_) => const Scaffold(body: TextField()),
                        ),
                      ),
                      child: const Text('Übung öffnen'),
                    ),
                  ),
                ),
              ),
              child: const Text('Lernen'),
            ),
          ),
        ),
      ),
    );
    Future<void> open(String label) async {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    await open('Lernen');
    await tester.pump(const Duration(minutes: 4));
    await open('Übung öffnen');
    await tester.enterText(find.byType(TextField), '42');
    await tester.pump(const Duration(minutes: 6));
    expect(find.text('Lernpause'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(find.text('Weiterlernen'), findsNothing);
    await tester.pump(const Duration(minutes: 10));
    await open('Weiterlernen');
    expect(find.text('42'), findsOneWidget);

    await tester.pump(const Duration(minutes: 10));
    await open('Zur Startseite');
    expect(find.text('Lernen'), findsOneWidget);
    await open('Lernen');
    expect(find.text('Lernpause'), findsOneWidget);
    expect(find.text('Weiterlernen'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    controller.setForeground(false);
  });
}
