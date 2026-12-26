import 'workshop_task.dart';

final class LanguageTile {
  const LanguageTile(this.id, this.label);
  final String id;
  final String label;
}

final class LanguageTask implements WorkshopTask {
  const LanguageTask({
    required this.id,
    required this.competency,
    required this.activity,
    required this.grade,
    required this.title,
    required this.prompt,
    required this.hint,
    required this.example,
    required this.tiles,
    required this.validation,
    this.context,
    this.transfer = false,
  });

  factory LanguageTask.fromMap(Map<String, dynamic> data) {
    final tiles = (data['tiles'] as List<Object?>).cast<Map<String, dynamic>>();
    return LanguageTask(
      id: data['id'] as String,
      competency: data['competency'] as String,
      activity: data['kind'] as String,
      grade: data['grade'] as int,
      title: data['title'] as String,
      prompt: data['prompt'] as String,
      context: data['context'] as String?,
      hint: data['hint'] as String,
      example: data['example'] as String,
      tiles: List.unmodifiable(
        tiles.map(
          (tile) => LanguageTile(tile['id'] as String, tile['label'] as String),
        ),
      ),
      validation: data['validation'] as Map<String, dynamic>,
      transfer: data['transfer'] == true,
    );
  }

  @override
  final String id;
  @override
  final String competency;
  @override
  final String activity;
  @override
  final bool transfer;
  final int grade;
  final String title;
  final String prompt;
  final String? context;
  final String hint;
  final String example;
  final List<LanguageTile> tiles;
  final Map<String, dynamic> validation;

  String get strategy => validation['strategy'] as String;

  static List<String> _sequence(Object? data) =>
      (data as List<Object?>).cast<String>();

  List<List<String>> _sequences(String field) =>
      (validation[field] as List<Object?>).map(_sequence).toList();

  int get requiredTiles => switch (strategy) {
    'exact' || 'normalized' => _sequence(validation['sequence']).length,
    'alternatives' =>
      _sequences('sequences')
          .map((sequence) => sequence.length)
          .reduce((first, second) => first < second ? first : second),
    'structure' => _sequences(
      'blocks',
    ).fold(0, (count, block) => count + block.length + 1),
    _ => 1,
  };

  bool? matches(List<String> selected) {
    if (selected.length < requiredTiles ||
        selected.toSet().length != selected.length) {
      return null;
    }
    final labels = {for (final tile in tiles) tile.id: tile.label};
    if (selected.any((id) => !labels.containsKey(id))) return null;
    final answer = selected.map((id) => labels[id]!).toList();
    return switch (strategy) {
      'exact' => _equals(answer, _sequence(validation['sequence'])),
      'normalized' => _equals(
        answer.map(_normalize).toList(),
        _sequence(validation['sequence']).map(_normalize).toList(),
      ),
      'alternatives' => _sequences(
        'sequences',
      ).any((solution) => _equals(answer, solution)),
      'structure' => _matchesStructure(answer),
      'dictionary' =>
        answer.length == 1 &&
            _sequence(validation['acceptedVariants']).contains(answer.single),
      'rule' =>
        validation['rule'] == 'question-mark' && _equals(answer, const ['?']),
      _ => null,
    };
  }

  String _normalize(String value) {
    final options = validation['normalization'] as Map<String, dynamic>?;
    final normalized = options?['collapseSpace'] == true
        ? value.trim().replaceAll(RegExp(r'\s+'), ' ')
        : value;
    return options?['foldCase'] == true ? normalized.toLowerCase() : normalized;
  }

  bool _matchesStructure(List<String> answer) {
    final connector = validation['connector'] as String;
    final terminator = validation['terminator'] as String;
    if (answer.last != terminator) return false;
    final remaining = _sequences('blocks');
    var clause = <String>[];
    bool closeClause() {
      final index = remaining.indexWhere((block) => _equals(clause, block));
      if (index < 0) return false;
      remaining.removeAt(index);
      clause = [];
      return true;
    }

    for (final token in answer.take(answer.length - 1)) {
      if (token == terminator) return false;
      if (token == connector) {
        if (!closeClause()) return false;
      } else {
        clause.add(token);
      }
    }
    return closeClause() && remaining.isEmpty;
  }

  static bool _equals(List<String> left, List<String> right) =>
      left.length == right.length &&
      left.indexed.every((entry) => entry.$2 == right[entry.$1]);
}
