import 'math_story.dart';

enum RoundKind {
  math('mathematics', 5),
  reading('german', 3);

  const RoundKind(this.subject, this.defaultSize);
  final String subject;
  final int defaultSize;
}

abstract interface class RoundTask {
  String get id;
  int get grade;
  String get competency;
  String get hint;
}

enum ArithmeticOperation {
  addition('+'),
  subtraction('−'),
  multiplication('×'),
  division('÷');

  const ArithmeticOperation(this.symbol);
  final String symbol;
}

final class MathRoundTask implements RoundTask {
  const MathRoundTask({
    required this.id,
    required this.grade,
    required this.competency,
    required this.first,
    required this.second,
    required this.operation,
    required this.instruction,
    required this.hint,
    required this.contexts,
  });

  factory MathRoundTask.fromMap(Map<String, dynamic> map) {
    final task = MathRoundTask(
      id: map['id'] as String,
      grade: map['grade'] as int,
      competency: map['competency'] as String,
      first: map['a'] as int,
      second: map['b'] as int,
      operation: ArithmeticOperation.values.firstWhere(
        (operation) => operation.symbol == map['op'],
      ),
      instruction: map['instruction'] as String,
      hint: map['hint'] as String,
      contexts: Map<String, String>.unmodifiable(
        (map['contexts'] as Map<Object?, Object?>? ?? const {})
            .cast<String, String>(),
      ),
    );
    if (task.first < 0 ||
        task.second < 0 ||
        (task.operation == ArithmeticOperation.subtraction &&
            task.second > task.first) ||
        (task.operation == ArithmeticOperation.division &&
            (task.second == 0 || task.first % task.second != 0))) {
      throw const FormatException('Unsupported arithmetic round operands');
    }
    return task;
  }

  @override
  final String id;
  @override
  final int grade;
  @override
  final String competency;
  @override
  final String hint;
  final String instruction;
  final int first;
  final int second;
  final ArithmeticOperation operation;
  final Map<String, String> contexts;

  int get answer => switch (operation) {
    ArithmeticOperation.addition => first + second,
    ArithmeticOperation.subtraction => first - second,
    ArithmeticOperation.multiplication => first * second,
    ArithmeticOperation.division => first ~/ second,
  };

  String taskCopy(String? theme) => contexts[theme] ?? instruction;

  MathStory? storyFor(String? theme) => MathStory.fromText(contexts[theme]);

  bool? matches(String raw) {
    final input = raw.trim();
    if (!RegExp(r'^\d{1,7}$').hasMatch(input)) return null;
    return int.tryParse(input) == answer;
  }

  bool isTwoDigitReversal(String raw) {
    final expected = answer.toString();
    return expected.length == 2 &&
        expected[0] != expected[1] &&
        raw.trim() == '${expected[1]}${expected[0]}';
  }
}

abstract class ChoiceRoundTask implements RoundTask {
  List<String> get choices;
  int get answerIndex;

  bool? matches(int? input) {
    if (input == null || input < 0 || input >= choices.length) return null;
    return input == answerIndex;
  }

  void validateChoices() {
    if (choices.length < 2 ||
        choices.any((choice) => choice.trim().isEmpty) ||
        choices.length != choices.toSet().length ||
        answerIndex < 0 ||
        answerIndex >= choices.length) {
      throw const FormatException('Invalid round choices');
    }
  }
}

enum MathTopic { measurement, geometry, data }

enum RoundShape { circle, triangle, square, rectangle }

sealed class TopicDisplay {
  const TopicDisplay();

  factory TopicDisplay.fromMap(Map<String, dynamic> map) {
    if (map['shapes'] case final List<Object?> shapes) {
      return ShapeDisplay(
        List.unmodifiable(shapes.cast<String>().map(RoundShape.values.byName)),
      );
    }
    if (map['grid'] case final List<Object?> grid) {
      return GridDisplay(List.unmodifiable(grid.cast<String>()));
    }
    final scale = map['unitsPerMark'] as int?;
    final rows = (map['rows'] as List<Object?>).cast<List<Object?>>().map(
      (row) => (row[0] as String, row[1] as int),
    );
    return DataDisplay(
      map['heading'] as String,
      List.unmodifiable(rows),
      scale,
    );
  }

  String get representation;
}

final class ShapeDisplay extends TopicDisplay {
  const ShapeDisplay(this.shapes);
  final List<RoundShape> shapes;
  @override
  String get representation => 'visual';
}

final class GridDisplay extends TopicDisplay {
  const GridDisplay(this.rows);
  final List<String> rows;
  @override
  String get representation => 'visual';
}

final class DataDisplay extends TopicDisplay {
  const DataDisplay(this.heading, this.rows, this.unitsPerMark);
  final String heading;
  final List<(String, int)> rows;
  final int? unitsPerMark;
  @override
  String get representation => unitsPerMark == null ? 'table' : 'visual';
}

final class TopicRoundTask extends ChoiceRoundTask {
  TopicRoundTask.fromMap(Map<String, dynamic> map)
    : id = map['id'] as String,
      grade = map['grade'] as int,
      competency = map['competency'] as String,
      topic = MathTopic.values.byName(map['topic'] as String),
      question = map['question'] as String,
      choices = List<String>.unmodifiable(
        (map['choices'] as List).cast<String>(),
      ),
      answerIndex = map['answerIndex'] as int,
      hint = map['hint'] as String,
      example = map['example'] as String,
      display = map['display'] == null
          ? null
          : TopicDisplay.fromMap(map['display'] as Map<String, dynamic>) {
    validateChoices();
  }

  @override
  final String id;
  @override
  final int grade;
  @override
  final String competency;
  @override
  final String hint;
  @override
  final List<String> choices;
  @override
  final int answerIndex;
  final MathTopic topic;
  final String question;
  final String example;
  final TopicDisplay? display;
  String get representation => display?.representation ?? 'text';
}

final class ReadingRoundTask extends ChoiceRoundTask {
  ReadingRoundTask({
    required this.id,
    required this.grade,
    required this.competency,
    required this.title,
    required this.paragraphs,
    required this.question,
    required this.choices,
    required this.answerIndex,
    required this.hint,
  }) {
    if (paragraphs.isEmpty) {
      throw const FormatException('Missing reading round text');
    }
    validateChoices();
  }

  factory ReadingRoundTask.fromMap(Map<String, dynamic> map) =>
      ReadingRoundTask(
        id: map['id'] as String,
        grade: map['grade'] as int,
        competency: map['competency'] as String,
        title: map['title'] as String,
        paragraphs: List<String>.unmodifiable(
          (map['paragraphs'] as List<Object?>).cast<String>(),
        ),
        question: map['question'] as String,
        choices: List<String>.unmodifiable(
          (map['choices'] as List<Object?>).cast<String>(),
        ),
        answerIndex: map['answerIndex'] as int,
        hint: map['hint'] as String,
      );

  @override
  final String id;
  @override
  final int grade;
  @override
  final String competency;
  @override
  final String hint;
  final String title;
  final List<String> paragraphs;
  final String question;
  @override
  final List<String> choices;
  @override
  final int answerIndex;
}
