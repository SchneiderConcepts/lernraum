import 'dart:convert';
import 'dart:math';

final class LearningObservation {
  const LearningObservation({
    required this.subject,
    required this.taskId,
    required this.competency,
    required this.correct,
    required this.supported,
    required this.mode,
    this.errorPattern,
    this.helpKind,
    this.representation,
    this.day,
    this.attemptId,
    this.transfer = false,
    this.event = 'answer',
    this.rules = '1',
  });

  static final _random = Random.secure();
  static String newAttempt() =>
      base64Url.encode(List.generate(18, (_) => _random.nextInt(256)));
  static String today() => DateTime.now().toIso8601String().substring(0, 10);

  final String subject, taskId, competency, mode, event, rules;
  final String? errorPattern, helpKind, representation, day, attemptId;
  final bool correct, supported, transfer;
  bool get answered => event == 'answer';

  Map<String, Object> toJson() => {
    'subject': subject,
    'taskId': taskId,
    'competency': competency,
    'correct': correct,
    'supported': supported,
    'mode': mode,
    'event': event,
    'rules': rules,
    'errorPattern': ?errorPattern,
    'day': ?day,
    'representation': ?representation,
    'helpKind': ?helpKind,
    'attemptId': ?attemptId,
    'transfer': transfer,
  };

  factory LearningObservation.fromJson(Map<String, dynamic> json) =>
      LearningObservation(
        subject: json['subject'] as String,
        taskId: json['taskId'] as String,
        competency: json['competency'] as String,
        correct: json['correct'] as bool,
        supported: json['supported'] as bool,
        mode: json['mode'] as String,
        event: json['event'] as String? ?? 'answer',
        rules: json['rules'] as String? ?? 'legacy',
        errorPattern: json['errorPattern'] as String?,
        helpKind: json['helpKind'] as String?,
        day: json['day'] as String?,
        representation: json['representation'] as String?,
        transfer: json['transfer'] == true,
        attemptId: json['attemptId'] as String?,
      );
}
