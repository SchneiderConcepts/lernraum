import 'dart:math';

import 'answer_pattern.dart';

enum CurriculumSubject {
  math('M', 'mathematics'),
  german('D', 'german');

  const CurriculumSubject(this.prefix, this.observationSubject);
  final String prefix;
  final String observationSubject;
}

enum CurriculumTaskKind { choice, number, order, work, writing }

final class CurriculumTask {
  CurriculumTask.fromMap(Map<String, dynamic> map)
    : kind = CurriculumTaskKind.values.byName(map['kind'] as String),
      cards = _strings(map['cards']),
      sourceTask = map['sourceTask'] as int?,
      hintTr = map['hintTr'] as String?,
      prompt = map['prompt'] as String,
      context = map['context'] as String?,
      hint = map['hint'] as String,
      explanation = map['explanation'] as String,
      options = _strings(map['options']),
      sequence = _strings(map['sequence']),
      steps = _strings(map['steps']),
      answer = map['answer'] as String?,
      visual = map['visual'] as String? {
    if (prompt.trim().isEmpty ||
        !switch (kind) {
          CurriculumTaskKind.choice =>
            options.length >= 2 &&
                options.length == options.toSet().length &&
                options.contains(answer),
          CurriculumTaskKind.number => validNumber(answer ?? ''),
          CurriculumTaskKind.order =>
            sequence.length >= 2 && sequence.length == sequence.toSet().length,
          CurriculumTaskKind.work ||
          CurriculumTaskKind.writing => steps.isNotEmpty,
        }) {
      throw const FormatException('Invalid curriculum task');
    }
  }

  final CurriculumTaskKind kind;
  final String prompt, hint, explanation;
  final String? context, answer, visual, hintTr;
  final int? sourceTask;
  final List<String> cards;
  String get representation => visual != null
      ? 'diagram'
      : cards.isNotEmpty
      ? 'cards'
      : kind == CurriculumTaskKind.number
      ? 'symbolic'
      : 'text';
  final List<String> options, sequence, steps;

  bool get closed => switch (kind) {
    CurriculumTaskKind.choice ||
    CurriculumTaskKind.number ||
    CurriculumTaskKind.order => true,
    CurriculumTaskKind.work || CurriculumTaskKind.writing => false,
  };

  List<String> shuffledOrder(String attempt) {
    final seed = attempt.codeUnits.fold<int>(
      0,
      (hash, value) => (hash * 31 + value) & 0x7fffffff,
    );
    final tiles = [...sequence]..shuffle(Random(seed));
    if (tiles.indexed.every((part) => part.$2 == sequence[part.$1])) {
      final first = tiles[0];
      tiles[0] = tiles[1];
      tiles[1] = first;
    }
    return tiles;
  }

  static final _numberDraft = RegExp(r'^-?[0-9 .\u00a0\u202f]{0,16}$');
  static final _plainNumber = RegExp(r'^-?\d{1,12}$');
  static final _groupedNumber = RegExp(
    r'^-?\d{1,3}(?:[ .\u00a0\u202f]\d{3}){1,3}$',
  );
  static final _groupSeparator = RegExp(r'[ .\u00a0\u202f]');

  static bool validNumberDraft(String value) =>
      _numberDraft.stringMatch(value) == value;
  static bool validNumber(String value) => _parseNumber(value) != null;

  static int? _parseNumber(String value) {
    final trimmed = value.trim();
    if (_plainNumber.stringMatch(trimmed) == trimmed)
      return int.tryParse(trimmed);
    if (_groupedNumber.stringMatch(trimmed) != trimmed) return null;
    return int.tryParse(trimmed.replaceAll(_groupSeparator, ''));
  }

  String? pattern(String input, List<String> ordered) {
    if (matches(input, ordered) != false) return null;
    return switch (kind) {
      CurriculumTaskKind.number => AnswerPattern.value(
        _parseNumber(answer!)!,
        _parseNumber(input)!,
      ),
      CurriculumTaskKind.order => AnswerPattern.sequence(sequence, ordered),
      _ => null,
    };
  }

  bool? matches(String input, List<String> ordered) => switch (kind) {
    CurriculumTaskKind.choice =>
      options.contains(input) ? input == answer : null,
    CurriculumTaskKind.number => switch (_parseNumber(input)) {
      final number? => number == _parseNumber(answer!),
      null => null,
    },
    CurriculumTaskKind.order =>
      ordered.length != sequence.length
          ? null
          : ordered.indexed.every((part) => part.$2 == sequence[part.$1]),
    CurriculumTaskKind.work || CurriculumTaskKind.writing => null,
  };
}

final class CurriculumGoal {
  CurriculumGoal.fromMap(
    CurriculumSubject subject,
    Map<String, dynamic> map, {
    List<Object?> practice = const [],
  }) : id = map['id'] as String,
       area = map['area'] as String,
       title = map['title'] as String,
       linkedAreas = _strings(map['goals']),
       originalCount = (map['tasks'] as List).length,
       tasks = List.unmodifiable(
         [
           ...map['tasks'] as List,
           ...practice,
         ].cast<Map<String, dynamic>>().map(CurriculumTask.fromMap),
       ) {
    if (practice.isNotEmpty &&
        (practice.length != 2 ||
            tasks
                .skip(originalCount)
                .any(
                  (t) =>
                      t.sourceTask == null ||
                      t.sourceTask! < 0 ||
                      t.sourceTask! >= originalCount ||
                      !t.closed ||
                      (t.cards.length < 2 && t.visual == null) ||
                      t.cards.any((v) => v.trim().isEmpty) ||
                      (t.hintTr ?? '').trim().isEmpty ||
                      t.hint.trim().isEmpty ||
                      t.explanation.trim().isEmpty,
                ))) {
      throw FormatException('Invalid practice material for $id');
    }
    if (!RegExp('^${subject.prefix}[1-4]\\.[0-9]{2}\$').hasMatch(id) ||
        area.trim().isEmpty ||
        title.trim().isEmpty ||
        tasks.isEmpty) {
      throw const FormatException('Invalid curriculum goal');
    }
  }

  final String id, area, title;
  final List<String> linkedAreas;
  final List<CurriculumTask> tasks;
  final int originalCount;
  int sourceIndex(int index) => tasks[index].sourceTask ?? index;

  bool get reading =>
      id.startsWith('D') && (id.endsWith('.03') || id.endsWith('.04'));
  int get grade => int.parse(id[1]);
  String get competency => 'curriculum:$id';
  String taskId(int index) => index < originalCount
      ? '$competency:${index + 1}'
      : '$competency:practice:${index - originalCount + 1}';
}

final class CurriculumCatalog {
  CurriculumCatalog.fromList(
    this.subject,
    List<Object?> json, {
    Map<String, dynamic>? practice,
  }) : goals = List.unmodifiable(
         json.cast<Map<String, dynamic>>().map(
           (map) => CurriculumGoal.fromMap(
             subject,
             map,
             practice: practice == null
                 ? const []
                 : practice[map['id']] as List,
           ),
         ),
       ) {
    if ((practice != null &&
            (practice.length != goals.length ||
                goals.any((g) => g.tasks.length != g.originalCount + 2))) ||
        goals.isEmpty ||
        goals.map((goal) => goal.id).toSet().length != goals.length) {
      throw const FormatException('Empty or duplicate curriculum goals');
    }
  }

  final CurriculumSubject subject;
  final List<CurriculumGoal> goals;
  List<int> get grades =>
      goals.map((goal) => goal.grade).toSet().toList()..sort();
}

List<String> _strings(Object? data) =>
    data == null ? const [] : List.unmodifiable((data as List).cast<String>());
