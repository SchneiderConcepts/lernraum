import 'curriculum.dart';
import 'knowledge_catalog.dart';

typedef CoverageGoal = ({
  String id,
  String title,
  String area,
  CurriculumSubject subject,
  int grade,
  int taskCount,
});

/// Snapshot of the exercises actually shipped with the installed application.
final class KnowledgeCoverage {
  KnowledgeCoverage(
    Iterable<CurriculumCatalog> catalogs, {
    required this.source,
  }) : goals = List.unmodifiable([
         for (final catalog in catalogs)
           for (final goal in catalog.goals)
             (
               id: goal.id,
               title: goal.title,
               area: goal.area,
               subject: catalog.subject,
               grade: goal.grade,
               taskCount: goal.tasks.length,
             ),
       ]);

  final KnowledgeSource source;
  final List<CoverageGoal> goals;

  int get taskCount => goals.fold(0, (total, goal) => total + goal.taskCount);

  List<CoverageGoal> forGrade(CurriculumSubject subject, int grade) => [
    for (final goal in goals)
      if (goal.subject == subject && goal.grade == grade) goal,
  ];
}
