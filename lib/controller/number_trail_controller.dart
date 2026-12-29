import 'package:flutter/foundation.dart';

import '../model/number_trail.dart';
import 'practice_cursor.dart';

class NumberTrailController {
  NumberTrailController(
    this.grade,
    TrailKind initial,
    this.cursor,
    this.onSolved,
  ) {
    select(initial);
  }
  final int grade;
  final PracticeCursor cursor;
  final VoidCallback? onSolved;
  late TrailTask task;
  bool? result;
  TrailKind get next =>
      TrailKind.values[(task.kind.index + 1) % TrailKind.values.length];
  void select(TrailKind kind) {
    task = TrailTask(
      kind,
      grade,
      cursor.read('numbers-${kind.name}') % TrailTask.size,
    );
    result = null;
  }

  void check(int value) {
    if (result == true || !task.options.contains(value)) return;
    result = value == task.answer;
    if (result == true) {
      cursor.advance(
        'numbers-${task.kind.name}',
        (task.index + 1) % TrailTask.size,
      );
      onSolved?.call();
    }
  }
}
