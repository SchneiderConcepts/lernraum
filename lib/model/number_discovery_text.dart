import 'messages.dart';
import 'number_discovery.dart';

abstract final class NumberDiscoveryText {
  static String text(String key, {Map<String, Object?> values = const {}}) =>
      Messages.text('NumberDiscovery_$key', values: values);

  static String instruction(
    String key, {
    Map<String, Object?> values = const {},
  }) => Messages.text(
    'NumberDiscovery_$key',
    values: values,
    channel: MessageChannel.instruction,
  );

  static String station(NumberStation station) => text(station.name);

  static String strategy(NumberStrategy strategy) => text(strategy.name);

  static String way(
    StrategyExercise exercise,
    int index, {
    bool spoken = false,
  }) {
    final name = switch (exercise.strategy) {
      NumberStrategy.doubleNumber => 'doubleNumber',
      NumberStrategy.inverse => 'inverse',
      _ => 'addition',
    };
    return Messages.text(
      'NumberDiscovery_way_${name}_$index',
      values: {
        'first': exercise.first,
        'second': exercise.second,
        'total': exercise.total,
      },
      channel: spoken ? MessageChannel.instruction : MessageChannel.ui,
    );
  }
}
