import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/controller/app_controller.dart';
import 'package:lernraum/infrastructure/checkpoints.dart';
import 'package:lernraum/infrastructure/profile_store.dart';
import 'package:lernraum/infrastructure/transfer.dart';
import 'package:lernraum/model/companion_identity.dart';
import 'package:lernraum/model/learner_profile.dart';
import 'package:lernraum/model/learning_observation.dart';
import 'package:lernraum/model/learning_world.dart';
import 'package:lernraum/model/profile_personalization.dart';
import 'package:lernraum/services/observation_writer.dart';

class _LocalOnly implements ObservationWriter {
  @override
  Future<void> record(String id, LearningObservation event) async =>
      fail('Personalisation must remain outside the learning report');
}

const _first = LearnerProfile(id: 'first', name: 'Fanni', grade: 4);
const _second = LearnerProfile(id: 'second', name: 'Niki', grade: 1);

void main() {
  test(
    'Discovery flags reward effort across retries without storing answers',
    () {
      final session = DiscoverySession();
      LearningObservation answer({
        String attempt = 'one',
        bool correct = false,
        String event = 'answer',
        String view = 'boxes',
        bool transfer = false,
        bool supported = false,
        String mode = 'practice',
      }) => LearningObservation(
        subject: 'math',
        taskId: 'task',
        competency: 'number',
        attemptId: attempt,
        correct: correct,
        mode: mode,
        representation: view,
        event: event,
        transfer: transfer,
        supported: supported,
      );
      expect(session.observe(answer()), isEmpty);
      expect(session.observe(answer(event: 'skip')), isEmpty);
      expect(session.observe(answer(event: 'pause')), isEmpty);
      expect(session.observe(answer(attempt: 'two')), isEmpty);
      expect(session.observe(answer()), {Discovery.persistence});
      expect(session.observe(answer(correct: true, supported: true)), {
        Discovery.persistence,
      });
      expect(
        session.observe(
          answer(correct: true, mode: 'exploration', view: 'line'),
        ),
        isEmpty,
      );
      expect(session.observe(answer(correct: true, transfer: true)), {
        Discovery.independent,
      });
      final flags = session.observe(
        answer(correct: true, mode: 'assessment', transfer: true, view: 'line'),
      );
      expect(flags, {
        Discovery.independent,
        Discovery.representation,
        Discovery.transfer,
      });
      final data = LearningWorld(discoveries: flags).toMap();
      expect(
        data.keys,
        unorderedEquals(['interest', 'decoration', 'quiet', 'discoveries']),
      );
      expect(LearningWorld.fromMap(data).discoveries, flags);
    },
  );

  test(
    'Learning world persists locally by profile without attempt history',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'learning-world-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final settings = Checkpoints.synthetic(directory);
      final app = AppController.synthetic(
        ProfileStore.synthetic(directory),
        _LocalOnly(),
        [_first, _second],
        companionSettings: settings,
      );
      await Future.wait([
        app.designWorld(
          _first.id,
          interest: 'music',
          decoration: WorldDecoration.lantern,
          quiet: true,
        ),
        app.rememberDiscovery(_first.id, Discovery.strategy),
        app.rememberDiscovery(_first.id, Discovery.strategy),
        app.rememberDiscovery(_second.id, Discovery.reading),
      ]);

      final reopened = Checkpoints.synthetic(directory);
      await reopened.load();
      final restored = AppController.synthetic(
        ProfileStore.synthetic(directory),
        _LocalOnly(),
        [_first, _second],
        companionSettings: reopened,
      );
      expect(restored.worldFor(_first.id).toMap(), {
        'decoration': 'lantern',
        'interest': 'music',
        'quiet': true,
        'discoveries': ['strategy'],
      });
      expect(restored.worldFor(_second.id).discoveries, {Discovery.reading});
      expect(restored.worldFor(_second.id).quiet, isFalse);
    },
  );

  test(
    'Versioned profile transfers validate and preserve personalization',
    () async {
      const personalization = ProfilePersonalization(
        companion: CompanionIdentity(
          CompanionAnimal.owl,
          CompanionName.pupsgesicht,
        ),
        world: LearningWorld(
          interest: 'art',
          decoration: WorldDecoration.kite,
          quiet: true,
          discoveries: {Discovery.maths, Discovery.strategy},
        ),
      );
      final sealed = await Transfer.seal(
        _first,
        [],
        personalization: personalization,
      );
      final opened = await Transfer.open(sealed.payload, sealed.code);
      expect(opened.personalization?.toMap(), personalization.toMap());
      expect(opened.history, isEmpty);

      final legacy = await Transfer.seal(_first, []);
      expect(
        (await Transfer.open(legacy.payload, legacy.code)).personalization,
        isNull,
      );

      final invalid = await Transfer.seal(
        _first,
        [],
        personalization: const ProfilePersonalization(
          world: LearningWorld(interest: 'unknown'),
        ),
      );
      await expectLater(
        Transfer.open(invalid.payload, invalid.code),
        throwsFormatException,
      );
      expect(
        () => ProfilePersonalization.fromTransfer({
          'world': {
            ...personalization.world!.toMap(),
            'discoveries': ['unknown'],
          },
        }),
        throwsFormatException,
      );
    },
  );
}
