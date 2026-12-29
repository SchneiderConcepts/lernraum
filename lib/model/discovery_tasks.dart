part 'l10n/discovery_art_de_at.dart';
part 'l10n/discovery_design_de_at.dart';
part 'l10n/discovery_english_de_at.dart';
part 'l10n/discovery_german_de_at.dart';
part 'l10n/discovery_math_de_at.dart';
part 'l10n/discovery_movement_de_at.dart';
part 'l10n/discovery_music_de_at.dart';
part 'l10n/discovery_practice_de_at.dart';
part 'l10n/discovery_science_de_at.dart';
part 'l10n/discovery_travel_de_at.dart';
part 'discovery_extra.dart';
part 'discovery_grade_1.dart';
part 'discovery_grade_2.dart';
part 'discovery_grade_3.dart';
part 'discovery_grade_4.dart';

enum DiscoveryArea {
  science,
  english,
  travel,
  math,
  german,
  music,
  art,
  design,
  movement,
}

enum DiscoveryFormat { pair, order, multi, number }

class DiscoveryTask {
  const DiscoveryTask(
    this.title,
    this.question,
    this.solution,
    this.distractors,
    this.reason,
    this.steps,
    this.hint,
    this.scaffold, {
    this.english,
    this.showMap = false,
    this.format = DiscoveryFormat.pair,
  });
  final String title, question, reason, hint, scaffold;
  final List<String> solution, distractors, steps;
  final String? english;
  final bool showMap;
  final DiscoveryFormat format;
  bool get transfer => format != DiscoveryFormat.pair;
  bool matches(List<String> values) {
    if (values.length != solution.length) return false;
    if (format == DiscoveryFormat.multi) return solution.every(values.contains);
    for (int i = 0; i < values.length; i++) {
      if (values[i] != solution[i]) return false;
    }
    return true;
  }
}

typedef _Task = DiscoveryTask;

abstract final class DiscoveryCatalog {
  static String progressKey(DiscoveryArea area, int path) =>
      path == 0 ? 'discovery-${area.name}' : 'discovery-$path-${area.name}';

  static bool finished(
    int grade,
    int path,
    Map<String, dynamic>? Function(String) load,
  ) => DiscoveryArea.values.every((area) {
    final data = load(progressKey(area, path));
    return forGrade(
      area,
      grade,
    ).asMap().keys.every((i) => data?['done-$i'] == true);
  });

  static final _grades = [
    for (final (i, original) in [_grade1, _grade2, _grade3, _grade4].indexed)
      _extend(original, _extra(i + 1), i + 1),
  ];

  static Map<DiscoveryArea, List<DiscoveryTask>> _extend(
    Map<DiscoveryArea, List<DiscoveryTask>> original,
    Map<DiscoveryArea, List<DiscoveryTask>> extra,
    int grade,
  ) => {
    for (final area in DiscoveryArea.values)
      area: List<DiscoveryTask>.unmodifiable([
        ...original[area]!,
        ...extra[area]!,
        ..._practice(area, grade),
      ]),
  };
  static List<DiscoveryTask> forGrade(DiscoveryArea area, int grade) {
    RangeError.checkValueInInterval(grade, 1, 4, 'grade');
    return _grades[grade - 1][area]!;
  }

  static int total(int grade) =>
      _grades[grade - 1].values.fold(0, (n, l) => n + l.length);
}
