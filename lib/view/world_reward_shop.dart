import 'package:flutter/material.dart';

import '../model/reward_text.dart';
import '../model/messages.dart';
import 'read_aloud.dart';
import '../model/world_rewards.dart';
import 'learning_layout.dart';

class WorldRewardShop extends StatelessWidget {
  const WorldRewardShop({
    required this.rewards,
    required this.onSelect,
    this.busy = false,
    super.key,
  });

  final WorldRewards rewards;
  final ValueChanged<WorldReward> onSelect;
  final bool busy;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      Semantics(
        header: true,
        child: Text(
          RewardText.collection,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      Semantics(
        liveRegion: true,
        child: Text(RewardText.balance(rewards.coins)),
      ),
      Row(
        children: [
          Expanded(child: Text(Messages.text('Reward_how'))),
          ReadAloud(
            Messages.text('Reward_how', channel: MessageChannel.instruction),
            compact: true,
          ),
        ],
      ),
      LearningFields(
        children: [for (final item in WorldReward.values) _offer(item)],
      ),
    ],
  );

  Widget _offer(WorldReward item) {
    final owned = rewards.owned.contains(item);
    final equipped = rewards.equipped[item.slot] == item;
    return LearningSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Row(
            children: [
              Icon(worldRewardIcon(item)),
              const SizedBox(width: 8),
              Expanded(child: Text(RewardText.label(item))),
            ],
          ),
          if (equipped)
            Text(RewardText.using)
          else
            OutlinedButton(
              onPressed: busy || (!owned && rewards.coins < item.cost)
                  ? null
                  : () => onSelect(item),
              child: Text(
                owned ? RewardText.use : RewardText.redeem(item.cost),
              ),
            ),
        ],
      ),
    );
  }
}

IconData worldRewardIcon(WorldReward reward) => switch (reward) {
  WorldReward.camera => Icons.photo_camera_outlined,
  WorldReward.backpack => Icons.backpack_outlined,
  WorldReward.rabbit => Icons.cruelty_free_outlined,
  WorldReward.bird => Icons.flutter_dash,
  WorldReward.flowers => Icons.local_florist_outlined,
  WorldReward.tent => Icons.night_shelter_outlined,
};
