import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/controller/workshop_controller.dart';
import 'package:lernraum/model/learning_observation.dart';
import 'package:lernraum/model/learning_progress.dart';
import 'package:lernraum/model/workshop_task.dart';

void main() {
  test('A workshop answer remains associated with guidance after restoring a draft', () async {
    final asset =
        jsonDecode(File('assets/workshops.json').readAsStringSync()) as Map;
    final tasks = (asset['number'] as List<Object?>)
        .cast<Map<String, dynamic>>();
    final history = <LearningObservation>[];
    Future<void> save(LearningObservation observation) async =>
        history.add(observation);
    final first = WorkshopController(
      grade: 1,
      kind: WorkshopKind.number,
      tasks: tasks,
      onObservation: save,
      onActivity: save,
    );
    first.selectMode(WorkshopMode.practice);
    first.selectTask('split-17');
    first.guidance(1);
    final draft = first.checkpoint;
    first.dispose();
    final restored = WorkshopController(
      grade: 1,
      kind: WorkshopKind.number,
      tasks: tasks,
      onObservation: save,
      onActivity: save,
      checkpoint: draft,
    );
    addTearDown(restored.dispose);
    await restored.submit(numberAnswer: '10');
    expect(history, hasLength(2));
    expect(history.last.correct, isTrue);
    expect(history.last.supported, isTrue);
    expect(history.last.attemptId, history.first.attemptId);
    expect(helpUse(history, 'hint'), HelpUse.answered);
  });
}
