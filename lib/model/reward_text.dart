import 'learning_recap.dart';
import 'messages.dart';
import 'world_rewards.dart';

abstract final class RewardText {
  static String get recap => Messages.text('Reward_recap');
  static String get completed => Messages.text('Reward_completed');
  static String get roundFinished => Messages.text('Reward_roundFinished');
  static String get coinEarned => Messages.text('Reward_coinEarned');
  static String get saveFailed => Messages.text('Reward_saveFailed');
  static String get retry => Messages.text('Reward_retry');
  static String get collection => Messages.text('Reward_collection');
  static String get use => Messages.text('Reward_use');
  static String get using => Messages.text('Reward_using');
  static String label(WorldReward item) => Messages.text('Reward_${item.name}');
  static String effort(LearningEffort effort) =>
      Messages.text('Reward_${effort.name}');
  static String balance(int count) => count == 1
      ? Messages.text('Reward_oneCoin')
      : Messages.text('Reward_balance', values: {'count': count});
  static String redeem(int cost) => cost == 1
      ? Messages.text('Reward_redeemOne')
      : Messages.text('Reward_redeem', values: {'cost': cost});
}
