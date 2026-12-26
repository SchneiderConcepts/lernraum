import '../controller/curriculum_controller.dart';
import '../model/app_text.dart';
import '../model/curriculum.dart';
import '../model/messages.dart';

abstract final class CurriculumText {
  static String get grade => Messages.text('CurriculumText_grade');
  static String get empty => Messages.text('CurriculumText_empty');
  static String get pick => Messages.text('CurriculumText_pick');
  static String get resume => Messages.text('CurriculumText_resume');
  static String get topics => Messages.text('CurriculumText_topics');
  static String get previous => Messages.text('CurriculumText_previous');
  static String get next => Messages.text('CurriculumText_next');
  static String get answer => Messages.text('CurriculumText_answer');
  static String get check => Messages.text('CurriculumText_check');
  static String get hint =>
      Messages.text('CurriculumText_hint', channel: MessageChannel.help);
  static String get hideHint =>
      Messages.text('CurriculumText_hideHint', channel: MessageChannel.help);
  static String get order => Messages.text('CurriculumText_order');
  static String get orderChoose => Messages.text('CurriculumText_orderChoose');
  static String get reorder => Messages.text('CurriculumText_reorder');
  static String get checklist => Messages.text('CurriculumText_checklist');
  static String get selfCheck =>
      Messages.text('CurriculumText_selfCheck', channel: MessageChannel.help);
  static String get writing => Messages.text('CurriculumText_writing');
  static String get writingPrivacy =>
      Messages.text('CurriculumText_writingPrivacy');

  static String title(CurriculumSubject subject) => switch (subject) {
    CurriculumSubject.math => AppText.mathCurriculum,
    CurriculumSubject.german => AppText.germanCurriculum,
  };

  static String progress(int index, int length) => Messages.text(
    'CurriculumText_progress',
    values: {'value': index + 1, 'length': length},
  );
  static String gradeOption(int grade) =>
      Messages.text('CurriculumText_gradeOption', values: {'grade': grade});
  static String taskLabel(CurriculumGoal goal, int index) =>
      '${goal.title} · ${progress(index, goal.tasks.length)}';

  static String feedback(CurriculumFeedback feedback) => switch (feedback) {
    CurriculumFeedback.incomplete => Messages.text(
      'CurriculumText_feedback_incomplete',
    ),
    CurriculumFeedback.retry => Messages.text('CurriculumText_feedback_retry'),
    CurriculumFeedback.correct => Messages.text(
      'CurriculumText_feedback_correct',
    ),
    CurriculumFeedback.writeFailed => Messages.text(
      'CurriculumText_feedback_writeFailed',
    ),
  };
}
