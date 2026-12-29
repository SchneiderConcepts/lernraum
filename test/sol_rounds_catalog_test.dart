import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/model/round_task.dart';

final _asset = jsonDecode(
  File('assets/rounds.json').readAsStringSync(),
) as Map<String, dynamic>;

List<Map<String, dynamic>> _tasks(String subject) =>
    (_asset[subject] as List<Object?>).cast<Map<String, dynamic>>();

const _readingAnswers = {
  1: [
    'Einen Apfel',
    'Unter die Bank',
    'Ins Gras',
    'An der Haltestelle',
    'In der Tasche',
    'Ganz leise',
    'Der Kater',
    'In der Schüssel',
    'Das Dach',
    'In eine Schachtel',
    'Einen Stern',
    'Rosa',
    'Der Hund',
    'Sie badet.',
    'Es schmilzt.',
    'In ein Loch',
    'Zum Lesen',
    'Eine Tür',
  ],
  2: [
    'Es kommt Wind auf.',
    'Mit seiner Jacke',
    'Damit sie die gesäte Reihe wiederfinden.',
    'Die Lehrerin hebt die Hand.',
    'Sie faltet das Papier.',
    'Sie bläst langsam und vorsichtig.',
    'In die Kiste für Fundsachen',
    'Der Hund braucht gerade Ruhe.',
    'Der Schatten passt nicht mehr zur Kreidelinie.',
    'Die zwei Fächer in der Dose',
    'Dort bleibt der Boden trocken.',
    'Ein Stück Schnur am Rad',
    'Die Katze',
    'Er befestigt das Papier.',
    'Bei den Äpfeln',
    'Damit die Babys weiterschlafen können.',
    'Das Wasser',
    'Ein Buch',
  ],
  3: [
    'Unter dem Heft',
    'Der Regen hat das Beet schon gegossen.',
    'Die Kinder nehmen die Karten mit.',
    'Es erklärt, wofür das Wasser gedacht ist.',
    'Neben den Matten',
    'Die breiten Steine unten',
    'Dort können nasse Schirme abtropfen.',
    'Sie biegt die beiden Ecken am Falz nach innen.',
    'Miras Finger sind blau und vor ihr ist eine Zeichnung.',
    'In ein Stofftuch',
    'Sie erklärt Eren, wo und wann er seine Haube holen kann.',
    'Emil steckt die Schilder neben die Pflanzen.',
    'Zur Rückgabe außerhalb der Öffnungszeiten',
    'Er hat Wasser aufgenommen.',
    'Wir prüfen die Lampen.',
    'Im ersten Stock',
    'Wind',
    'Den eigenen Weg zu finden',
  ],
  4: [
    'Er erklärt, was die Kinder für den Ausflug vorbereiten sollen.',
    'Sie will das Tuch gegen den Wind beschweren.',
    'Sie streut Salz auf eine Eisfläche.',
    'Kleine Spiele',
    'Um an einen neuen Termin zu erinnern.',
    'Der Vogel berührt mit den Füßen den feuchten Boden.',
    'Sie will zuerst prüfen, welche Plätze zu den Vorschlägen passen.',
    'Nachdem beide geprüft haben, ob alle Teile da sind.',
    'Weil ein steckender Span den reparierten Schlauch wieder beschädigen könnte.',
    'Ob die Klasse den Uferweg benutzen kann.',
    'Um Veränderungen am Dorfplatz zu erkennen.',
    'Sami machte kurze Pausen zwischen den Informationen.',
    'Um halb neun',
    'Die Wolle verlangsamt das Schmelzen.',
    'Die Zitate werden geprüft.',
    'Um Bilder zeitlich und örtlich einzuordnen',
    'Die laute Begleitmusik',
    'Der Spielplan wird erstellt.',
  ],
};

String _numberId(int grade, int zeroBasedIndex) =>
    '$grade-${'${zeroBasedIndex + 1}'.padLeft(2, '0')}';

void main() {
  test('All reading rounds have distinct options and the intended text-supported answer', () {
    final tasks = _tasks('reading');
    final expectedIds = <String>[];
    final labels = _asset['labels'] as Map<String, dynamic>;
    for (final MapEntry(key: grade, value: answers)
        in _readingAnswers.entries) {
      expect(answers.length % (_asset['readingRoundSize'] as int), 0);
      for (final (index, answer) in answers.indexed) {
        final id = 'lesen-${_numberId(grade, index)}';
        expectedIds.add(id);
        final task = tasks.singleWhere((task) => task['id'] == id);
        final options = (task['choices'] as List<Object?>).cast<String>();
        expect(task['grade'], grade, reason: id);
        expect(options, hasLength(3), reason: id);
        expect(options.toSet(), hasLength(3), reason: id);
        expect(options[task['answerIndex'] as int], answer, reason: id);
        final reading = ReadingRoundTask.fromMap(task);
        expect(reading.matches(null), isNull, reason: id);
        for (final (choice, label) in options.indexed) {
          expect(
            reading.matches(choice),
            label == answer,
            reason: '$id: $label',
          );
        }
        expect(labels[task['competency']], isNotNull, reason: id);
        expect(
          task['hint'],
          isA<String>().having((text) => text.trim(), 'copy', isNotEmpty),
          reason: id,
        );
        expect(task['hint'], isNot(answer), reason: id);
        expect(
          task['paragraphs'],
          everyElement(
            isA<String>().having((text) => text.trim(), 'copy', isNotEmpty),
          ),
          reason: id,
        );
        expect(task['paragraphs'], isNotEmpty, reason: id);
        expect(task['question'], endsWith('?'), reason: id);
      }
    }
    expect(tasks.map((task) => task['id']), unorderedEquals(expectedIds));
  });

  test('All math rounds have valid whole-number exercises and consistent story operands', () {
    const gradeLimits = {1: 20, 2: 100, 3: 1000, 4: 1000000};
    const gradeCounts = {1: 20, 2: 20, 3: 10, 4: 10};
    const concepts = {
      '+': 'addition',
      '−': 'subtraction',
      '×': 'multiplication',
      '÷': 'division',
    };
    final tasks = _tasks('math').where((task) => task.containsKey('op'));
    final themes = _asset['themes'] as Map<String, dynamic>;
    final expectedIds = <String>[];
    for (final MapEntry(key: grade, value: count) in gradeCounts.entries) {
      expect(count % (_asset['mathRoundSize'] as int), 0);
      final conceptsForGrade = <String>{};
      final equations = <(int, String, int)>{};
      for (var index = 0; index < count; index++) {
        final id = 'g${_numberId(grade, index)}';
        expectedIds.add(id);
        final task = tasks.singleWhere((task) => task['id'] == id);
        final a = task['a'] as int;
        final b = task['b'] as int;
        final operation = task['op'] as String;
        final result = switch (operation) {
          '+' => a + b,
          '−' => a - b,
          '×' => a * b,
          '÷' => a ~/ b,
          _ => throw StateError('Unknown operator $operation'),
        };
        final exercise = MathRoundTask.fromMap(task);
        expect(exercise.answer, result, reason: id);
        expect(exercise.matches('$result'), isTrue, reason: id);
        expect(exercise.matches('${result + 1}'), isFalse, reason: id);
        expect(exercise.matches('1,5'), isNull, reason: id);
        expect(task['grade'], grade, reason: id);
        expect(
          task['competency'],
          'round.math.${concepts[operation]}',
          reason: id,
        );
        expect(
          equations.add((a, operation, b)),
          isTrue,
          reason: 'Duplicate equation at $id',
        );
        for (final value in [a, b, result]) {
          expect(value, inInclusiveRange(0, gradeLimits[grade]!), reason: id);
        }
        if (operation == '÷') {
          expect(b, isPositive, reason: id);
          expect(a % b, isZero, reason: id);
        }
        conceptsForGrade.add(operation);
        expect(
          task['instruction'],
          isA<String>().having((text) => text.trim(), 'copy', isNotEmpty),
          reason: id,
        );
        expect(
          task['hint'],
          isA<String>().having((text) => text.trim(), 'copy', isNotEmpty),
          reason: id,
        );
        final scenarios = task['contexts'] as Map<String, dynamic>? ?? const {};
        expect(scenarios.keys, unorderedEquals(themes.keys), reason: id);
        for (final MapEntry(key: theme, value: story) in scenarios.entries) {
          for (final value in [a, b]) {
            expect(
              story,
              matches(RegExp('(?<![0-9])$value(?![0-9])')),
              reason: '$id in $theme',
            );
          }
          expect(story, endsWith('?'), reason: '$id in $theme');
        }
      }
      expect(conceptsForGrade, grade <= 2 ? {'+', '−'} : concepts.keys.toSet());
    }
    expect(tasks.map((task) => task['id']), unorderedEquals(expectedIds));
  });
}
