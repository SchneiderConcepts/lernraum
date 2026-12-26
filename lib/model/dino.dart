final class Dino {
  const Dino([this.steps = 0, this.done = 0]);
  factory Dino.read(Map<String, dynamic>? data) {
    int value(String key, int max) => switch (data?[key]) {
      final int n when n >= 0 && n <= max => n,
      _ => 0,
    };
    return Dino(value('steps', 15), value('done', 32767));
  }
  final int steps, done;
  int get nextTask =>
      List.generate(
        answers.length,
        (i) => i,
      ).where((i) => !solved(i)).firstOrNull ??
      0;
  int get station => switch (nextTask) {
    < 3 => 0,
    < 5 => 1,
    < 10 => 2,
    < 13 => 3,
    _ => 4,
  };
  int get stage => steps ~/ 3;
  bool solved(int i) => done & (1 << i) != 0;
  Dino advance([int? i]) => i != null && solved(i)
      ? this
      : Dino(steps < 15 ? steps + 1 : 15, i == null ? done : done | (1 << i));
  Map<String, int> toMap() => {'steps': steps, 'done': done};
  static const answers = [1, 0, 2, 1, 2, 0, 2, 1, 0, 2, 1, 2, 0, 2, 1];
}
