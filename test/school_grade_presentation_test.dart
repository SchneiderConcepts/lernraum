import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/view/companion_text.dart';
import 'package:lernraum/view/rounds.dart';

void main() {
  testWidgets(
    'A fourth-grade child keeps their presentation in first-grade practice',
    (tester) async {
      tester.view.physicalSize = const Size(680, 1100);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          home: RoundPage(
            grade: 1,
            schoolGrade: 4,
            kind: RoundKind.math,
            onObservation: (_) async {},
            tasks: const [
              {
                'id': 'first-grade',
                'grade': 1,
                'competency': 'round.math.addition',
                'a': 2,
                'b': 3,
                'op': '+',
                'instruction': 'Zähle zusammen.',
                'hint': 'Zähle zuerst 2.',
              },
            ],
          ),
        ),
      );
      expect(find.text('2 + 3 = ?'), findsOneWidget);
      await tester.tap(find.text(CompanionText.open));
      await tester.pumpAndSettle();
      await tester.tap(find.text(CompanionText.plan));
      await tester.pumpAndSettle();
      expect(find.text(CompanionText.reflectionPlan.first), findsOneWidget);
      expect(find.text(CompanionText.earlyPlan.first), findsNothing);

      await tester.enterText(
        find.byKey(const ValueKey('practice-answer')),
        '5',
      );
      await tester.ensureVisible(find.text('Prüfen'));
      await tester.tap(find.text('Prüfen'));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
      expect(find.byIcon(Icons.auto_awesome_outlined), findsNothing);
    },
  );
}
