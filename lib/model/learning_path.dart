import 'curriculum.dart';
import 'learning_progress.dart';

/// The authored order is never the displayed answer key.
final class PathQuestion {
  PathQuestion.fromList(List<Object?> row)
    : prompt = _nonEmpty(row[0]),
      answer = _nonEmpty(row[1]),
      distractor = _nonEmpty(row[2]),
      explanation = _nonEmpty(row[3]) {
    if (row.length != 4 || answer == distractor) {
      throw const FormatException('Invalid path question');
    }
  }

  final String prompt, answer, distractor, explanation;

  List<String> options(String attempt) {
    final seed = attempt.codeUnits.fold<int>(0, (a, b) => a ^ b);
    return seed.isEven ? [answer, distractor] : [distractor, answer];
  }
}

final class GuidedRoute {
  GuidedRoute.fromList(List<Object?> row)
    : title = _nonEmpty(row[0]),
      model = _nonEmpty(row[1]),
      question = PathQuestion.fromList(row.sublist(2));

  final String title, model;
  final PathQuestion question;
}

final class PathApplication {
  PathApplication.fromMap(
    CurriculumGoal goal,
    Map<String, dynamic> map,
    int number,
  ) : id = '${goal.competency}:transfer:$number',
      transfer = PathQuestion.fromList(map['transfer'] as List),
      reason = PathQuestion.fromList(map['reason'] as List),
      reflection = _nonEmpty(map['reflect']);
  final String id, reflection;
  final PathQuestion transfer, reason;
}

final class LearningPath {
  LearningPath.fromMap(this.goal, Map<String, dynamic> map)
    : routes = List.unmodifiable(
        (map['routes'] as List).cast<List<Object?>>().map(GuidedRoute.fromList),
      ),
      base = PathApplication.fromMap(goal, map, 1) {
    final variants = (map['variants'] as List? ?? const [])
        .cast<Map<String, dynamic>>();
    final byTask = <int, PathApplication>{};
    for (final (index, row) in variants.indexed) {
      final variant = PathApplication.fromMap(goal, row, index + 2);
      final targets = (row['tasks'] as List).cast<int>();
      if (targets.isEmpty) {
        throw FormatException('Missing application target for ${goal.id}');
      }
      for (final task in targets) {
        if (task < 0 ||
            task >= goal.originalCount ||
            byTask.containsKey(task)) {
          throw FormatException('Invalid application target for ${goal.id}');
        }
        byTask[task] = variant;
      }
    }
    applications = List.unmodifiable(
      List.generate(
        goal.tasks.length,
        (i) => byTask[goal.sourceIndex(i)] ?? base,
      ),
    );
    if (applications.toSet().length != variants.length + 1) {
      throw FormatException('Unreachable application for ${goal.id}');
    }
    if (routes.length < 2 ||
        routes.map((route) => route.title).toSet().length != routes.length ||
        {
              ...applications.map((a) => a.transfer.prompt),
              ...routes.map((r) => r.question.prompt),
            }.length !=
            routes.length + variants.length + 1) {
      throw FormatException(
        'Missing or duplicate learning route for ${goal.id}',
      );
    }
  }

  final CurriculumGoal goal;
  final List<GuidedRoute> routes;
  final PathApplication base;
  late final List<PathApplication> applications;

  static Map<String, LearningPath> load(
    CurriculumCatalog catalog,
    Map<String, dynamic> data,
  ) {
    if (data.length != catalog.goals.length) {
      throw const FormatException('Path catalog does not match curriculum');
    }
    return Map.unmodifiable({
      for (final goal in catalog.goals)
        goal.id: LearningPath.fromMap(
          goal,
          data[goal.id] as Map<String, dynamic>,
        ),
    });
  }
}

String _nonEmpty(Object? text) {
  if (text is! String || text.trim().isEmpty) {
    throw const FormatException('Missing path text');
  }
  return text.trim();
}

typedef SubjectBridge = ({PathTarget target, String prompt});
typedef PathTarget = ({LearningPath source, int index});

/// Targets refer to the authored route or task, never its position in the UI.
final class PathLinks {
  const PathLinks._(
    this._previous,
    this._focus,
    this._starter,
    this._rounds,
    this._bridges,
  );
  static const empty = PathLinks._({}, {}, {}, {}, {});
  final Map<String, List<PathTarget>> _previous;
  final Map<String, List<int>> _focus, _starter;
  final Map<String, PathTarget> _rounds;
  final Map<String, SubjectBridge> _bridges;
  SubjectBridge? bridge(String id) => _bridges[id];

  factory PathLinks.fromMap(
    Map<String, LearningPath> paths,
    Map<String, dynamic> data, {
    Map<String, dynamic>? bridges,
  }) {
    final previous = <String, List<PathTarget>>{};

    final rounds = <String, PathTarget>{};
    PathTarget resolve(String key, {required bool route}) {
      final parts = key.split('/');
      final source = paths[parts.first];
      final index = int.tryParse(parts.last);
      if (parts.length != 2 ||
          source == null ||
          index == null ||
          index < 0 ||
          index >= (route ? source.routes.length : source.goal.tasks.length)) {
        throw FormatException('Unknown learning path target $key');
      }
      return (source: source, index: index);
    }

    for (final entry in (data['previous'] as Map<String, dynamic>).entries) {
      final child = paths[entry.key]?.goal;
      final rows = (entry.value as List)
          .cast<String>()
          .map((v) => resolve(v, route: true))
          .toList();
      if (child == null ||
          rows.length != child.originalCount ||
          rows.any(
            (t) =>
                t.source.goal.grade >= child.grade ||
                t.source.goal.id[0] != child.id[0],
          )) {
        throw FormatException('Invalid prerequisite for ${entry.key}');
      }
      previous[entry.key] = List.generate(
        child.tasks.length,
        (i) => rows[child.sourceIndex(i)],
      );
    }
    Map<String, List<int>> indexesFor(String group) {
      final result = <String, List<int>>{};
      for (final entry in (data[group] as Map<String, dynamic>).entries) {
        final path = paths[entry.key];
        final indexes = (entry.value as List).cast<int>();
        if (path == null ||
            indexes.length != path.goal.originalCount ||
            indexes.any((index) => index < 0 || index >= path.routes.length)) {
          throw FormatException('Invalid task route index ${entry.key}');
        }
        result[entry.key] = List.generate(
          path.goal.tasks.length,
          (i) => indexes[path.goal.sourceIndex(i)],
        );
      }
      return result;
    }

    final focus = indexesFor('focus');
    final starter = indexesFor('starter');
    for (final entry in starter.entries) {
      if (entry.value.indexed.any(
        (pair) => focus[entry.key]?[pair.$1] == pair.$2,
      )) {
        throw FormatException('Duplicate starter for ${entry.key}');
      }
    }
    if (paths.values.any(
      (p) =>
          !focus.containsKey(p.goal.id) ||
          (p.goal.grade == 1 && !starter.containsKey(p.goal.id)) ||
          (p.goal.grade > 1 && !previous.containsKey(p.goal.id)),
    )) {
      throw const FormatException('Missing task links');
    }
    for (final entry
        in (data['rounds'] as Map).cast<String, String>().entries) {
      rounds[entry.key] = resolve(entry.value, route: false);
    }
    final cross = <String, SubjectBridge>{};
    if (bridges != null) {
      for (final entry in paths.entries) {
        final row = bridges[entry.key] as Map?;
        if (row == null)
          throw FormatException('Missing bridge for ${entry.key}');
        final target = resolve(_nonEmpty(row['route']), route: true);
        if (target.source.goal.id[0] == entry.key[0] ||
            target.source.goal.grade > entry.value.goal.grade) {
          throw FormatException('Invalid bridge for ${entry.key}');
        }
        cross[entry.key] = (target: target, prompt: _nonEmpty(row['prompt']));
      }
    }
    return PathLinks._(previous, focus, starter, rounds, cross);
  }

  PathTarget? previous(String goalId, int task) => _previous[goalId]?[task];
  int primary(String goalId, int task) => _focus[goalId]?[task] ?? 0;
  int? starter(String goalId, int task) => _starter[goalId]?[task];
  PathTarget? fromRound(String taskId) => _rounds[taskId];
}

final class PathSuggestion {
  const PathSuggestion(this.goal, this.taskIndex, {required this.recall});
  final CurriculumGoal goal;
  final int taskIndex;
  final bool recall;

  static PathSuggestion? from(
    PracticePrompt? prompt,
    Iterable<CurriculumGoal> goals,
    Map<String, LearningPath> paths,
  ) {
    if (prompt == null) return null;
    final goal = goals
        .where((g) => g.competency == prompt.competency)
        .firstOrNull;
    if (goal == null) return null;
    final closed = goal.tasks.indexed.where((pair) => pair.$2.closed);
    if (closed.isEmpty) return null;
    final target = prompt.preferredTask ?? prompt.retryTask;
    final path = paths[goal.id];
    final preferred = goal.tasks.indexed.where(
      (pair) =>
          goal.taskId(pair.$1) == target ||
          path?.applications[pair.$1].id == target,
    );
    final selected =
        preferred.where((pair) => pair.$2.closed).firstOrNull ??
        preferred.firstOrNull;
    return PathSuggestion(
      goal,
      selected?.$1 ?? closed.first.$1,
      recall: prompt.preferredTask != null,
    );
  }
}
