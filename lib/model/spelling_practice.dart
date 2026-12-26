import 'messages.dart';
import 'spelling_notebook.dart';

enum SpellingMode {
  copy,
  missingLetters,
  doubleConsonants,
  capitalization,
  ownWords,
}

enum SpellingDifferenceKind { character, capitalization, doubleConsonant }

typedef SpellingDifference = ({int position, SpellingDifferenceKind kind});

final class SpellingTask {
  const SpellingTask(this.reference, this.answer);

  final String reference, answer;
  static final _consonant = RegExp(
    r'^[bcdfghjklmnpqrstvwxyzß]$',
    caseSensitive: false,
  );

  SpellingDifference? firstDifference(String attempt) {
    final actual = attempt
        .trim()
        .replaceAll(RegExp(r'\s+'), ' ')
        .runes
        .toList();
    final expected = answer.runes.toList();
    var index = 0;
    while (index < actual.length &&
        index < expected.length &&
        actual[index] == expected[index]) {
      index++;
    }
    if (index == actual.length && index == expected.length) return null;

    var kind = SpellingDifferenceKind.character;
    if (index < expected.length) {
      final needed = String.fromCharCode(expected[index]);
      if (index < actual.length &&
          String.fromCharCode(actual[index]).toLowerCase() ==
              needed.toLowerCase()) {
        kind = SpellingDifferenceKind.capitalization;
      } else if (index > 0 &&
          actual.length + 1 == expected.length &&
          expected[index - 1] == expected[index] &&
          _consonant.hasMatch(needed) &&
          String.fromCharCodes(actual.skip(index)) ==
              String.fromCharCodes(expected.skip(index + 1))) {
        kind = SpellingDifferenceKind.doubleConsonant;
      }
    }
    return (position: index + 1, kind: kind);
  }
}

abstract final class SpellingPractice {
  static List<SpellingTask> tasks(
    SpellingMode mode,
    int grade,
    SpellingNotebook notebook,
  ) {
    if (mode == SpellingMode.ownWords) {
      return [
        for (final entry in notebook.entries)
          if (entry.kind == SpellingEntryKind.word)
            SpellingTask(entry.text, entry.text),
      ];
    }

    final keys = switch (mode) {
      SpellingMode.copy =>
        grade <= 2
            ? const ['copy1', 'copy2', 'copy3']
            : const ['copy4', 'copy5', 'copy6'],
      SpellingMode.missingLetters => const [
        'missing1',
        'missing2',
        'missing3',
        'missing4',
      ],
      SpellingMode.doubleConsonants => const [
        'double1',
        'double2',
        'double3',
        'double4',
      ],
      SpellingMode.capitalization =>
        grade <= 2
            ? const ['case1', 'case2', 'case3']
            : const ['case4', 'case5', 'case6'],
      SpellingMode.ownWords => const <String>[],
    };
    return [
      for (final key in keys)
        SpellingTask(
          Messages.text(
            'SpellingTask_${key}_reference',
            channel: MessageChannel.instruction,
          ),
          Messages.text(
            'SpellingTask_${key}_answer',
            channel: MessageChannel.instruction,
          ),
        ),
    ];
  }
}
