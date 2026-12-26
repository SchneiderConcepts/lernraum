import '../model/app_text.dart';
import '../model/curriculum.dart';
import '../model/knowledge_coverage.dart';
import '../model/messages.dart';

abstract final class KnowledgeCoverageText {
  static String get title => Messages.text(
    'KnowledgeCoverage_title',
    channel: MessageChannel.guardian,
  );

  static String get status => Messages.text(
    'KnowledgeCoverage_status',
    channel: MessageChannel.guardian,
  );

  static String get loading => Messages.text(
    'KnowledgeCoverage_loading',
    channel: MessageChannel.guardian,
  );

  static String get loadError => Messages.text(
    'KnowledgeCoverage_loadError',
    channel: MessageChannel.guardian,
  );

  static String get subjectLabel => Messages.text(
    'KnowledgeCoverage_subjectLabel',
    channel: MessageChannel.guardian,
  );

  static String get gradeLabel => Messages.text(
    'KnowledgeCoverage_gradeLabel',
    channel: MessageChannel.guardian,
  );

  static String get ris =>
      Messages.text('KnowledgeCoverage_ris', channel: MessageChannel.guardian);

  static String get annex => Messages.text(
    'KnowledgeCoverage_annex',
    channel: MessageChannel.guardian,
  );

  static String summary(int goals, int tasks) => Messages.text(
    'KnowledgeCoverage_summary',
    values: {'goals': goals, 'tasks': tasks},
    channel: MessageChannel.guardian,
  );

  static String listing(CurriculumSubject subject, int grade) => Messages.text(
    'KnowledgeCoverage_listing',
    values: {'subject': subjectName(subject), 'grade': gradeName(grade)},
    channel: MessageChannel.guardian,
  );

  static String taskCount(int count) => Messages.text(
    'KnowledgeCoverage_taskCount',
    values: {'count': count},
    channel: MessageChannel.guardian,
  );

  static String subjectName(CurriculumSubject subject) => switch (subject) {
    CurriculumSubject.math => AppText.guardianMath,
    CurriculumSubject.german => AppText.guardianGerman,
  };

  static String gradeName(int grade) =>
      AppText.gradeNumber(grade, channel: MessageChannel.guardian);

  static String goalTitle(CoverageGoal goal) {
    final key = "KnowledgeCoverage_goal_${goal.id.replaceAll('.', '_')}";
    final title = Messages.text(key, channel: MessageChannel.guardian);
    return key == title ? goal.title : title;
  }

  static String area(String area) {
    final key = switch (area) {
      'Zahlen und Daten' => 'KnowledgeCoverage_areas_numbers',
      'Operationen' => 'KnowledgeCoverage_areas_operations',
      'Größen' => 'KnowledgeCoverage_areas_measures',
      'Ebene und Raum' => 'KnowledgeCoverage_areas_geometry',
      'Hören und Sprechen' => 'KnowledgeCoverage_areas_listening',
      'Lesen' => 'KnowledgeCoverage_areas_reading',
      'Verfassen von Texten' => 'KnowledgeCoverage_areas_writing',
      'Rechtschreiben und Sprachbetrachtung' =>
        'KnowledgeCoverage_areas_spelling',
      _ => null,
    };
    return key == null
        ? area
        : Messages.text(key, channel: MessageChannel.guardian);
  }
}
