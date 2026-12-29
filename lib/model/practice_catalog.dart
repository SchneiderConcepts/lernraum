import 'round_task.dart';
import 'number_board.dart';
import 'workshop_task.dart';

final class PracticeChoice {
  const PracticeChoice.round(
    RoundKind this.round,
    this.grade,
    this.taskIds, {
    this.interest,
  }) : workshop = null;

  const PracticeChoice.workshop(WorkshopKind this.workshop, this.taskIds)
    : round = null,
      grade = null,
      interest = null;

  final RoundKind? round;
  final WorkshopKind? workshop;
  final int? grade;
  final List<String> taskIds;
  final String? interest;
}

abstract final class PracticeCatalog {
  static const subtraction = 'round.math.subtraction';
  static const crossing = '$subtraction.crossing';
  static const stories = '$subtraction.stories';

  static PracticeChoice? warmUp(
    Iterable<Map<String, dynamic>> tasks,
    int grade,
  ) {
    final choices = tasks
        .where(
          (task) =>
              task['grade'] == grade &&
              task['op'] == '+' &&
              task['transfer'] != true,
        )
        .toList();
    int total(Map<String, dynamic> item) =>
        (item['a'] as int) + (item['b'] as int);
    choices.sort((a, b) => total(a).compareTo(total(b)));
    if (choices.isEmpty) return null;
    return PracticeChoice.round(
      RoundKind.math,
      grade,
      choices.take(3).map((t) => t['id'] as String).toList(),
    );
  }

  static bool crossesTen(Map<String, dynamic> task) {
    return task['competency'] == subtraction &&
        (task['a'] as int) % 10 < (task['b'] as int) % 10;
  }

  static PracticeChoice? round(
    RoundKind kind,
    Iterable<Map<String, dynamic>> catalog,
    int preferredGrade,
    String competency, {
    bool nearby = false,
    String? preferredTask,
  }) {
    final candidates = catalog
        .where(
          (task) => switch (competency) {
            crossing => crossesTen(task),
            stories =>
              task['competency'] == subtraction && task['contexts'] is Map,
            'language.listening.comprehension' => false,
            _ => task['competency'] == competency,
          },
        )
        .toList();
    final grades =
        candidates.map((task) => task['grade'] as int).toSet().toList()
          ..sort((a, b) {
            final distance = (a - preferredGrade).abs().compareTo(
              (b - preferredGrade).abs(),
            );
            return distance == 0 ? a.compareTo(b) : distance;
          });
    if (grades.isEmpty || (!nearby && !grades.contains(preferredGrade))) {
      return null;
    }
    final grade = grades.first;
    final ids = candidates
        .where((task) => task['grade'] == grade)
        .map((task) => task['id'] as String)
        .toList();
    if (preferredTask != null && ids.remove(preferredTask)) {
      ids.insert(0, preferredTask);
    }
    return PracticeChoice.round(
      kind,
      grade,
      ids,
      interest: competency == stories ? 'nature' : null,
    );
  }

  static PracticeChoice? workshop(
    WorkshopKind kind,
    Iterable<Map<String, dynamic>> catalog,
    int grade,
    String competency,
  ) {
    final candidates = catalog
        .where(
          (task) =>
              task['competency'] == competency && task['transfer'] != true,
        )
        .toList();
    if (candidates.isEmpty) return null;
    final scope = kind == WorkshopKind.number
        ? NumberBoard.gradeRanges[grade]
        : grade;
    final scopeField = kind == WorkshopKind.number ? 'range' : 'grade';
    final matching = candidates.where((task) => task[scopeField] == scope);
    final task = matching.firstOrNull ?? candidates.first;
    return PracticeChoice.workshop(kind, [task['id'] as String]);
  }
}
