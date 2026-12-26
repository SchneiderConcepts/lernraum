import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/controller/knowledge_controller.dart';
import 'package:lernraum/model/curriculum.dart';
import 'package:lernraum/model/messages.dart';
import 'package:lernraum/view/knowledge_coverage_page.dart';
import 'package:lernraum/view/knowledge_coverage_text.dart';
import 'package:lernraum/view/knowledge_page.dart';
import 'package:lernraum/view/knowledge_text.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Coverage counts the bundled original and practice tasks', () async {
    final coverage = await KnowledgeController.readCurriculumCoverage();
    expect(coverage.goals, hasLength(80));
    expect(coverage.taskCount, 400);
    expect(coverage.goals.map((goal) => goal.id).toSet(), hasLength(80));
    for (final subject in CurriculumSubject.values) {
      final original = jsonDecode(
        File('assets/curriculum/${subject.name}.json').readAsStringSync(),
      ) as List;
      final practice = jsonDecode(
        File('assets/practice/${subject.name}.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      final counts = {
        for (final entry in original)
          entry['id']:
              (entry['tasks'] as List).length +
              (practice[entry['id']] as List).length,
      };
      for (var grade = 1; grade <= 4; grade++) {
        final goals = coverage.forGrade(subject, grade);
        expect(goals, hasLength(10));
        for (final goal in goals) {
          expect(goal.taskCount, counts[goal.id]);
        }
        expect(goals.map((goal) => goal.area), everyElement(isNotEmpty));
      }
    }
    expect(coverage.source.id, 'ris-annex');
    expect(coverage.source.url.host, 'ris.bka.gv.at');
  });

  test('Every actual goal and learning area is available in Turkish', () async {
    final coverage = await KnowledgeController.readCurriculumCoverage();
    addTearDown(() {
      Messages.configure(ui: 'de_AT', guardian: 'de_AT', help: 'de_AT');
    });
    Messages.configure(ui: 'de_AT', guardian: 'tr_TR', help: 'de_AT');
    for (final goal in coverage.goals) {
      expect(KnowledgeCoverageText.goalTitle(goal), isNot(goal.title));
      expect(KnowledgeCoverageText.area(goal.area), isNot(goal.area));
    }
  });

  testWidgets('Parents can filter, read counts, and look up the RIS source', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(780, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(() {
      Messages.configure(ui: 'de_AT', guardian: 'de_AT', help: 'de_AT');
    });
    Messages.configure(ui: 'de_AT', guardian: 'tr_TR', help: 'de_AT');
    await tester.pumpWidget(
      MaterialApp(home: KnowledgeCoveragePage(isUnlocked: () => true)),
    );
    await tester.runAsync(() async {
      await KnowledgeController.readCurriculumCoverage();
    });
    await tester.pumpAndSettle();

    expect(find.text('80 öğrenme hedefi · 400 alıştırma'), findsOneWidget);
    expect(find.text(KnowledgeCoverageText.status), findsOneWidget);
    await tester.tap(find.text(KnowledgeCoverageText.ris));
    await tester.pumpAndSettle();
    expect(
      tester
          .widgetList<SelectableText>(find.byType(SelectableText))
          .single
          .data,
      contains('ris.bka.gv.at'),
    );
    await tester.tap(find.text(KnowledgeCoverageText.ris));
    await tester.pumpAndSettle();

    final subjectField = find.byKey(
      const ValueKey('knowledge-coverage-subject'),
    );
    tester.widget<DropdownButton<CurriculumSubject>>(subjectField).onChanged!(
      CurriculumSubject.german,
    );
    await tester.pumpAndSettle();
    final gradeField = find.byKey(const ValueKey('knowledge-coverage-grade'));
    tester.widget<DropdownButton<int>>(gradeField).onChanged!(4);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('M1.01')), findsNothing);
    final firstGoal = find.byKey(const ValueKey('D4.01'));
    expect(firstGoal, findsOneWidget);
    expect(
      find.descendant(of: firstGoal, matching: find.text('Dinleme ve konuşma')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: firstGoal, matching: find.text('5 alıştırma')),
      findsOneWidget,
    );
  });

  testWidgets('The coverage view closes when the guardian area locks', (
    tester,
  ) async {
    final unlocked = ValueNotifier(true);
    addTearDown(unlocked.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ValueListenableBuilder(
            valueListenable: unlocked,
            builder: (_, canRead, _) => canRead
                ? SingleChildScrollView(
                    child: KnowledgeEntry(isUnlocked: () => unlocked.value),
                  )
                : const SizedBox.shrink(),
          ),
        ),
      ),
    );
    await tester.tap(find.text(KnowledgeText.title));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text(KnowledgeCoverageText.title));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(KnowledgeCoveragePage), findsOneWidget);
    unlocked.value = false;
    await tester.pumpAndSettle();
    expect(find.byType(KnowledgeCoveragePage), findsNothing);
  });
}
