import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/controller/app_controller.dart';
import 'package:lernraum/infrastructure/checkpoints.dart';
import 'package:lernraum/infrastructure/profile_store.dart';
import 'package:lernraum/infrastructure/transfer.dart';
import 'package:lernraum/model/profile_personalization.dart';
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
  test('Encrypted transfer preserves adventure, purchases and balance without credit identifiers', () async {
    final root = await Directory.systemTemp.createTemp('adventure-transfer');
    addTearDown(() => root.delete(recursive: true));
    final settings = Checkpoints.synthetic(root);
    final app = AppController.synthetic(
      ProfileStore.synthetic(root),
      _NoReport(),
      [_first, _second],
      companionSettings: settings,
    );
    addTearDown(app.dispose);
    await app.finishDino(_first.id, 3);
    for (var n = 0; n < 5; n++) {
      await app.creditLearningUnit(_first.id, 'unit-$n');
    }
    await app.selectWorldReward(_first.id, WorldReward.rabbit);
    final sealed = await Transfer.seal(
      _first,
      [],
      personalization: app.personalizationFor(_first.id),
    );
    final decoded = await Transfer.open(sealed.payload, sealed.code);
    await app.restorePersonalization(_second.id, decoded.personalization!);
    await app.finishDino(_second.id, 3);
    expect(app.dinoFor(_second.id).steps, 1);
    expect(app.dinoFor(_second.id).solved(3), isTrue);
    final rewards = app.rewardsFor(_second.id);
    expect(rewards.coins, 2);
    expect(rewards.owned, {WorldReward.rabbit});
    expect(rewards.equipped[RewardSlot.pet], WorldReward.rabbit);
    expect(rewards.credited, isEmpty);
    expect(app.rewardsFor(_first.id).credited, hasLength(5));
  });

  test('Earlier transfers work and invalid adventure or inventory data is rejected', () {
    expect(ProfilePersonalization.fromTransfer({}).dino, isNull);
    for (final data in [
      {
        'dino': {'steps': 1, 'done': 3},
      },
      {
        'rewards': {'coins': -1, 'owned': [], 'equipped': []},
      },
      {
        'rewards': {
          'coins': 1,
          'owned': [],
          'equipped': ['rabbit'],
        },
      },
    ]) {
      expect(
        () => ProfilePersonalization.fromTransfer(data),
        throwsFormatException,
      );
    }
  });

  test(
    'Rewards remain available locally and each unit is credited once',
    () async {
      final directory = await Directory.systemTemp.createTemp('world-rewards');
      addTearDown(() => directory.delete(recursive: true));
      AppController appWith(Checkpoints settings) => AppController.synthetic(
        ProfileStore.synthetic(directory),
        _NoReport(),
        [_first, _second],
        companionSettings: settings,
      );
      final app = appWith(Checkpoints.synthetic(directory));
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
      final settings = Checkpoints.synthetic(directory);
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
