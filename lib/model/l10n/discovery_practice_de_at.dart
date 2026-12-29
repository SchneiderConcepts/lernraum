part of '../discovery_tasks.dart';

// The index of a published task is its local checkpoint. Append only.
// Alternate strands so children revisit a skill after other activities.
List<DiscoveryTask> _practice(DiscoveryArea area, int grade) {
  final rows = switch (area) {
    DiscoveryArea.science => _science(grade),
    DiscoveryArea.travel => _travel(grade),
    DiscoveryArea.math => _math(grade),
    DiscoveryArea.german => _german(grade),
    DiscoveryArea.english => _english(grade),
    DiscoveryArea.music => _music(grade),
    DiscoveryArea.art => _art(grade),
    DiscoveryArea.design => _design(grade),
    DiscoveryArea.movement => _movement(grade),
  };
  return [for (final row in rows) ...row];
}

typedef _Rows = List<List<DiscoveryTask>>;

_Task _exercise(
  String title,
  String prompt,
  List<String> right,
  List<String> wrong,
  String reason,
  String hint,
  String help,
  String first,
  String second, {
  String? audio,
  bool numeric = false,
}) {
  final format = numeric
      ? DiscoveryFormat.number
      : wrong.isEmpty
      ? DiscoveryFormat.order
      : right.length == 1
      ? DiscoveryFormat.pair
      : DiscoveryFormat.multi;
  return _Task(
    title,
    prompt,
    List.unmodifiable(right),
    List.unmodifiable(wrong),
    reason,
    List.unmodifiable([first, second]),
    hint,
    help,
    format: format,
    english: audio,
  );
}

_Task _pick(
  String title,
  String prompt,
  String right,
  String wrong,
  String reason,
  String hint,
  String help,
  String first,
  String second, {
  String? audio,
}) => _exercise(
  title,
  prompt,
  [right],
  [wrong],
  reason,
  hint,
  help,
  first,
  second,
  audio: audio,
);

_Task _amount(
  String title,
  String prompt,
  int answer,
  String reason,
  String hint,
  String help,
  String first,
  String second,
) => _exercise(
  title,
  prompt,
  ['$answer'],
  [],
  reason,
  hint,
  help,
  first,
  second,
  numeric: true,
);

_Task _sequence(
  String title,
  String prompt,
  List<String> items,
  String reason,
  String hint,
  String help,
  String first,
  String second, {
  String? audio,
}) => _exercise(
  title,
  prompt,
  items,
  [],
  reason,
  hint,
  help,
  first,
  second,
  audio: audio,
);

_Task _both(
  String title,
  String prompt,
  String a,
  String b,
  String other,
  String reason,
  String hint,
  String help,
  String first,
  String second, {
  String? audio,
}) => _exercise(
  title,
  prompt,
  [a, b],
  [other],
  reason,
  hint,
  help,
  first,
  second,
  audio: audio,
);

// Five short investigations, each with a separate observation and follow-up.
typedef _Case = (
  String,
  String,
  String,
  String,
  String,
  String,
  String,
  String,
);
_Task _case(_Case data) {
  final (title, question, right, wrong, why, hint, help, action) = data;
  return _pick(
    title,
    question,
    right,
    wrong,
    why,
    hint,
    help,
    action,
    'Zeige noch ein Beispiel.',
  );
}

// The two sets are disjoint within each lesson. Each round tests identification
// from an example, a new example, a contrast and a two-item classification.
typedef _Contrast = (
  String,
  String,
  String,
  String,
  String,
  String,
  String,
  String,
  String,
);
List<_Task> _contrast(_Contrast data, String action, String extension) {
  final (name, left, a, b, whyLeft, right, c, d, whyRight) = data;
  return [
    _pick(
      '$name · Zuordnen',
      '$name – was passt zu „$a“?',
      left,
      right,
      '$a gehört zu „$left“. $whyLeft',
      'Vergleiche beide Möglichkeiten.',
      whyLeft,
      '$action $a.',
      '$extension $b.',
    ),
    _pick(
      '$name · Beispiel',
      '$name – was gehört zu „$right“?',
      d,
      b,
      '$d gehört zu „$right“. $whyRight',
      'Vergleiche die beiden Beispiele.',
      whyRight,
      '$action $d.',
      '$extension $c.',
    ),
    _pick(
      '$name · Vergleich',
      '$name – wohin gehört „$c“?',
      right,
      left,
      '$c gehört zu „$right“, $b zu „$left“.',
      whyLeft,
      whyRight,
      '$action $c.',
      'Vergleiche mit diesem Beispiel: $b.',
    ),
    _both(
      '$name · Zwei finden',
      '$name – welche zwei Beispiele passen zu „$left“?',
      a,
      b,
      d,
      '„$a“ und „$b“ gehören zusammen. $whyLeft',
      'Ein Beispiel gehört zur anderen Gruppe.',
      whyLeft,
      '$action $b.',
      'Erkläre den Unterschied zu diesem Beispiel: $d.',
    ),
  ];
}
