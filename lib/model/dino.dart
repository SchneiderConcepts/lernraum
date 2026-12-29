import 'learning_world.dart';

final class Dino {
  const Dino([this.steps = 0, this.done = 0, this.completed = const {}]);
  factory Dino.read(Map<String, dynamic>? data) {
    int value(String key, int max) => switch (data?[key]) {
      final int n when n >= 0 && n <= max => n,
      _ => 0,
    };
    final saved = data?['completed'];
    return Dino(value('steps', 15), value('done', 32767), {
      if (saved is Map)
        for (final world in LearningWorld.interests)
          if (saved[world] case final int mask when mask >= 0 && mask <= 32767)
            world: mask,
    });
  }
  final int steps, done;
  // One unfinished path follows the child. Finished paths stay in their world.
  final Map<String, int> completed;
  Dino inWorld(String world) => completed.containsKey(world)
      ? Dino(answers.length, completed[world]!)
      : this;

  Dino leave(String world) =>
      steps == answers.length && !completed.containsKey(world)
      ? Dino(0, 0, {...completed, world: done})
      : this;

  Dino advanceIn(String world, int? task) {
    if (!completed.containsKey(world)) return advance(task);
    final updated = inWorld(world).advance(task);
    return Dino(steps, done, {...completed, world: updated.done});
  }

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
      : Dino(
          steps < 15 ? steps + 1 : 15,
          i == null ? done : done | (1 << i),
          completed,
        );
  Map<String, dynamic> toMap() => {
    'steps': steps,
    'done': done,
    if (completed.isNotEmpty) 'completed': completed,
  };
  static const answers = [1, 0, 2, 1, 2, 0, 2, 1, 0, 2, 1, 2, 0, 2, 1];
}
