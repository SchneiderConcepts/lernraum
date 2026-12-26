import 'storybook.dart';

import 'package:flutter/material.dart';

import '../controller/knowledge_controller.dart';
import '../model/curriculum.dart';
import '../model/knowledge_coverage.dart';
import 'knowledge_coverage_text.dart';
import 'learning_layout.dart';
import 'learning_text.dart';

class KnowledgeCoveragePage extends StatefulWidget {
  const KnowledgeCoveragePage({required this.isUnlocked, super.key});

  final bool Function() isUnlocked;

  @override
  State<KnowledgeCoveragePage> createState() => _KnowledgeCoveragePageState();
}

class _KnowledgeCoveragePageState extends State<KnowledgeCoveragePage> {
  late final _coverage = KnowledgeController.readCurriculumCoverage();
  CurriculumSubject _subject = CurriculumSubject.math;
  int _grade = 1;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      flexibleSpace: const ForestCanopy(),
      title: Text(KnowledgeCoverageText.title),
    ),
    body: widget.isUnlocked()
        ? SafeArea(
            child: FutureBuilder(
              future: _coverage,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return LinearProgressIndicator(
                    semanticsLabel: KnowledgeCoverageText.loading,
                  );
                }
                if (!snapshot.hasData) {
                  return Padding(
                    padding: learningPagePadding(context),
                    child: Semantics(
                      liveRegion: true,
                      child: Text(KnowledgeCoverageText.loadError),
                    ),
                  );
                }
                return _list(snapshot.requireData);
              },
            ),
          )
        : const SizedBox.shrink(),
  );

  Widget _list(KnowledgeCoverage coverage) {
    final theme = Theme.of(context);
    final goals = coverage.forGrade(_subject, _grade);
    final grades = [
      for (final grade in coverage.goals.map((goal) => goal.grade).toSet())
        grade,
    ]..sort();
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: ListView.builder(
          padding: learningPagePadding(context),
          itemCount: goals.length + 1,
          itemBuilder: (_, index) {
            if (index > 0) return _goalTile(goals[index - 1]);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    KnowledgeCoverageText.summary(
                      coverage.goals.length,
                      coverage.taskCount,
                    ),
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                Text(KnowledgeCoverageText.status),
                ExpansionTile(
                  title: Text(KnowledgeCoverageText.ris),
                  childrenPadding: const EdgeInsets.all(12),
                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(KnowledgeCoverageText.annex),
                    LearningText.instruction(coverage.source.edition),
                    SelectableText(coverage.source.url.toString()),
                  ],
                ),
                _filters(grades),
                Semantics(
                  header: true,
                  liveRegion: true,
                  child: Text(
                    KnowledgeCoverageText.listing(_subject, _grade),
                    style: theme.textTheme.titleLarge,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _filters(List<int> grades) {
    return LearningFields(
      children: [
        InputDecorator(
          decoration: InputDecoration(
            labelText: KnowledgeCoverageText.subjectLabel,
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton(
              key: const ValueKey('knowledge-coverage-subject'),
              isExpanded: true,
              value: _subject,
              items: [
                for (final subject in CurriculumSubject.values)
                  DropdownMenuItem(
                    value: subject,
                    child: Text(KnowledgeCoverageText.subjectName(subject)),
                  ),
              ],
              onChanged: (subject) {
                if (subject != null) setState(() => _subject = subject);
              },
            ),
          ),
        ),
        InputDecorator(
          decoration: InputDecoration(
            labelText: KnowledgeCoverageText.gradeLabel,
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton(
              key: const ValueKey('knowledge-coverage-grade'),
              isExpanded: true,
              value: _grade,
              items: [
                for (final grade in grades)
                  DropdownMenuItem(
                    value: grade,
                    child: Text(KnowledgeCoverageText.gradeName(grade)),
                  ),
              ],
              onChanged: (grade) {
                if (grade != null) setState(() => _grade = grade);
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _goalTile(CoverageGoal goal) => ListTile(
    key: ValueKey(goal.id),
    contentPadding: EdgeInsets.zero,
    title: Text('${goal.id} · ${KnowledgeCoverageText.goalTitle(goal)}'),
    subtitle: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(KnowledgeCoverageText.area(goal.area)),
        Text(KnowledgeCoverageText.taskCount(goal.taskCount)),
      ],
    ),
  );
}
