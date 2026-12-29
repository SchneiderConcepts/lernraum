import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/controller/language_foundations_controller.dart';
import 'package:lernraum/model/language_foundations.dart';
import 'package:lernraum/model/language_foundations_content.dart';
import 'package:lernraum/view/language_foundations_page.dart';
import 'package:lernraum/view/language_foundations_text.dart';
import 'package:lernraum/view/read_aloud.dart';

void main() {
  test('Every topic has ten early and ten extended exercises', () {
    final ids = <String>{};
    for (final topic in FoundationTopic.values) {
      for (final grade in [1, 3]) {
        final exercises = LanguageFoundationsContent.forTopic(topic, grade);
        expect(exercises, hasLength(10));
        for (final exercise in exercises) {
          expect(ids.add(exercise.id), isTrue);
          expect(exercise.cards, isNotEmpty);
          expect(exercise.options, hasLength(3));
          expect(exercise.options.toSet(), hasLength(3));
          expect(exercise.passage.trim(), isNotEmpty);
          expect(exercise.hint.trim(), isNotEmpty);
          expect(exercise.explanation.trim(), isNotEmpty);
          expect(exercise.accepts(exercise.answerIndex), isTrue);
          expect(Iterable<int>.generate(3).where(exercise.isCorrect), [
            exercise.answerIndex,
          ]);
          expect(exercise.isCorrect(-1), isFalse);
        }
      }
    }
  });

  test(
    'Check guards, retry, and next preserve the voluntary exercise flow',
    () {
      final controller = LanguageFoundationsController(1);
      addTearDown(controller.dispose);

      controller.open(FoundationTopic.sounds);
      final firstExercise = controller.exercise;
      expect(controller.phase, FoundationPhase.study);
      controller.select(0);
      controller.check();
      expect(controller.choice, isNull);
      expect(controller.correct, isNull);

      controller.toggleCards();
      controller.beginQuestion();
      controller.select(2);
      controller.check();
      expect(controller.correct, isFalse);
      controller.next();
      expect(controller.exercise, firstExercise);
      controller.retry();
      expect(controller.cardsVisible, isTrue);
      expect(controller.choice, isNull);
      controller.select(10);
      expect(controller.canCheck, isFalse);

      controller.select(firstExercise!.answerIndex);
      controller.check();
      expect(controller.correct, isTrue);
      controller.next();
      expect(controller.exercise, isNot(firstExercise));
      expect(controller.phase, FoundationPhase.study);
      expect(controller.cardsVisible, isFalse);

      controller.beginQuestion();
      controller.select(controller.exercise!.answerIndex);
      controller.check();
      controller.next();
      expect(controller.topic, FoundationTopic.sounds);
      controller.beginQuestion();
      controller.select(controller.exercise!.answerIndex);
      controller.check();
      controller.next();
      expect(controller.topic, FoundationTopic.syllables);
      expect(controller.cardsVisible, isTrue);
      expect(controller.phase, FoundationPhase.choose);
      controller.closeTopic();
      expect(controller.exercise, isNull);
    },
  );

  testWidgets(
    'A child can solve the listening exercise with cards and no audio',
    (tester) async {
      tester.view.physicalSize = const Size(860, 1100);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        const MaterialApp(home: LanguageFoundationsPage(grade: 1)),
      );
      await tester.tap(
        find.byKey(const ValueKey('language-foundations-topic-listening')),
      );
      await tester.pumpAndSettle();
      final narrative = tester.widget<ReadAloud>(
        find.byKey(const ValueKey('listen-place-study')),
      );
      expect(narrative.autoStart, isTrue);
      expect(narrative.autoKey, isNotNull);
      expect(narrative.passage, contains('Der Rucksack steht neben der Tür.'));
      expect(find.text('Der Rucksack steht neben der Tür.'), findsNothing);

      await tester.tap(
        find.byKey(const ValueKey('language-foundations-cards')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Der Rucksack steht neben der Tür.'), findsOneWidget);
      await tester.tap(find.text(LanguageFoundationsText.question));
      await tester.pumpAndSettle();

      for (final (label, passage) in [
        ('Frage vorlesen', 'Wo steht der Rucksack?'),
        (
          'Geschichte anhören',
          'Auf dem Sessel liegt ein Buch. Der Rucksack steht neben der Tür.',
        ),
      ]) {
        final action = find.text(label, findRichText: true);
        expect(action.hitTestable(), findsOneWidget);
        final reader = find.ancestor(
          of: action,
          matching: find.byType(ReadAloud),
        );
        expect(tester.widget<ReadAloud>(reader).passage, passage);
      }
      final options = tester.widgetList<ReadAloud>(find.byType(ReadAloud));
      expect(
        options
            .where((element) => element.compact)
            .map((widget) => widget.passage),
        ['Neben der Tür.', 'Auf dem Sessel.', 'Unter dem Sessel.'],
      );
      await tester.tap(
        find.byKey(const ValueKey('language-foundations-option-1')),
      );
      await tester.pump();
      await tester.tap(find.text(LanguageFoundationsText.check));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Hör oder lies noch einmal. Suche den Satz, in dem der Rucksack vorkommt.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text(LanguageFoundationsText.retry));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('language-foundations-option-0')),
      );
      await tester.pump();
      await tester.tap(find.text(LanguageFoundationsText.check));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Der zweite Satz sagt, dass der Rucksack neben der Tür steht. Auf dem Sessel liegt das Buch.',
        ),
        findsOneWidget,
      );
      final feedback = tester.widget<ReadAloud>(
        find.byKey(const ValueKey('listen-place-solution')),
      );
      expect(feedback.autoStart, isTrue);
      await tester.tap(find.text(LanguageFoundationsText.next));
      await tester.pumpAndSettle();
      expect(
        find.text('Achte darauf, was zuerst und was danach passiert.'),
        findsOneWidget,
      );
    },
  );
}
