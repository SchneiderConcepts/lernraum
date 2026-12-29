import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/model/learning_observation.dart';
import 'package:lernraum/model/learning_progress.dart';
import 'package:lernraum/view/progress_report.dart';

void main() {
  testWidgets(
    'Daily activity counts each task once and keeps learning levels separate',
    (tester) async {
      final today = LearningObservation.today();
      const rules = ProgressRules();
      LearningObservation answer(
        String task, {
        String? day,
        String version = '1',
        String event = 'answer',
        String mode = 'practice',
        bool supported = false,
        bool transfer = false,
        bool correct = true,
      }) => LearningObservation(
        subject: 'mathematics',
        taskId: task,
        competency: 'demo',
        mode: mode,
        day: day,
        rules: version,
        event: event,
        correct: correct,
        supported: supported,
        transfer: transfer,
      );

      Future<void> showReport(List<LearningObservation> events) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: ListView(
                children: [
                  ProgressReport(
                    events: events,
                    competencies: const {'demo': 'Probeaufgaben'},
                    labels: const {},
                    rules: rules,
                  ),
                ],
              ),
            ),
          ),
        );
      }

      final otherDays = [
        answer('old-date', day: '2021-08-02'),
        answer('missing-date'),
        answer('bad-date', day: '2026-99-99'),
        answer('legacy', day: today, version: 'legacy'),
      ];
      await showReport([
        ...otherDays,
        answer('transfer', day: today, mode: 'assessment', transfer: true),
        answer('repeat', day: today, supported: true),
        answer('repeat', day: today),
        answer('repeat', day: today),
        answer('guided', day: today, supported: true, mode: 'guided'),
        answer('practice', day: today, correct: false),
        answer('unanswered', day: today, event: 'help'),
        answer('exploration', day: today, mode: 'exploration'),
      ]);
      expect(find.text(ReportText.today), findsOneWidget);
      expect(find.text(ReportText.dailyTasks(3)), findsOneWidget);
      expect(find.text(ReportText.dailyIndependent(1)), findsOneWidget);
      expect(find.text(ReportText.dailyAssisted(1)), findsOneWidget);
      expect(find.text(ReportText.longTerm), findsOneWidget);
      expect(find.text('Probeaufgaben'), findsWidgets);

      await showReport(otherDays);
      expect(find.text(ReportText.noActivityToday), findsOneWidget);
      expect(find.text(ReportText.longTerm), findsOneWidget);
    },
  );
}
