import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/controller/curriculum_controller.dart';
import 'package:lernraum/model/curriculum.dart';

CurriculumCatalog _catalog({
  required List<String> options,
  required List<String> sequence,
}) => CurriculumCatalog.fromList(CurriculumSubject.german, [
  {
    'id': 'D1.01',
    'area': 'Area',
    'title': 'Topic',
    'tasks': [
      {
        'kind': 'choice',
        'prompt': 'Choice prompt',
        'hint': 'Hint',
        'explanation': 'Explanation',
        'options': options,
        'answer': options[1],
      },
      {
        'kind': 'order',
        'prompt': 'Order prompt',
        'hint': 'Hint',
        'explanation': 'Explanation',
        'sequence': sequence,
      },
    ],
  },
]);

void main() {
  final original = _catalog(
    options: ['Haus', 'Maus'],
    sequence: ['Anfang', 'Mitte', 'Ende'],
  );
  final relabeled = _catalog(
    options: ['Ev', 'Fare'],
    sequence: ['Başlangıç', 'Orta', 'Son'],
  );

  test('choice checkpoint uses the authored option index', () {
    late Map<String, dynamic> saved;
    final initial = CurriculumController(
      original,
      1,
      checkpoint: {
        'version': 1,
        'grade': 1,
        'goal': 'D1.01',
        'task': 0,
        'input': 'Maus',
      },
      onObservation: (_) async {},
      onCheckpoint: (checkpoint) => saved = checkpoint,
    );
    addTearDown(initial.dispose);
    expect(initial.input, 'Maus');
    initial.toggleHint();
    expect(saved['version'], 2);
    expect(saved['choice'], 1);
    expect(saved, isNot(contains('input')));

    final restored = CurriculumController(
      relabeled,
      1,
      checkpoint: saved,
      onObservation: (_) async {},
    );
    addTearDown(restored.dispose);
    expect(restored.input, 'Fare');
  });

  test('order checkpoint uses authored sequence indexes', () async {
    late Map<String, dynamic> saved;
    final initial = CurriculumController(
      original,
      1,
      checkpoint: {
        'version': 1,
        'grade': 1,
        'goal': 'D1.01',
        'task': 1,
        'order': ['Anfang', 'Mitte', 'Ende'],
      },
      onObservation: (_) async {},
      onCheckpoint: (checkpoint) => saved = checkpoint,
    );
    addTearDown(initial.dispose);
    expect(initial.order, ['Anfang', 'Mitte', 'Ende']);
    await initial.submit();
    expect(saved['version'], 2);
    expect(saved['order'], [0, 1, 2]);
    expect(saved['solved'], isTrue);

    final restored = CurriculumController(
      relabeled,
      1,
      checkpoint: saved,
      onObservation: (_) async {},
    );
    addTearDown(restored.dispose);
    expect(restored.order, ['Başlangıç', 'Orta', 'Son']);
    expect(restored.solved, isTrue);
  });

  test('order checkpoint rejects duplicate and invalid sequence indexes', () {
    final restored = CurriculumController(
      original,
      1,
      checkpoint: {
        'version': 2,
        'grade': 1,
        'goal': 'D1.01',
        'task': 1,
        'order': [2, -1, 2, 'Anfang', 0, 3],
        'solved': true,
      },
      onObservation: (_) async {},
    );
    addTearDown(restored.dispose);
    expect(restored.order, ['Ende', 'Anfang']);
    expect(restored.solved, isFalse);
  });
}
