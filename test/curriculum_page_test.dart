import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/controller/curriculum_controller.dart';
import 'package:lernraum/model/curriculum.dart';
import 'package:lernraum/model/learning_observation.dart';
import 'package:lernraum/view/curriculum_page.dart';
import 'package:lernraum/view/curriculum_text.dart';

CurriculumCatalog _catalog() =>
    CurriculumCatalog.fromList(CurriculumSubject.german, [
      {
        'id': 'D1.01',
        'area': 'Text',
        'title': 'Eine Szene verstehen',
        'tasks': [
          {
            'kind': 'order',
            'prompt': 'Wähle die beiden Sätze in der richtigen Reihenfolge.',
            'hint': 'Lies zuerst den Anfang.',
            'explanation': 'Am Anfang kommt der Brief an.',
            'sequence': ['Der Brief kommt an.', 'Mia öffnet ihn.'],
          },
          {
            'kind': 'writing',
            'prompt': 'Schreib kurz auf, was Mia als Nächstes tut.',
            'hint': 'Überlege dir, was im Brief steht.',
            'explanation':
                'Dein Text passt, wenn er die Geschichte weitererzählt.',
            'steps': ['Mia kommt vor.', 'Meine Sätze passen zusammen.'],
          },
        ],
      },
    ]);

void main() {
  test('Curriculum answers resume with their help and attempt; writing stays unscored', () async {
    final catalog = _catalog();
    final events = <LearningObservation>[];
    Map<String, dynamic>? stored;
    final controller = CurriculumController(
      catalog,
      1,
      onObservation: (event) async => events.add(event),
      onCheckpoint: (checkpoint) => stored = checkpoint,
    )..selectGoal(catalog.goals.single);
    addTearDown(controller.dispose);
    expect(controller.orderTiles, ['Mia öffnet ihn.', 'Der Brief kommt an.']);
    controller.toggleHint();
    controller.toggleTile('Der Brief kommt an.');
    final restored = CurriculumController(
      catalog,
      1,
      onObservation: (event) async => events.add(event),
      checkpoint: stored,
    );
    addTearDown(restored.dispose);
    restored.toggleTile('Mia öffnet ihn.');
    await restored.submit();
    expect(events.single.correct, isTrue);
    expect(events.single.supported, isTrue);
    expect(events.single.taskId, 'curriculum:D1.01:1');
    expect(events.single.attemptId, stored?['attempt']);
    restored.selectTask(1);
    restored.setChecked(0, true);
    await restored.submit();
    expect(events, hasLength(1));
  });

  testWidgets(
    'Narrow curriculum lesson keeps writing ephemeral and uses a separate self-check',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final events = <LearningObservation>[];
      final saved = <Map<String, dynamic>>[];
      final controller = CurriculumController(
        _catalog(),
        1,
        onCheckpoint: saved.add,
        onObservation: (event) async => events.add(event),
      );
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(1.45)),
            child: child!,
          ),
          home: CurriculumPage(controller: controller),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Eine Szene verstehen'));
      await tester.pumpAndSettle();

      Future<void> tapText(String label) async {
        final finder = find.text(label);
        if (finder.evaluate().isEmpty) {
          await tester.scrollUntilVisible(
            finder,
            175,
            scrollable: find.byType(Scrollable).first,
          );
        }
        await tester.ensureVisible(finder);
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      await tapText('Mia öffnet ihn.');
      await tapText('Der Brief kommt an.');
      await tapText(CurriculumText.check);
      expect(events.single.correct, isFalse);
      await tapText(CurriculumText.next);
      final field = find.byType(TextField);
      await tester.ensureVisible(field);
      await tester.enterText(field, 'Eine Geschichte für Knopf');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      await tapText('Mia kommt vor.');
      expect(
        saved.last.toString(),
        isNot(contains('Eine Geschichte für Knopf')),
      );
      expect(saved.last['checked'], [0]);
      expect(events, hasLength(1));

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tapText(CurriculumText.resume);
      final editable = tester.widget<EditableText>(find.byType(EditableText));
      expect(editable.controller.text, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );
}
