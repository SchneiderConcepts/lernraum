import 'package:lernraum/view/practice_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/model/dot_pattern.dart';
import 'package:lernraum/model/messages.dart';
import 'package:lernraum/view/subitizing_page.dart';
import 'package:lernraum/view/subitizing_text.dart';
import 'package:lernraum/view/workshops.dart';

void main() {
  test('Small and grouped patterns count only filled positions', () {
    expect(DotPattern.small.map((pattern) => pattern.total), [2, 3, 4, 2, 5]);
    expect(DotPattern.grouped.first.groups.map((group) => group.total), [6, 2]);
    expect(DotPattern.grouped.map((pattern) => pattern.total), [
      8,
      9,
      7,
      12,
      8,
    ]);
    for (final pattern in [...DotPattern.small, ...DotPattern.grouped]) {
      expect(pattern.matches(pattern.total), isTrue);
      expect(pattern.matches(pattern.total + 1), isFalse);
      for (final group in pattern.groups) {
        expect(group.rows.every((row) => row.length == group.columns), isTrue);
      }
    }
  });

  testWidgets(
    'Workshop opens private practice with voluntary cover and a text alternative',
    (tester) async {
      Messages.configure(ui: 'de_AT', guardian: 'de_AT', help: 'de_AT');
      tester.view.physicalSize = const Size(390, 1050);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      var observations = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: WorkshopPage(
            grade: 1,
            kind: WorkshopKind.number,
            tasks: const [],
            onObservation: (_) async => observations++,
            onActivity: (_) async => observations++,
          ),
        ),
      );
      Future<void> tap(String label) async {
        final findLabel = find.text(label);
        await tester.ensureVisible(findLabel);
        await tester.tap(findLabel);
        await tester.pumpAndSettle();
      }

      await tester.tap(find.byTooltip('Übung wechseln'));
      await tester.pumpAndSettle();
      await tap(SubitizingText.open);
      expect(find.byType(SubitizingPage), findsOneWidget);
      expect(find.text(SubitizingText.smallPrompt), findsOneWidget);
      await tester.pump(const Duration(seconds: 10));
      expect(find.text(SubitizingText.cover), findsOneWidget);
      await tap(SubitizingText.cover);
      await tester.pump(const Duration(seconds: 10));
      expect(find.text(SubitizingText.hidden), findsOneWidget);
      expect(find.textContaining('Zeile'), findsNothing);
      await tap(SubitizingText.textAlternative);
      expect(find.text(SubitizingText.hidden), findsOneWidget);
      await tap(SubitizingText.show);
      expect(
        find.text('Gruppe 1\nZeile 1: Punkt, frei\nZeile 2: frei, Punkt'),
        findsOneWidget,
      );
      expect(find.text(SubitizingText.correct), findsNothing);

      final answer = find.byKey(const ValueKey('subitizing-answer'));
      expect(find.text(SubitizingText.next), findsNothing);
      await tester.enterText(answer, '3');
      await tester.pumpAndSettle();
      await tap(SubitizingText.check);
      expect(find.text(SubitizingText.tryAgain), findsOneWidget);
      expect(find.text(SubitizingText.next), findsNothing);
      await tester.enterText(answer, '2');
      await tester.pumpAndSettle();
      await tap(SubitizingText.check);
      expect(find.text(SubitizingText.correct), findsOneWidget);

      expect(find.text(SubitizingText.check), findsNothing);
      await tap(SubitizingText.next);
      expect(tester.widget<TextField>(answer).controller!.text, isEmpty);
      expect(find.text(SubitizingText.correct), findsNothing);
      await tester.enterText(answer, '3');
      await tester.pumpAndSettle();
      await tap(SubitizingText.check);
      expect(find.text(SubitizingText.correct), findsOneWidget);
      await tester.tap(find.byType(PracticeSwitch));
      await tester.pumpAndSettle();
      await tap(SubitizingText.grouped);
      expect(find.text(SubitizingText.groupPrompt), findsOneWidget);
      expect(find.textContaining('Gruppe 2'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(WorkshopPage), findsOneWidget);
      expect(observations, 0);
      expect(tester.takeException(), isNull);
    },
  );
}
