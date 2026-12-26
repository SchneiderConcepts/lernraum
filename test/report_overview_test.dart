import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/model/learning_observation.dart';
import 'package:lernraum/model/learning_progress.dart';
import 'package:lernraum/model/report_overview.dart';
import 'package:lernraum/model/practice_catalog.dart';
import 'package:lernraum/view/progress_report.dart';
import 'package:lernraum/view/overview_text.dart';

LearningObservation item(
  String task, {
  String day = '2026-03-01',
  bool correct = false,
  String event = 'answer',
  String? attempt = 'a',
  String mode = 'practice',
}) => LearningObservation(
  subject: 'mathematics',
  taskId: task,
  competency: 'curriculum:M2.01',
  correct: correct,
  supported: false,
  mode: mode,
  event: event,
  day: day,
  attemptId: attempt,
  helpKind: event == 'help' ? 'visual' : null,
);
void main() {
  const rules = ProgressRules();
  test('The last scored answer per task and day replaces retries', () {
    final progress = LearningProgress([
      item('x'),
      item('x', day: '2026-03-02', correct: true),
      item('y', event: 'help'),
      item('y', correct: true),
      item('z'),
      item('ignore', mode: 'guided'),
      item('skip', event: 'skip'),
      item('pause', event: 'pause'),
    ], rules);
    final view = TopicSnapshot(progress);
    expect(
      [view.total, view.independent, view.assisted, view.wrong],
      [3, 1, 1, 1],
    );
    expect(view.days.length, 2);
    expect(view.days.values.first['x'], PracticeOutcome.incorrect);
    expect(view.days.values.last['x'], PracticeOutcome.independent);
    expect(progress.difficulty, isNull);
  });
  test('Help uses the next matching answer only and excludes exploration', () {
    final results = HelpResults.collect([
      item('x', event: 'help'),
      item('x'),
      item('x', correct: true),
      item('y', event: 'help'),
      item('y', attempt: 'b', correct: true),
      item('z', correct: true),
      item('z', event: 'help', attempt: null),
      item('a', event: 'help'),
      item('a', correct: true),
      item('other', mode: 'exploration', event: 'help'),
    ], rules)['visual']!;
    expect([results.opened, results.answered, results.correct], [4, 2, 1]);
  });
  testWidgets(
    'A repeated crossing difficulty is not also an isolated subtraction error',
    (tester) async {
      const topic = PracticeCatalog.subtraction;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListView(
              children: [
                ProgressReport(
                  events: [
                    for (final e in [
                      item('x'),
                      item('y', day: '2026-03-02'),
                      item('a', correct: true),
                      item('b', correct: true),
                      item('c', correct: true),
                    ])
                      LearningObservation.fromJson({
                        ...e.toJson(),
                        'competency': topic,
                      }),
                  ],
                  competencies: const {topic: 'Minus'},
                  labels: const {},
                  crossingTasks: const {'x', 'y', 'a'},
                  rules: rules,
                ),
              ],
            ),
          ),
        ),
      );
      expect(find.text(ReportText.focus), findsOneWidget);
      expect(find.text(OverviewText.early), findsNothing);
      final format = MaterialLocalizations.of(
        tester.element(find.byType(ProgressReport)),
      );
      expect(
        find.text(
          OverviewText.recent(format.formatCompactDate(DateTime(2026, 3, 2))),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('One day shows early observations, tasks and unvisited goals', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            children: [
              ProgressReport(
                events: [
                  item('x'),
                  item('y', event: 'help'),
                  item('y', correct: true),
                ],
                rules: rules,
                competencies: const {
                  'curriculum:M2.01': 'Zehner',
                  'curriculum:M2.02': 'Mengen',
                },
                labels: const {'x': '47 − 5', 'y': '29 − 8'},
              ),
            ],
          ),
        ),
      ),
    );
    expect(find.text(OverviewText.early), findsOneWidget);
    expect(find.text(ReportText.focus), findsNothing);
    expect(find.text(OverviewText.counts(2, 0, 1, 1)), findsOneWidget);
    expect(find.text(OverviewText.helpNumbers(1, 1, 1)), findsOneWidget);
    await tester.tap(find.text(OverviewText.details));
    await tester.pumpAndSettle();
    expect(find.text('47 − 5'), findsOneWidget);
    await tester.ensureVisible(find.text(OverviewText.curriculum));
    await tester.pumpAndSettle();
    await tester.tap(find.text(OverviewText.curriculum));
    await tester.pumpAndSettle();
    expect(find.text(OverviewText.goals(1, 2)), findsOneWidget);
  });
}
