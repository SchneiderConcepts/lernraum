import 'learning_observation.dart';

enum WorldDecoration { tree, lantern, kite, pinwheel, flowers, snowman }

enum Discovery {
  maths,
  reading,
  workshop,
  strategy,
  pause,
  persistence,
  independent,
  representation,
  transfer,
  connection,
}

final class LearningWorld {
  const LearningWorld({
    this.interest,
    this.decoration = WorldDecoration.tree,
    this.quiet = false,
    this.discoveries = const {},
  });

  factory LearningWorld.fromMap(Map<String, dynamic>? map) => LearningWorld(
    interest: switch (map?['interest']) {
      final String id => id,
      _ => null,
    },
    decoration:
        WorldDecoration.values
            .where((item) => item.name == map?['decoration'])
            .firstOrNull ??
        WorldDecoration.tree,
    quiet: map?['quiet'] == true,
    discoveries: {
      if (map?['discoveries'] case final List stored)
        for (final item in Discovery.values)
          if (stored.contains(item.name)) item,
    },
  );

  static const interests = {
    'nature',
    'pets',
    'horses',
    'unicorns',
    'fantasy',
    'music',
    'baking',
    'fashion',
    'art',
    'space',
    'dinosaurs',
    'vehicles',
  };

  String get scene => interests.contains(interest) ? interest! : 'nature';

  final String? interest;
  final WorldDecoration decoration;
  final bool quiet;
  final Set<Discovery> discoveries;

  Map<String, dynamic> toMap() => {
    'interest': interest,
    'decoration': decoration.name,
    'quiet': quiet,
    'discoveries': discoveries.map((item) => item.name).toList(),
  };
}

/// Only session-local activity is used. Reading a historical report never
/// unlocks a discovery, and the world persists only language-neutral flags.
final class DiscoverySession {
  final _retried = <String>{};
  final _firstView = <String, String>{};

  Set<Discovery> observe(LearningObservation event) {
    if (!event.answered || event.mode == 'exploration') return const {};
    final result = <Discovery>{};
    final attempt = event.attemptId;
    if (attempt != null) {
      if (_retried.remove(attempt)) result.add(Discovery.persistence);
      if (!event.correct) {
        if (_retried.length >= 32) _retried.remove(_retried.first);
        _retried.add(attempt);
      }
    }
    if (!event.correct || !{'practice', 'assessment'}.contains(event.mode)) {
      return result;
    }
    if (event.helpKind == 'bridge' &&
        event.competency.startsWith('curriculum:')) {
      result.add(Discovery.connection);
    }
    if (!event.supported) result.add(Discovery.independent);
    if (event.transfer && event.mode == 'assessment') {
      result.add(Discovery.transfer);
    }
    if (event.representation case final view?) {
      if (_firstView.putIfAbsent(event.competency, () => view) != view) {
        result.add(Discovery.representation);
      }
    }
    return result;
  }
}
