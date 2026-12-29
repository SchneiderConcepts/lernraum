import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/controller/guardian_controller.dart';
import 'package:lernraum/infrastructure/report_vault.dart';
import 'package:lernraum/model/learner_profile.dart';
import 'package:lernraum/model/learning_observation.dart';
import 'package:lernraum/model/learning_progress.dart';

const _profile = LearnerProfile(
  id: 'source-private-id',
  name: 'Sternenpfad',
  grade: 3,
);
const _other = LearnerProfile(
  id: 'unrelated-local-profile',
  name: 'Himmelsfalter',
  grade: 2,
);
const _answer = LearningObservation(
  subject: 'mathematics',
  taskId: 'private-test-task',
  competency: 'private-test-competency',
  correct: true,
  supported: false,
  mode: 'practice',
  representation: 'symbolic',
  day: '2026-03-01',
);

void main() {
  late Directory root;
  setUp(
    () async =>
        root = await Directory.systemTemp.createTemp('lernraum-sol-transfer-'),
  );
  tearDown(() async => root.delete(recursive: true));

  Future<(ReportVault, GuardianController, String)> enrolled(
    String label,
  ) async {
    final directory = await root.createTemp(label);
    final vault = ReportVault(directory);
    final controller = GuardianController(vault, approve: (_) async => true);
    addTearDown(controller.lock);
    final code = await controller.beginEnrollment('Test approval');
    await controller.enroll(code);
    await controller.unlock(code);
    return (vault, controller, code);
  }

  test(
    'First guardian setup stops when system approval is denied or cancelled',
    () async {
      final vault = ReportVault(root);
      final rejection = GuardianController(vault, approve: (_) async => false);
      await expectLater(
        rejection.beginEnrollment('Test'),
        throwsA(isA<VaultAccessException>()),
      );
      expect(await rejection.isEnrolled(), isFalse);

      final prompt = Completer<bool>();
      final entered = Completer<void>();
      final cancelled = GuardianController(
        vault,
        approve: (_) {
          entered.complete();
          return prompt.future;
        },
      );
      final pending = cancelled.beginEnrollment('Test');
      final denied = expectLater(pending, throwsA(isA<VaultAccessException>()));
      await entered.future;
      cancelled.lock();
      prompt.complete(true);
      await denied;
      expect(await cancelled.isEnrolled(), isFalse);
    },
  );

  test(
    'Encrypted export and import move only the selected profile and its report',
    () async {
      final (sourceVault, source, sourceCode) = await enrolled('source');
      final (targetVault, target, targetCode) = await enrolled('target');
      await sourceVault.childWriter.record(_profile.id, _answer);
      await sourceVault.childWriter.record(_other.id, _answer);
      await targetVault.childWriter.record(_other.id, _answer);
      final sealed = await source.exportProfile(_profile);
      final secondExport = await source.exportProfile(_profile);
      expect(sealed.code, isNot(sourceCode));
      expect(sealed.code, isNot(secondExport.code));
      expect(sealed.payload, isNot(secondExport.payload));
      expect(sealed.payload, isNot(contains(_profile.name)));
      expect(sealed.payload, isNot(contains(_answer.taskId)));
      expect(sealed.payload, isNot(contains(sealed.code)));

      var creations = 0;
      Future<void> create(
        String name,
        int grade,
        Future<void> Function(String) writeReport,
      ) async {
        expect((name, grade), (_profile.name, _profile.grade));
        await writeReport('new-destination-id');
        creations++;
      }

      await expectLater(
        target.importProfile(sealed.payload, secondExport.code, create),
        throwsA(
          anyOf(
            isA<SecretBoxAuthenticationError>(),
            isA<VaultAccessException>(),
          ),
        ),
      );
      final changed = base64Url.decode(sealed.payload);
      changed[changed.length ~/ 2] ^= 1;
      await expectLater(
        target.importProfile(base64Url.encode(changed), sealed.code, create),
        throwsA(
          anyOf(
            isA<SecretBoxAuthenticationError>(),
            isA<VaultAccessException>(),
          ),
        ),
      );
      expect(creations, 0);
      var seeded = false;
      await target.importProfile(
        sealed.payload,
        sealed.code,
        create,
        onHistory: (id, history) {
          expect(creations, 1);
          expect(id, 'new-destination-id');
          expect(history.single.toJson(), _answer.toJson());
          seeded = true;
        },
      );
      expect(seeded, isTrue);
      expect(creations, 1);
      target.lock();
      expect(
        () => target.readFor('new-destination-id'),
        throwsA(isA<VaultAccessException>()),
      );
      await target.unlock(targetCode);
      expect(
        (await target.readFor('new-destination-id')).single.toJson(),
        _answer.toJson(),
      );
      expect(await target.readFor(_profile.id), isEmpty);
      expect(await target.readFor(_other.id), hasLength(1));
      expect(await source.readFor(_profile.id), hasLength(1));
      expect(await source.readFor(_other.id), hasLength(1));
      await target.deleteReport('new-destination-id');
      expect(await target.readFor('new-destination-id'), isEmpty);
      expect(await target.readFor(_other.id), hasLength(1));
    },
  );

  test('Help use is tied to the same task and attempt independently of correctness', () {
    LearningObservation event(
      String type,
      String attempt, {
      String task = 'a',
    }) => LearningObservation(
      subject: 'german',
      taskId: task,
      competency: 'test',
      correct: false,
      supported: true,
      mode: 'practice',
      event: type,
      helpKind: type == 'help' ? 'hint' : null,
      attemptId: attempt,
    );
    final history = [
      event('help', 'one'),
      event('answer', 'one', task: 'b'),
      event('answer', 'two'),
    ];
    expect(helpUse(history, 'hint'), HelpUse.opened);
    expect(
      helpUse([...history, event('answer', 'one')], 'hint'),
      HelpUse.answered,
    );
    expect(
      helpUse([
        ...history,
        event('answer', 'one'),
        event('help', 'three'),
      ], 'hint'),
      HelpUse.opened,
    );
    expect(helpUse(history, 'visual'), HelpUse.none);
  });
}
