import '../model/learning_world.dart';
import '../model/messages.dart';

abstract final class WorldText {
  static String get title => Messages.text('WorldText_title');
  static String get open => Messages.text('WorldText_open');
  static String get design => Messages.text('WorldText_design');
  static String get discoveries => Messages.text('WorldText_discoveries');
  static String get empty => Messages.text('WorldText_empty');
  static String get storage => Messages.text('WorldText_storage');
  static String get hide => Messages.text('WorldText_hide');
  static String get save => Messages.text('WorldText_save');
  static String get saved => Messages.text('WorldText_saved');
  static String get saveError => Messages.text('WorldText_saveError');
  static String get interest => Messages.text('WorldText_interest');
  static String get neutral => Messages.text('WorldText_neutral');
  static String get roundEnd => Messages.text('WorldText_roundEnd');
  static String get leave => Messages.text('WorldText_leave');

  static String decoration(WorldDecoration decoration) => switch (decoration) {
    WorldDecoration.pinwheel => Messages.text('WorldText_decoration_pinwheel'),
    WorldDecoration.flowers => Messages.text('WorldText_decoration_flowers'),
    WorldDecoration.snowman => Messages.text('WorldText_decoration_snowman'),
    WorldDecoration.tree => Messages.text('WorldText_decoration_tree'),
    WorldDecoration.lantern => Messages.text('WorldText_decoration_lantern'),
    WorldDecoration.kite => Messages.text('WorldText_decoration_kite'),
  };

  static String discovery(Discovery discovery) => switch (discovery) {
    Discovery.maths => Messages.text('WorldText_discovery_maths'),
    Discovery.reading => Messages.text('WorldText_discovery_reading'),
    Discovery.workshop => Messages.text('WorldText_discovery_workshop'),
    Discovery.strategy => Messages.text('WorldText_discovery_strategy'),
    Discovery.pause => Messages.text('WorldText_discovery_pause'),
    Discovery.persistence => Messages.text('WorldText_discovery_persistence'),
    Discovery.independent => Messages.text('WorldText_discovery_independent'),
    Discovery.representation => Messages.text(
      'WorldText_discovery_representation',
    ),
    Discovery.connection => Messages.text('WorldText_discovery_connection'),
    Discovery.transfer => Messages.text('WorldText_discovery_transfer'),
  };
}
