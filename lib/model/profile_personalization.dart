import 'companion_identity.dart';
import 'learning_world.dart';
import 'profile_preferences.dart';

final class ProfilePersonalization {
  const ProfilePersonalization({this.companion, this.world, this.preferences});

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

    return ProfilePersonalization(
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
    if (companion case final value?) 'companion': value.toMap(),
    if (world case final value?) 'world': value.toMap(),
    if (preferences case final value?) 'appearance': value.toMap(),
  };
}
