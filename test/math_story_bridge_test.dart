import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/model/learning_observation.dart';
import 'package:lernraum/view/math_story_bridge.dart';
import 'package:lernraum/view/rounds.dart';

void main() {
  testWidgets('Reading support keeps the original story and response separate', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(680, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const story =
        'Mia hat 18 Murmeln. Sie verschenkt 7 davon. Wie viele Murmeln bleiben ihr?';
    final events = <LearningObservation>[];
    await tester.pumpWidget(
      MaterialApp(
        home: RoundPage(
          grade: 2,
          kind: RoundKind.math,
          interestId: 'nature',
          storyPractice: true,
          onObservation: (item) async => events.add(item),
          tasks: const [
            {
              'id': 'marbles',
              'grade': 2,
              'competency': 'round.math.subtraction',
              'a': 18,
              'b': 7,
              'op': '−',
              'instruction': 'Rechne.',
              'hint': 'Überlege dir einen ersten Schritt.',
              'contexts': {'nature': story},
            },
          ],
        ),
      ),
    );
    final answer = find.byKey(const ValueKey('practice-answer'));
    expect(find.text(story), findsOneWidget);
    expect(find.byKey(const ValueKey('practice-equation')), findsNothing);
    await tester.enterText(answer, '10');
    await tester.tap(find.text(MathStoryText.open));
    await tester.pumpAndSettle();
    expect(events.single.event, 'help');
    expect(events.single.helpKind, 'storyUnderstanding');

    await tester.tap(find.text(MathStoryText.original));
    await tester.pumpAndSettle();
    expect(find.text(story), findsOneWidget);
    await tester.tap(find.text(MathStoryText.original));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('story-sentence-0')));
    await tester.pumpAndSettle();
    expect(find.text(MathStoryText.otherQuestion), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('story-sentence-2')));
    await tester.pumpAndSettle();
    expect(find.text(MathStoryText.foundQuestion), findsOneWidget);
    await tester.tap(find.text(MathStoryText.next));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('story-sentence-1')));
    await tester.pumpAndSettle();
    expect(find.text(MathStoryText.foundAction), findsOneWidget);
    await tester.tap(find.text(MathStoryText.next));
    await tester.pumpAndSettle();
    expect(find.text(MathStoryText.bringAlong), findsOneWidget);
    expect(find.textContaining(RegExp(r'\b11\b')), findsNothing);
    expect(events, hasLength(1));

    await tester.tap(find.text(MathStoryText.leave));
    await tester.pumpAndSettle();
    expect(find.text(story), findsOneWidget);
    expect(tester.widget<TextField>(answer).controller?.text, '10');
    await tester.enterText(answer, '11');
    await tester.tap(find.text('Prüfen'));
    await tester.pumpAndSettle();
    expect(events.map((event) => event.event), ['help', 'answer']);
    expect(events.last.correct, isTrue);
    expect(events.last.supported, isTrue);
    expect(events.last.attemptId, events.first.attemptId);
  });
}
