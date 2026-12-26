enum RewardSlot { accessory, pet, decoration }

enum WorldReward {
  camera(RewardSlot.accessory, 1),
  backpack(RewardSlot.accessory, 2),
  rabbit(RewardSlot.pet, 3),
  bird(RewardSlot.pet, 3),
  flowers(RewardSlot.decoration, 1),
  tent(RewardSlot.decoration, 3);

  const WorldReward(this.slot, this.cost);

  final RewardSlot slot;
  final int cost;
}

final class WorldRewards {
  const WorldRewards({
    this.coins = 0,
    this.credited = const {},
    this.owned = const {},
    this.equipped = const {},
  });

  factory WorldRewards.fromMap(Map<String, dynamic>? map) {
    final coins = map?['coins'];
    final owned = _rewards(map?['owned']);
    return WorldRewards(
      coins: coins is int && coins >= 0 ? coins : 0,
      credited: {
        if (map?['credited'] case final List stored)
          ...stored.whereType<String>(),
      },
      owned: owned,
      equipped: {
        for (final item in _rewards(map?['equipped']))
          if (owned.contains(item)) item.slot: item,
      },
    );
  }

  static Set<WorldReward> _rewards(Object? names) => {
    if (names is List)
      for (final item in WorldReward.values)
        if (names.contains(item.name)) item,
  };

  final int coins;
  final Set<String> credited;
  final Set<WorldReward> owned;
  final Map<RewardSlot, WorldReward> equipped;

  WorldRewards credit(String unit) {
    if (credited.contains(unit)) return this;
    return WorldRewards(
      coins: coins + 1,
      credited: {...credited, unit},
      owned: owned,
      equipped: equipped,
    );
  }

  WorldRewards select(WorldReward item) {
    final purchased = owned.contains(item);
    if (equipped[item.slot] == item || (!purchased && coins < item.cost)) {
      return this;
    }
    return WorldRewards(
      coins: purchased ? coins : coins - item.cost,
      credited: credited,
      owned: purchased ? owned : {...owned, item},
      equipped: {...equipped, item.slot: item},
    );
  }

  Map<String, dynamic> toMap() => {
    'coins': coins,
    'credited': credited.toList(),
    'owned': [for (final item in owned) item.name],
    'equipped': [for (final item in equipped.values) item.name],
  };
}
