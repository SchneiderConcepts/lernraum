import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/controller/curriculum_controller.dart';
import 'package:lernraum/model/curriculum.dart';
import 'package:lernraum/model/learning_observation.dart';

void main() {
  for (final subject in CurriculumSubject.values) {
    test(
      '${subject.name} curriculum covers all goals and checks every learning path',
      () async {
        final raw = jsonDecode(
          File('assets/curriculum/${subject.name}.json').readAsStringSync(),
        ) as List;
        final catalog = CurriculumCatalog.fromList(subject, raw);
        expect(
          catalog.goals.map((goal) => goal.id),
          unorderedEquals([
            for (var grade = 1; grade <= 4; grade++)
              for (var index = 1; index <= 10; index++)
                '${subject.prefix}$grade.${index.toString().padLeft(2, '0')}',
          ]),
        );
        if (subject == CurriculumSubject.german) {
          expect(catalog.goals.expand((goal) => goal.linkedAreas).toSet(), {
            for (final (grade, count) in [(1, 8), (2, 10), (3, 9), (4, 10)])
              for (var index = 1; index <= count; index++)
                'A$grade.${index.toString().padLeft(2, '0')}',
          });
        }
        final events = <LearningObservation>[];
        final controller = CurriculumController(
          catalog,
          1,
          onObservation: (event) async => events.add(event),
        );
        addTearDown(controller.dispose);

        for (final goal in catalog.goals) {
          controller.selectGrade(goal.grade);
          controller.selectGoal(goal);
          for (final (index, task) in goal.tasks.indexed) {
            final eventCount = events.length;
            controller.selectTask(index);
            expect(task.hint.trim(), isNotEmpty, reason: goal.taskId(index));
            expect(
              task.explanation.trim(),
              isNotEmpty,
              reason: goal.taskId(index),
            );
            switch (task.kind) {
              case CurriculumTaskKind.choice:
                controller.setInput(
                  task.options.firstWhere((option) => option != task.answer),
                );
                await controller.submit();
                expect(events.last.correct, isFalse);
                controller.setInput(task.answer!);
              case CurriculumTaskKind.number:
                controller.setInput((int.parse(task.answer!) + 1).toString());
                await controller.submit();
                expect(events.last.correct, isFalse);
                controller.setInput(task.answer!);
              case CurriculumTaskKind.order:
                final mixed = controller.orderTiles;
                expect(mixed, isNot(task.sequence));
                mixed.forEach(controller.toggleTile);
                await controller.submit();
                expect(events.last.correct, isFalse);
                mixed.forEach(controller.toggleTile);
                task.sequence.forEach(controller.toggleTile);
              case CurriculumTaskKind.work:
              case CurriculumTaskKind.writing:
                for (final (index, _) in task.steps.indexed) {
                  controller.setChecked(index, true);
                }
                await controller.submit();
                expect(events.length, eventCount, reason: goal.taskId(index));
                continue;
            }
            await controller.submit();
            expect(events.length, eventCount + 2, reason: goal.taskId(index));
            expect(events.last.correct, isTrue, reason: goal.taskId(index));
            expect(events.last.taskId, goal.taskId(index));
            expect(events.last.competency, goal.competency);
            expect(events.last.subject, subject.observationSubject);
          }
        }
      },
    );
  }

  test(
    'Curriculum whole-number input accepts usual thousands separators only',
    () {
      final task = CurriculumTask.fromMap({
        'kind': 'number',
        'prompt': 'Nenne den Zahlwert.',
        'hint': 'Lies jede Dreiergruppe.',
        'explanation': 'Die Zahl ist vierhunderttausendfünfhundert.',
        'answer': '400500',
      });
      for (final value in [
        '400500',
        '400 500',
        '400.500',
        '400\u00a0500',
        '400\u202f500',
      ]) {
        expect(task.matches(value, []), isTrue);
      }
      for (final value in ['400,500', '400 50', '400.5']) {
        expect(task.matches(value, []), isNull);
      }
      expect(task.matches('400 050', []), isFalse);
    },
  );
}
