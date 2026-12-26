import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/infrastructure/report_vault.dart';
import 'package:lernraum/model/learning_observation.dart';

const sample = LearningObservation(
  subject: 'mathematics',
  taskId: 'private-test-number-task',
  competency: 'private-test-number-competency',
  correct: true,
  supported: false,
  mode: 'practice',
);

const secondSample = LearningObservation(
  subject: 'german',
  taskId: 'private-test-word-task',
  competency: 'private-test-word-competency',
  correct: false,
  supported: true,
  mode: 'assessment',
);

void main() {
  late Directory directory;
  late ReportVault vault;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('lernraum-vault-test-');
    vault = ReportVault(directory);
  });

  tearDown(() async {
    await directory.delete(recursive: true);
  });

  test('the unenrolled child recorder does not create report data', () async {
    expect(await vault.isEnrolled(), isFalse);
    await vault.childWriter.record('test-profile-one', sample);
    expect(await File('${directory.path}/guardian.json').exists(), isFalse);
    expect(
      await File('${directory.path}/observations.jsonl').exists(),
      isFalse,
    );
  });

  test(
    'the child recorder exposes no adult unlock or read capability',
    () async {
      final code = vault.generateAccessCode();
      await vault.enroll(code);
      final dynamic writer = vault.childWriter;

      expect(() => writer.unlock(code), throwsA(isA<NoSuchMethodError>()));
      expect(
        () => writer.readFor('test-profile-one'),
        throwsA(isA<NoSuchMethodError>()),
      );
      await vault.childWriter.record('test-profile-one', sample);

      final wrongCode = vault.generateAccessCode();
      expect(wrongCode, isNot(code));
      final reopened = ReportVault(directory);
      expect(await reopened.isEnrolled(), isTrue);
      await expectLater(
        reopened.unlock(wrongCode),
        throwsA(isA<VaultAccessException>()),
      );
      final guardian = await reopened.unlock(code);
      expect(
        (await guardian.readFor('test-profile-one')).single.toJson(),
        sample.toJson(),
      );
      guardian.close();
      await expectLater(
        guardian.readFor('test-profile-one'),
        throwsA(isA<VaultAccessException>()),
      );
    },
  );

  test('enrollment cannot replace the original adult access code', () async {
    final code = vault.generateAccessCode();
    await vault.enroll(code);
    final replacement = vault.generateAccessCode();
    expect(replacement, isNot(code));
    await expectLater(
      vault.enroll(replacement),
      throwsA(isA<VaultAccessException>()),
    );
    await expectLater(
      vault.unlock(replacement),
      throwsA(isA<VaultAccessException>()),
    );
    final guardian = await vault.unlock(code);
    addTearDown(guardian.close);
    expect(await guardian.readFor('test-profile-one'), isEmpty);
  });

  test(
    'encrypted observations retain separate profiles after reopening',
    () async {
      final code = vault.generateAccessCode();
      await vault.enroll(code);
      await vault.childWriter.record('test-profile-one', sample);
      await vault.childWriter.record('test-profile-two', secondSample);
      await vault.childWriter.record('test-profile-one', sample);

      final lines = await File('${directory.path}/observations.jsonl')
          .readAsLines();
      expect(lines, hasLength(3));
      expect(lines.first, isNot(lines.last));
      for (final sensitive in [
        sample.subject,
        sample.taskId,
        sample.competency,
        secondSample.subject,
        secondSample.taskId,
        secondSample.competency,
        'test-profile-one',
        'test-profile-two',
      ]) {
        expect(lines.join('\n'), isNot(contains(sensitive)));
      }
      final enrollment = await File('${directory.path}/guardian.json')
          .readAsString();
      expect(enrollment, isNot(contains(code)));
      expect(
        enrollment,
        isNot(contains(code.replaceAll(RegExp(r'[^A-Za-z0-9]'), ''))),
      );

      final guardian = await ReportVault(directory).unlock(code);
      addTearDown(guardian.close);
      final first = await guardian.readFor('test-profile-one');
      final second = await guardian.readFor('test-profile-two');
      expect(first.map((entry) => entry.toJson()), [
        sample.toJson(),
        sample.toJson(),
      ]);
      expect(second.single.toJson(), secondSample.toJson());
      expect(await guardian.readFor('test-profile-empty'), isEmpty);
    },
  );

  test('a valid-format ciphertext modification is rejected', () async {
    final code = vault.generateAccessCode();
    await vault.enroll(code);
    await vault.childWriter.record('test-profile-one', sample);

    final log = File('${directory.path}/observations.jsonl');
    final record =
        jsonDecode((await log.readAsLines()).single) as Map<String, dynamic>;
    final cipher = base64Url.decode(record['box'] as String);
    cipher[cipher.length ~/ 2] ^= 1;
    record['box'] = base64Url.encode(cipher);
    await log.writeAsString('${jsonEncode(record)}\n');

    final guardian = await ReportVault(directory).unlock(code);
    addTearDown(guardian.close);
    await expectLater(
      guardian.readFor('test-profile-one'),
      throwsA(anyOf(isA<VaultAccessException>(), isA<FormatException>())),
    );
  });
}
