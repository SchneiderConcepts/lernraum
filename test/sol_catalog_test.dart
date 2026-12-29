import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/controller/workshop_controller.dart';
import 'package:lernraum/model/language_task.dart';
import 'package:lernraum/model/number_board.dart';
import 'package:lernraum/model/number_task.dart';
import 'package:lernraum/model/workshop_task.dart';
import 'package:lernraum/view/workshop_strings.dart';

final _asset = jsonDecode(
  File('assets/workshops.json').readAsStringSync(),
) as Map<String, dynamic>;

List<Map<String, dynamic>> _tasks(String subject) =>
    (_asset[subject] as List<Object?>).cast<Map<String, dynamic>>();

// Expected learner-visible answers are authored independently of the asset keys.
const _languageAnswers = <String, List<List<String>>>{
  'steps-1-1': [
    ['Den Teller holen', 'Den Apfel darauflegen'],
  ],
  'steps-1-2': [
    ['5 Eier hinlegen', '2 Eier dazulegen', 'Alle Eier zählen'],
  ],
  'steps-1-3': [
    ['Den Ball nehmen', 'Den Ball werfen'],
  ],
  'steps-1-4': [
    ['6 Steine stapeln', '1 Stein wegnehmen', 'Die Steine am Turm zählen'],
  ],
  'steps-1-5': [
    ['Die Schachtel holen', 'Den Ring hineinlegen'],
  ],
  'steps-1-6': [
    ['3 Tiere hineinsetzen', '4 Tiere dazusetzen', 'Alle Tiere im Boot zählen'],
  ],
  'steps-1-7': [
    ['Das Fenster öffnen', 'Oma winken'],
  ],
  'steps-1-8': [
    ['8 Birnen hinlegen', '3 Birnen wegnehmen', 'Die Birnen am Tisch zählen'],
  ],
  'steps-1-9': [
    ['Die Jacke anziehen', 'Den Schal nehmen'],
  ],
  'steps-1-10': [
    ['4 Käfer hinlegen', '2 Käfer wegnehmen', 'Die Käfer im Gras zählen'],
  ],
  'steps-1-11': [
    ['Das Blatt holen', 'Das Blatt falten'],
  ],
  'steps-1-12': [
    ['7 Muscheln hinlegen', '3 Muscheln dazulegen', 'Alle Muscheln zählen'],
  ],
  'steps-2-1': [
    ['Erde einfüllen', 'Die Bohne auflegen', 'Wasser dazugeben'],
  ],
  'steps-2-2': [
    [
      '12 Figuren aufstellen',
      '5 Figuren wegnehmen',
      'Die übrigen Figuren zählen',
    ],
  ],
  'steps-2-3': [
    ['Den Streifen ausschneiden', 'Punkte malen', 'Den Stern aufkleben'],
  ],
  'steps-2-4': [
    ['14 Tauben hinlegen', '6 Tauben dazulegen', 'Alle Tauben zählen'],
  ],
  'steps-2-5': [
    [
      'Den Schlafanzug anziehen',
      'Die Puppe ins Bett legen',
      'Die Puppe zudecken',
    ],
  ],
  'steps-2-6': [
    [
      '18 Stifte hineinstellen',
      '8 Stifte herausnehmen',
      'Die Stifte im Glas zählen',
    ],
  ],
  'steps-2-7': [
    ['Ein Foto auswählen', 'Das Foto einkleben', 'Den Ort dazuschreiben'],
  ],
  'steps-2-8': [
    ['9 Karten hinlegen', '7 Karten dazulegen', 'Alle Karten zählen'],
  ],
  'steps-3-1': [
    [
      'Die Wasserhöhe markieren',
      'Den Stein hineinlegen',
      'Die Höhen vergleichen',
    ],
  ],
  'steps-3-2': [
    [
      '65 Bücher darstellen',
      '20 Bücher durchstreichen',
      'Die übrigen Bücher zählen',
    ],
  ],
  'steps-3-3': [
    ['Fragen sammeln', 'Das Gespräch führen', 'Den Bericht schreiben'],
  ],
  'steps-3-4': [
    ['300 Meter eintragen', '150 Meter anhängen', 'Die ganze Länge bestimmen'],
  ],
  'steps-3-5': [
    ['Eine Karte holen', 'Das Museum betreten', 'Den Raum suchen'],
  ],
  'steps-3-6': [
    [
      '4 Schachteln aufstellen',
      'In jede 10 Plättchen legen',
      'Alle Plättchen zählen',
    ],
  ],
  'steps-3-7': [
    ['Die Karte ausbreiten', 'Norden finden', 'Den Weg einzeichnen'],
  ],
  'steps-3-8': [
    ['80 cm abmessen', '25 cm abschneiden', 'Den Rest messen'],
  ],
  'steps-4-1': [
    ['Eine Frage wählen', 'Antworten sammeln', 'Das Balkenbild zeichnen'],
  ],
  'steps-4-2': [
    [
      '24 und 3 multiplizieren',
      'Den Preis von 90 Euro abziehen',
      'Den Rest in Euro nennen',
    ],
  ],
  'steps-4-3': [
    [
      'Das Holz schleifen',
      'Den Kasten streichen',
      'Den trockenen Kasten aufhängen',
    ],
  ],
  'steps-4-4': [
    ['12 und 8 addieren', 'Die Summe verdoppeln', 'Die Strecke in km angeben'],
  ],
  'steps-4-5': [
    ['Rollen verteilen', 'Die Stimmen aufnehmen', 'Geräusche einfügen'],
  ],
  'steps-4-6': [
    [
      '120 durch 6 teilen',
      'Zum Ergebnis 2 dazuzählen',
      'Die Anzahl je Tisch nennen',
    ],
  ],
  'steps-4-7': [
    ['Bilder auswählen', 'Rahmen suchen', 'Die Bilder aufhängen'],
  ],
  'steps-4-8': [
    [
      '7 und 3 addieren',
      'Die Summe verdoppeln',
      'Den Umfang in Metern angeben',
    ],
  ],
  'build-1-1': [
    ['So', 'fa'],
  ],
  'build-1-2': [
    ['Ro', 'bo', 'ter'],
  ],
  'build-1-3': [
    ['Li', 'mo'],
  ],
  'build-1-4': [
    ['Ka', 'me', 'ra'],
  ],
  'build-1-5': [
    ['Re', 'gen'],
  ],
  'build-1-6': [
    ['Pa', 'ket'],
  ],
  'build-1-7': [
    ['Na', 'se'],
  ],
  'build-1-8': [
    ['Ka', 'nu'],
  ],
  'build-2-1': [
    ['Was', 'ser', 'me', 'lo', 'ne'],
  ],
  'build-2-2': [
    ['Mar', 'me', 'la', 'de'],
  ],
  'build-2-3': [
    ['Schul', 'ta', 'sche'],
  ],
  'build-2-4': [
    ['Ge', 'mü', 'se'],
  ],
  'build-2-5': [
    ['Fe', 'ri', 'en'],
  ],
  'build-2-6': [
    ['Ka', 'len', 'der'],
  ],
  'build-2-7': [
    ['Ra', 'ke', 'te'],
  ],
  'build-2-8': [
    ['A', 'na', 'nas'],
  ],
  'build-3-1': [
    ['Ge', 'birgs', 'bach'],
  ],
  'build-3-2': [
    ['Was', 'ser', 'fall'],
  ],
  'build-3-3': [
    ['Blu', 'men', 'topf'],
  ],
  'build-3-4': [
    ['Re', 'gen', 'schirm'],
  ],
  'build-3-5': [
    ['Feu', 'er', 'wehr'],
  ],
  'build-3-6': [
    ['Klas', 'sen', 'zim', 'mer'],
  ],
  'build-3-7': [
    ['Trau', 'ben', 'saft'],
  ],
  'build-3-8': [
    ['Ta', 'schen', 'lam', 'pe'],
  ],
  'build-4-1': [
    ['Son', 'nen', 'blu', 'me'],
  ],
  'build-4-2': [
    ['Ge', 'burts', 'tags', 'fest'],
  ],
  'build-4-3': [
    ['Fahr', 'rad', 'helm'],
  ],
  'build-4-4': [
    ['Win', 'ter', 'man', 'tel'],
  ],
  'build-4-5': [
    ['Kin', 'der', 'gar', 'ten'],
  ],
  'build-4-6': [
    ['Schmet', 'ter', 'ling'],
  ],
  'build-4-7': [
    ['Zau', 'ber', 'künst', 'ler'],
  ],
  'build-4-8': [
    ['Weih', 'nachts', 'baum'],
  ],

  'letters-rose': [
    ['R', 'o', 's', 'e'],
  ],
  'letters-scarf': [
    ['Sch', 'a', 'l'],
  ],
  'syllables-flower': [
    ['Blu', 'me'],
  ],
  'syllables-table': [
    ['Ta', 'fel'],
  ],
  'words-rabbit': [
    ['Ha', 'se'],
  ],
  'words-door': [
    ['Haus', 'Tür'],
  ],
  'words-january': [
    ['Jänner'],
    ['Januar'],
  ],
  'sentences-actions': [
    ['Mia', 'liest', 'und', 'Amir', 'malt', '.'],
    ['Amir', 'malt', 'und', 'Mia', 'liest', '.'],
  ],
  'sentences-question': [
    ['?'],
  ],
  'instruction-colors': [
    [
      'Drei blaue Würfel in die Schachtel legen',
      'Zwei gelbe Würfel in dieselbe Schachtel legen',
    ],
  ],
  'instruction-pencil': [
    ['Den Stift nehmen', 'Einen Kreis malen'],
  ],
  'instruction-marbles': [
    ['17 Murmeln hinlegen', '7 Murmeln wegnehmen', 'Übrige Murmeln zählen'],
  ],
  'instruction-balls': [
    ['16 Bälle hinlegen', '6 Bälle wegnehmen', 'Übrige Bälle zählen'],
  ],
  'instruction-beads': [
    ['36 Perlen hinlegen', '30 Perlen wegnehmen', 'Übrige Perlen zählen'],
  ],
  'instruction-cards': [
    ['420 Karten hinlegen', '400 Karten wegnehmen', 'Übrige Karten zählen'],
  ],
  'sounds-rhyme': [
    ['Maus'],
  ],
  'sounds-start': [
    ['Mond'],
  ],
  'segment-rose': [
    ['Ro', 'se'],
  ],
  'instruction-plant': [
    [
      'Topf auf den Untersetzer stellen',
      'Wenig Wasser auf die Erde gießen',
      'Kanne wegräumen',
    ],
  ],
  'reading-window': [
    ['Damit keine weiteren Tropfen auf den Sessel fallen'],
  ],
  'reading-lantern': [
    ['Damit die Papierlaterne trocken bleibt'],
  ],
  'spelling-street': [
    ['ß'],
  ],
  'spelling-effort': [
    ['aufwändig'],
    ['aufwendig'],
  ],
  'grammar-wind': [
    ['biegt'],
  ],
  'stories-note': [
    [
      'Kim bemerkt einen Zettel mit einer Nachricht.',
      'Kim liest die Nachricht und läuft zur Bank.',
      'Dort findet Kim den Ball.',
    ],
  ],
  'sounds-fish': [
    ['Tisch'],
  ],
  'sounds-lamp': [
    ['Löffel'],
  ],
  'syllables-banana': [
    ['Ba', 'na', 'ne'],
  ],
  'syllables-tomato': [
    ['To', 'ma', 'te'],
  ],
  'words-bookshelf': [
    ['Bücher', 'Regal'],
  ],
  'instruction-postcard': [
    [
      'Das Papier in der Mitte falten',
      'Einen Stern auf die Vorderseite malen',
      'Den Namen auf die Rückseite schreiben',
    ],
  ],
  'grammar-reads': [
    ['liest'],
  ],
  'spelling-letter': [
    ['ie'],
  ],
  'instruction-heading': [
    [
      'Die Überschrift schreiben',
      'Das Datum eintragen',
      'Einen Strich unter das Datum ziehen',
    ],
  ],
  'grammar-carries': [
    ['trägt'],
  ],
  'spelling-basket': [
    ['b'],
  ],
  'reading-side-door': [
    ['Am Schulgarten vorbei zum Seiteneingang'],
  ],
};

const _numericAnswers = <String, int>{
  'quantity-7': 7,
  'split-8': 5,
  'quantity-13': 13,
  'split-17': 10,
  'represent-19': 9,
  'quantity-44': 44,
  'split-47': 7,
  'represent-72': 7,
  'quantity-81': 81,
  'split-310': 10,
  'represent-342': 3,
  'represent-102-transfer': 2,
  'represent-405': 0,
  'split-16': 10,
  'split-36': 6,
  'split-420': 20,
};

const _boardAnswers = <String, (List<int>, int?, NumberMove?)>{
  'bundle-10': ([0, 1, 0, 0], 0, NumberMove.bundle),
  'unbundle-10': ([10, 0, 0, 0], 1, NumberMove.unbundle),
  'represent-6': ([6, 0, 0, 0], null, null),
  'bundle-20': ([0, 2, 0, 0], 0, NumberMove.bundle),
  'unbundle-20': ([10, 1, 0, 0], 1, NumberMove.unbundle),
  'bundle-10-transfer': ([0, 1, 0, 0], 0, NumberMove.bundle),
  'bundle-90': ([0, 9, 0, 0], 0, NumberMove.bundle),
  'unbundle-60': ([10, 5, 0, 0], 1, NumberMove.unbundle),
  'bundle-100-transfer': ([0, 0, 1, 0], 1, NumberMove.bundle),
  'bundle-200': ([0, 0, 2, 0], 1, NumberMove.bundle),
  'unbundle-300': ([0, 10, 2, 0], 2, NumberMove.unbundle),
};

Iterable<List<String>> _orders(List<String> available) sync* {
  yield const [];
  for (var index = 0; index < available.length; index++) {
    final other = [...available]..removeAt(index);
    for (final suffix in _orders(other)) {
      yield [available[index], ...suffix];
    }
  }
}

String _key(List<String> labels) => jsonEncode(labels);

const _numberRelationAnswers = {
  'number-predecessor-20': 9,
  'number-successor-20': 10,
  'number-compare-20': 17,
  'number-sequence-20': 9,
  'number-nextTen-20': 20,
  'number-predecessor-100': 79,
  'number-successor-100': 70,
  'number-compare-100': 51,
  'number-sequence-100': 82,
  'number-nextTen-100': 80,
  'number-nextHundred-100': 100,
  'number-predecessor-1000': 299,
  'number-successor-1000': 700,
  'number-compare-1000': 690,
  'number-sequence-1000': 510,
  'number-nextTen-1000': 900,
  'number-nextHundred-1000': 700,
  'number-predecessor-1000000': 699999,
  'number-successor-1000000': 1000000,
  'number-compare-1000000': 598201,
  'number-sequence-1000000': 690000,
  'number-nextTen-1000000': 547830,
  'number-nextHundred-1000000': 1000000,
  'place-507206': 5,
  'place-840029': 4,
  'place-1000000': 1,
  'split-420050': 20050,
};

const _largeBoardAnswers = {
  'bundle-10-thousands': ([0, 0, 0, 0, 2, 1, 0], 3, NumberMove.bundle),
  'unbundle-1-hundred-thousand': (
    [0, 1, 2, 0, 15, 5, 0],
    5,
    NumberMove.unbundle,
  ),
};

void main() {
  final language = _tasks('language').map(LanguageTask.fromMap).toList();
  final numbers = _tasks('number').map(NumberTask.fromMap).toList();

  test('Every shipped activity has a separate reviewed answer fixture', () {
    expect(
      language.map((task) => task.id),
      unorderedEquals(_languageAnswers.keys),
    );
    expect(
      numbers.map((task) => task.id),
      unorderedEquals([
        ..._numericAnswers.keys,
        ..._boardAnswers.keys,
        ..._numberRelationAnswers.keys,
        ..._largeBoardAnswers.keys,
      ]),
    );
    expect(language.map((task) => task.grade).toSet(), {1, 2, 3, 4});
    expect(numbers.map((task) => task.range).toSet(), {
      10,
      20,
      100,
      1000,
      1000000,
    });
  });

  test('Added German tasks are selectable at the intended grade and mode', () {
    const expected = {
      1: {
        'sounds-fish': false,
        'sounds-lamp': false,
        'syllables-banana': false,
      },
      2: {
        'syllables-tomato': true,
        'words-bookshelf': false,
        'instruction-postcard': false,
      },
      3: {
        'grammar-reads': false,
        'spelling-letter': false,
        'instruction-heading': true,
      },
      4: {
        'grammar-carries': false,
        'spelling-basket': true,
        'reading-side-door': true,
      },
    };
    final competencies = (_asset['graph']['competencies'] as List)
        .map((item) => item['id'])
        .toSet();
    for (final MapEntry(key: grade, value: taskIds) in expected.entries) {
      final controller = WorkshopController(
        grade: grade,
        kind: WorkshopKind.language,
        tasks: _tasks('language'),
        onObservation: (_) async {},
      );
      addTearDown(controller.dispose);
      expect(controller.scope, grade);
      for (final mode in WorkshopMode.values) {
        controller.selectMode(mode);
        final visible = controller.tasks.map((task) => task.id).toSet();
        for (final MapEntry(key: id, value: isTransfer) in taskIds.entries) {
          final available = !isTransfer || mode == WorkshopMode.assessment;
          expect(visible.contains(id), available, reason: '$id in $mode');
          if (available) {
            controller.selectTask(id);
            expect(controller.languageTask?.id, id);
            expect(controller.languageTask?.grade, grade);
            expect(controller.languageTask?.transfer, isTransfer);
            expect(competencies, contains(controller.languageTask?.competency));
          }
        }
      }
    }
  });

  test('Every bridge connects matching number and instruction contexts', () {
    final links = (_asset['workshopLinks'] as List<Object?>)
        .cast<Map<String, dynamic>>();
    final graph = _asset['graph'] as Map<String, dynamic>;
    final competencies = (graph['competencies'] as List<Object?>)
        .cast<Map<String, dynamic>>()
        .map((item) => item['id'])
        .toSet();
    expect(
      links.map((link) => (link['number'] as Map)['taskId']),
      unorderedEquals(['split-17', 'split-16', 'split-36', 'split-420']),
    );
    expect(links.map((link) => link['id']).toSet(), hasLength(links.length));
    for (final link in links) {
      final numberHook = link['number'] as Map<String, dynamic>;
      final languageHook = link['language'] as Map<String, dynamic>;
      final number = numbers.singleWhere(
        (task) => task.id == numberHook['taskId'],
      );
      final instruction = language.singleWhere(
        (task) => task.id == languageHook['taskId'],
      );
      expect(numberHook['range'], number.range);
      expect(numberHook['competency'], number.competency);
      expect(languageHook['competency'], instruction.competency);
      expect(
        competencies,
        containsAll([number.competency, instruction.competency]),
      );
      expect(number.operation, NumberActivity.decomposition);
      expect(instruction.activity, 'instructions');
      final expectedSteps = _languageAnswers[instruction.id]!.single;
      expect(expectedSteps, hasLength(3));
      expect(expectedSteps[0], startsWith('${number.value} '));
      expect(expectedSteps[1], startsWith('${number.part} '));
      expect(expectedSteps[2], startsWith('Übrige '));
      expect(instruction.context, isNotEmpty);
    }
  });

  for (final task in language) {
    test('German activity ${task.id} scores only the agreed tile orders', () {
      final solutions = _languageAnswers[task.id]!;
      final expected = solutions.map(_key).toSet();
      final minimum = solutions
          .map((answer) => answer.length)
          .reduce((a, b) => a < b ? a : b);
      final tileLabels = {for (final tile in task.tiles) tile.id: tile.label};
      final accepted = <String>{};
      expect(tileLabels, hasLength(task.tiles.length));
      for (final order in _orders(tileLabels.keys.toList())) {
        final labels = order.map((id) => tileLabels[id]!).toList();
        final key = _key(labels);
        final result = task.matches(order);
        expect(
          result,
          order.length < minimum ? isNull : expected.contains(key),
          reason: 'Order $key',
        );
        if (result == true) accepted.add(key);
      }
      expect(accepted, expected);
      expect(
        task.matches(List.filled(minimum + 1, tileLabels.keys.first)),
        isNull,
      );
      expect(
        task.matches(List.generate(minimum, (index) => 'unknown-$index')),
        isNull,
      );
      expect(
        [
          task.title,
          task.prompt,
          task.hint,
          task.example,
        ].every((text) => text.trim().isNotEmpty),
        isTrue,
      );
      expect(task.hint, isNot(task.example));
    });
  }

  for (final task in numbers) {
    test(
      'Number activity ${task.id} checks the intended result and has guidance',
      () {
        final initial = task.initialBoard();
        if ((_numericAnswers[task.id] ?? _numberRelationAnswers[task.id])
            case final answer?) {
          final candidates = task.range < 10000
              ? Iterable<int>.generate(task.range + 1)
              : {
                  0,
                  answer - 1,
                  answer,
                  if (answer < task.range) answer + 1,
                  task.range,
                };
          for (final candidate in candidates) {
            expect(
              task.matches('$candidate', initial),
              candidate == answer,
              reason: 'Submission $candidate',
            );
          }
          for (final invalid in ['', '2,5', '-1', '${task.range + 1}']) {
            expect(task.matches(invalid, initial), isNull);
          }
        } else {
          final (counts, level, move) =
              (_boardAnswers[task.id] ?? _largeBoardAnswers[task.id])!;
          expect(task.matches('', initial), isFalse);
          var finalBoard = initial;
          if (move != null) {
            finalBoard = initial.moved(
              move,
              maximum: task.range,
              level: level!,
            )!;
            expect(finalBoard.total, initial.total);
          } else {
            for (var index = 0; index < counts.first; index++) {
              finalBoard = finalBoard.moved(
                NumberMove.add,
                maximum: task.range,
              )!;
            }
          }
          expect(finalBoard.counts, counts);
          expect(task.matches('', finalBoard), isTrue);
          if (move != null) {
            final inverse = move == NumberMove.bundle
                ? NumberMove.unbundle
                : NumberMove.bundle;
            final inverseLevel = move == NumberMove.bundle
                ? level! + 1
                : level! - 1;
            final restored = finalBoard.moved(
              inverse,
              maximum: task.range,
              level: inverseLevel,
            )!;
            expect(restored.counts, initial.counts);
            expect(task.matches('', restored), isFalse);
          }
        }
        final dotsPerRow = task.range >= 20 ? 10 : 5;
        final hint = WorkshopStrings.numberHelp(
          task.operation,
          example: false,
          dotsPerRow: dotsPerRow,
        );
        final example = WorkshopStrings.numberHelp(
          task.operation,
          example: true,
          dotsPerRow: dotsPerRow,
        );
        expect(WorkshopStrings.numberPrompt(task).trim(), isNotEmpty);
        expect(hint.trim(), isNotEmpty);
        expect(example.trim(), isNotEmpty);
        expect(hint, isNot(example));
        if (task.operation == NumberActivity.quantity) {
          expect(hint, contains('$dotsPerRow Punkte'));
        }
      },
    );
  }
}
