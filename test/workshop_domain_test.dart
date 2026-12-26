import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/controller/workshop_controller.dart';
import 'package:lernraum/model/language_task.dart';
import 'package:lernraum/model/learning_observation.dart';
import 'package:lernraum/model/number_board.dart';
import 'package:lernraum/model/token_order.dart';
import 'package:lernraum/model/workshop_task.dart';

final data = jsonDecode(
  File('assets/workshops.json').readAsStringSync(),
) as Map<String, dynamic>;

List<Map<String, dynamic>> maps(Object? raw) =>
    (raw as List<Object?>).cast<Map<String, dynamic>>();

void main() {
  test('Grouping, ungrouping and automatic carries conserve place value', () {
    for (var amount = 0; amount <= 1000; amount++) {
      final board = NumberBoard.canonical(amount);
      expect(board.total, amount);
      for (var level = 1; level < NumberBoard.weights.length; level++) {
        final split = board.moved(
          NumberMove.unbundle,
          level: level,
          maximum: 1000,
        );
        if (board.countAt(level) == 0) {
          expect(split, isNull);
        } else {
          expect(split!.total, amount);
          final grouped = split.moved(
            NumberMove.bundle,
            level: level - 1,
            maximum: 1000,
          );
          expect(grouped!.hasSameCounts(board), isTrue);
        }
      }
      final next = board.moved(NumberMove.add, automatic: true, maximum: 1000);
      if (amount < 1000) {
        expect(next!.counts, NumberBoard.canonical(amount + 1).counts);
      } else {
        expect(next, isNull);
      }
    }
  });

  test(
    'Number practice records support and prevents concurrent submissions',
    () async {
      final sent = <LearningObservation>[];
      final write = Completer<void>();
      final workshop = WorkshopController(
        grade: 1,
        kind: WorkshopKind.number,
        tasks: maps(data['number']),
        onObservation: (observation) {
          sent.add(observation);
          return write.future;
        },
      );
      addTearDown(workshop.dispose);
      workshop.setAutomatic(true);
      for (var index = 0; index < 19; index++) {
        workshop.moveUnits(NumberMove.add);
      }
      expect(workshop.board.counts, [9, 1, 0, 0]);
      workshop.moveUnits(NumberMove.add);
      expect(workshop.board.counts, [0, 2, 0, 0]);
      workshop.undo();
      expect(workshop.board.counts, [9, 1, 0, 0]);
      await workshop.submit(numberAnswer: '19');
      expect(sent, isEmpty);

      workshop.selectMode(WorkshopMode.practice);
      workshop.selectTask('bundle-20');
      workshop.moveUnits(NumberMove.remove);
      workshop.moveUnits(NumberMove.add);
      expect(workshop.board.counts, [10, 1, 0, 0]);
      workshop.guidance(1);
      workshop.moveUnits(NumberMove.bundle);
      final first = workshop.submit();
      await workshop.submit();
      expect(sent, hasLength(1));
      expect(sent.single.correct, isTrue);
      expect(sent.single.supported, isTrue);
      expect(sent.single.taskId, 'bundle-20');
      expect(workshop.solved, isFalse);
      write.complete();
      await first;
      expect(workshop.solved, isTrue);
    },
  );

  test(
    'Adaptive practice offers and returns from a local foundation',
    () async {
      final graph = data['graph'] as Map<String, dynamic>;
      final workshop = WorkshopController(
        grade: 1,
        kind: WorkshopKind.number,
        tasks: maps(data['number']),
        relations: maps(graph['relations']),
        onObservation: (_) async {},
      );
      addTearDown(workshop.dispose);
      workshop.selectMode(WorkshopMode.practice);
      workshop.selectTask('split-17');
      await workshop.submit(numberAnswer: '8');
      expect(workshop.foundationOffer, isNull);
      await workshop.submit(numberAnswer: '9');
      expect(workshop.foundationOffer?.competency, 'quantity');
      workshop.openFoundation();
      expect(workshop.mode, WorkshopMode.guided);
      expect(workshop.returning, isTrue);
      workshop.revisitTask();
      expect(workshop.mode, WorkshopMode.practice);
      expect(workshop.task?.id, 'split-16');
    },
  );

  test(
    'Written German tasks support multiple sentences and Austrian variants',
    () {
      final tasks = maps(data['language']).map(LanguageTask.fromMap).toList();
      final sentence = tasks.firstWhere(
        (task) => task.id == 'sentences-actions',
      );
      List<String> select(LanguageTask task, List<String> labels) => labels
          .map(
            (label) => task.tiles.firstWhere((tile) => tile.label == label).id,
          )
          .toList();
      expect(
        sentence.matches(
          select(sentence, ['Mia', 'liest', 'und', 'Amir', 'malt', '.']),
        ),
        isTrue,
      );
      expect(
        sentence.matches(
          select(sentence, ['Amir', 'malt', 'und', 'Mia', 'liest', '.']),
        ),
        isTrue,
      );
      expect(
        sentence.matches(
          select(sentence, ['Amir', 'liest', 'und', 'Mia', 'malt', '.']),
        ),
        isFalse,
      );
      final january = tasks.firstWhere((task) => task.id == 'words-january');
      expect(january.matches(select(january, ['Jänner'])), isTrue);
      expect(january.matches(select(january, ['Januar'])), isTrue);
      expect(january.matches(select(january, ['Februar'])), isFalse);
      expect(january.matches(['unknown-token']), isNull);
    },
  );

  test(
    'Language draft edits are reversible and failed saves can be retried',
    () async {
      final recorded = <LearningObservation>[];
      var fail = true;
      final workshop = WorkshopController(
        grade: 2,
        kind: WorkshopKind.language,
        tasks: maps(data['language']),
        onObservation: (observation) async {
          if (fail) throw StateError('Storage unavailable');
          recorded.add(observation);
        },
      );
      addTearDown(workshop.dispose);
      workshop.selectMode(WorkshopMode.assessment);
      workshop.selectTask('instruction-marbles');
      workshop.editTokens(TokenMove.add, 'tile-2');
      workshop.editTokens(TokenMove.add, 'tile-4');
      workshop.editTokens(TokenMove.earlier, 'tile-4');
      workshop.undo();
      expect(workshop.tokens, ['tile-2', 'tile-4']);
      workshop.editTokens(TokenMove.earlier, 'tile-4');
      workshop.editTokens(TokenMove.add, 'tile-1');
      workshop.setPaused(true);
      await workshop.submit();
      expect(recorded, isEmpty);
      workshop.setPaused(false);
      await workshop.submit();
      expect(workshop.feedback, WorkshopFeedback.notSaved);
      expect(workshop.solved, isFalse);
      fail = false;
      await workshop.submit();
      expect(workshop.solved, isTrue);
      expect(recorded.single.subject, 'german');
      expect(recorded.single.supported, isFalse);
    },
  );
}
