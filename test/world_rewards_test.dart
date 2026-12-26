import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/controller/app_controller.dart';
import 'package:lernraum/infrastructure/checkpoints.dart';
import 'package:lernraum/infrastructure/profile_store.dart';
import 'package:lernraum/model/companion_identity.dart';
import 'package:lernraum/model/learner_profile.dart';
import 'package:lernraum/model/learning_observation.dart';
import 'package:lernraum/model/learning_world.dart';
import 'package:lernraum/model/world_rewards.dart';
import 'package:lernraum/services/observation_writer.dart';
import 'package:lernraum/view/learning_world_scene.dart';

class _NoReport implements ObservationWriter {
  @override
  Future<void> record(
    String profileId,
    LearningObservation observation,
  ) async => fail('World rewards must remain outside the report');
}

const _first = LearnerProfile(id: 'demo-one', name: 'Wolke', grade: 1);
const _second = LearnerProfile(id: 'demo-two', name: 'Stern', grade: 4);

void main() {
  test(
    'Rewards remain available locally and each unit is credited once',
    () async {
      final directory = await Directory.systemTemp.createTemp('world-rewards');
      addTearDown(() => directory.delete(recursive: true));
      AppController appWith(Checkpoints settings) => AppController(
        ProfileStore(directory),
        _NoReport(),
        [_first, _second],
        companionSettings: settings,
      );
      final app = appWith(Checkpoints(directory));
      addTearDown(app.dispose);
      await Future.wait([
        app.creditLearningUnit(_first.id, 'demo-unit'),
        app.creditLearningUnit(_first.id, 'demo-unit'),
      ]);
      expect(app.rewardsFor(_first.id).coins, 1);
      expect(app.rewardsFor(_second.id).coins, 0);

      await app.selectWorldReward(_first.id, WorldReward.rabbit);
      expect(app.rewardsFor(_first.id).owned, isEmpty);
      await app.selectWorldReward(_first.id, WorldReward.camera);
      await app.selectWorldReward(_first.id, WorldReward.camera);
      final settings = Checkpoints(directory);
      await settings.load();
      final restarted = appWith(settings);
      addTearDown(restarted.dispose);
      await restarted.creditLearningUnit(_first.id, 'demo-unit');
      expect(restarted.rewardsFor(_first.id).coins, 0);
      expect(restarted.rewardsFor(_first.id).owned, {WorldReward.camera});
      expect(restarted.rewardsFor(_first.id).equipped, {
        RewardSlot.accessory: WorldReward.camera,
      });

      await restarted.designWorld(
        _first.id,
        interest: null,
        decoration: WorldDecoration.tree,
        quiet: true,
      );
      expect(
        await restarted.creditLearningUnit(_first.id, 'quiet-unit'),
        isFalse,
      );
      expect(restarted.rewardsFor(_first.id).owned, {WorldReward.camera});
      expect(restarted.rewardsFor(_first.id).coins, 0);
    },
  );

  testWidgets('An equipped accessory, pet and decoration appear in the world', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: LearningWorldScene(
            WorldDecoration.tree,
            CompanionAnimal.fox,
            equipped: {
              RewardSlot.accessory: WorldReward.backpack,
              RewardSlot.pet: WorldReward.bird,
              RewardSlot.decoration: WorldReward.flowers,
            },
          ),
        ),
      ),
    );
    for (final item in [
      WorldReward.backpack,
      WorldReward.bird,
      WorldReward.flowers,
    ]) {
      expect(find.byKey(ValueKey(item)), findsOneWidget);
    }
    expect(find.byKey(const ValueKey(WorldReward.camera)), findsNothing);
  });
}
