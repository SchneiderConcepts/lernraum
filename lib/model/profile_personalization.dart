import 'companion_identity.dart';
import 'dino.dart';
import 'world_rewards.dart';
import 'learning_world.dart';
import 'profile_preferences.dart';

final class ProfilePersonalization {
  const ProfilePersonalization({
    this.dino,
    this.rewards,
    this.companion,
    this.world,
    this.preferences,
  });

  final Dino? dino;
  final WorldRewards? rewards;
  final CompanionIdentity? companion;
  final LearningWorld? world;
  final ProfilePreferences? preferences;

  factory ProfilePersonalization.fromTransfer(Map<String, dynamic> map) {
    final companion = map['companion'];
    if (companion != null &&
        (companion is! Map<String, dynamic> ||
            CompanionIdentity.fromMap(companion) == null)) {
      throw const FormatException('Invalid transferred companion');
    }

    final world = map['world'];
    if (world != null) {
      if (world is! Map<String, dynamic> ||
          (world['interest'] != null &&
              !LearningWorld.interests.contains(world['interest'])) ||
          !WorldDecoration.values.any(
            (item) => item.name == world['decoration'],
          ) ||
          world['quiet'] is! bool ||
          !_validDiscoveries(world['discoveries'])) {
        throw const FormatException('Invalid transferred learning world');
      }
    }

    final preferences = map['appearance'];
    if (preferences != null && preferences is! Map<String, dynamic>) {
      throw const FormatException('Invalid transferred profile preferences');
    }

    final adventure = map['dino'];
    Dino? dino;
    if (adventure != null) {
      if (adventure is! Map<String, dynamic>) {
        throw const FormatException('Invalid adventure');
      }
      dino = Dino.read(adventure);
      final completed = adventure['completed'];
      if (completed != null &&
          (completed is! Map || completed.length != dino.completed.length)) {
        throw const FormatException('Invalid completed adventures');
      }
      if (adventure['steps'] is! int ||
          adventure['done'] is! int ||
          dino.steps != adventure['steps'] ||
          dino.done != adventure['done'] ||
          Iterable<int>.generate(
                Dino.answers.length,
                (index) => index,
              ).where(dino.solved).length >
              dino.steps) {
        throw const FormatException('Invalid adventure progress');
      }
    }
    final items = map['rewards'];
    WorldRewards? rewards;
    if (items != null) {
      if (items is! Map<String, dynamic> ||
          items['coins'] is! int ||
          items['owned'] is! List ||
          items['equipped'] is! List ||
          items.containsKey('credited')) {
        throw const FormatException('Invalid rewards');
      }
      rewards = WorldRewards.fromMap(items);
      if (rewards.coins != items['coins'] ||
          rewards.owned.length != (items['owned'] as List).length ||
          rewards.equipped.length != (items['equipped'] as List).length) {
        throw const FormatException('Invalid reward selection');
      }
    }
    return ProfilePersonalization(
      dino: dino,
      rewards: rewards,
      preferences: preferences == null
          ? null
          : ProfilePreferences.fromTransfer(
              preferences as Map<String, dynamic>,
            ),
      companion: CompanionIdentity.fromMap(companion as Map<String, dynamic>?),
      world: world == null
          ? null
          : LearningWorld.fromMap(world as Map<String, dynamic>),
    );
  }

  static bool _validDiscoveries(Object? values) =>
      values is List &&
      values.length <= Discovery.values.length &&
      values.length == values.toSet().length &&
      values.every((name) => Discovery.values.any((item) => item.name == name));

  Map<String, Map<String, dynamic>> toMap() => {
    if (dino case final value?) 'dino': value.toMap(),
    if (rewards case final value?) 'rewards': value.toMap()..remove('credited'),
    if (companion case final value?) 'companion': value.toMap(),
    if (world case final value?) 'world': value.toMap(),
    if (preferences case final value?) 'appearance': value.toMap(),
  };
}
