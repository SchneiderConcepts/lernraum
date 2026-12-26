import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/controller/guardian_controller.dart';
import 'package:lernraum/infrastructure/report_vault.dart';
import 'package:lernraum/model/learning_observation.dart';
import 'package:lernraum/view/guardian_credentials.dart';

const _profile = 'fictional-profile';
const _sample = LearningObservation(
  subject: 'mathematics',
  taskId: 'private-test-task',
  competency: 'private-test-competency',
  correct: true,
  supported: false,
  mode: 'practice',
);
final _denied = throwsA(isA<VaultAccessException>());

void main() {
  credentialFormTests();
  late Directory directory;
  late File credentials;
  late File journal;
  late ReportVault vault;
  late GuardianController guardian;
  late String original;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp(
      'lernraum-recovery-test-',
    );
    credentials = File('${directory.path}/guardian.json');
    journal = File('${directory.path}/observations.jsonl');
    vault = ReportVault(directory);
    guardian = GuardianController(vault);
    original = vault.generateAccessCode();
    await vault.enroll(original);
    await vault.childWriter.record(_profile, _sample);
  });

  tearDown(() async {
    guardian.lock();
    await directory.delete(recursive: true);
  });

  test(
    'A legacy vault without recovery retains its data after a failed reset',
    () async {
      final before = await credentials.readAsBytes();
      final events = await journal.readAsBytes();
      final document = jsonDecode(utf8.decode(before)) as Map;
      expect(document['version'], 1);
      expect(document.containsKey('recovery'), isFalse);
      expect(await guardian.hasRecovery(), isFalse);
      expect(
        () => guardian.prepareCredential(CredentialChange.access),
        _denied,
      );
      expect(
        () => guardian.prepareCredential(CredentialChange.recovery),
        _denied,
      );
      final reset = guardian.prepareCredential(CredentialChange.restore);
      await expectLater(
        guardian.saveCredential(CredentialChange.restore, 'R' * 32, reset),
        _denied,
      );
      expect(await credentials.readAsBytes(), before);
      expect(await journal.readAsBytes(), events);
      await guardian.unlock(original);
      expect(
        (await guardian.readFor(_profile)).single.toJson(),
        _sample.toJson(),
      );
    },
  );

  test(
    'Code rotation requires the current code, relocks and preserves the report',
    () async {
      await guardian.unlock(original);
      final oldKey =
          (jsonDecode(await credentials.readAsString()) as Map)['recipient'];
      final events = await journal.readAsBytes();
      final replacement = guardian.prepareCredential(CredentialChange.access);
      await expectLater(
        guardian.saveCredential(
          CredentialChange.access,
          original,
          'unconfirmed',
        ),
        _denied,
      );
      await expectLater(
        guardian.saveCredential(CredentialChange.access, 'A' * 24, replacement),
        _denied,
      );
      await guardian.saveCredential(
        CredentialChange.access,
        original,
        replacement,
      );
      expect(guardian.isUnlocked, isFalse);
      await expectLater(guardian.unlock(original), _denied);
      await guardian.unlock(replacement);
      expect(
        (await guardian.readFor(_profile)).single.toJson(),
        _sample.toJson(),
      );
      final document = jsonDecode(await credentials.readAsString()) as Map;
      expect(document['recipient'], oldKey);
      expect(await journal.readAsBytes(), events);
      expect(await credentials.readAsString(), isNot(contains(replacement)));
    },
  );

  test('Recovery is independent, persists across code rotation and can be used once', () async {
    await guardian.unlock(original);
    final recovery = guardian.prepareCredential(CredentialChange.recovery);
    await expectLater(
      guardian.saveCredential(CredentialChange.recovery, 'A' * 24, recovery),
      _denied,
    );
    await guardian.saveCredential(
      CredentialChange.recovery,
      original,
      recovery,
    );
    expect(guardian.isUnlocked, isTrue);
    expect(recovery, hasLength(32));
    expect(await credentials.readAsString(), isNot(contains(recovery)));
    final events = await journal.readAsBytes();
    final rotated = guardian.prepareCredential(CredentialChange.access);
    await guardian.saveCredential(CredentialChange.access, original, rotated);

    final restored = GuardianController(ReportVault(directory));
    addTearDown(restored.lock);
    expect(await restored.hasRecovery(), isTrue);
    await expectLater(restored.unlock(recovery), _denied);
    final next = restored.prepareCredential(CredentialChange.restore);
    await expectLater(
      restored.saveCredential(CredentialChange.restore, 'Z' * 32, next),
      _denied,
    );
    expect(await restored.hasRecovery(), isTrue);
    await restored.saveCredential(CredentialChange.restore, recovery, next);
    expect(await restored.hasRecovery(), isFalse);
    expect(restored.isUnlocked, isFalse);
    await expectLater(restored.unlock(rotated), _denied);
    final replay = restored.prepareCredential(CredentialChange.restore);
    await expectLater(
      restored.saveCredential(CredentialChange.restore, recovery, replay),
      _denied,
    );
    expect(await journal.readAsBytes(), events);
    await restored.unlock(next);
    expect(
      (await restored.readFor(_profile)).single.toJson(),
      _sample.toJson(),
    );
    await vault.childWriter.record('second-profile', _sample);
    expect(await restored.readFor('second-profile'), hasLength(1));
  });

  test('Tampering with the recovery wrapper does not replace the access code or report', () async {
    await guardian.unlock(original);
    final recovery = guardian.prepareCredential(CredentialChange.recovery);
    await guardian.saveCredential(
      CredentialChange.recovery,
      original,
      recovery,
    );
    guardian.lock();
    final before = await journal.readAsBytes();
    final document = jsonDecode(await credentials.readAsString()) as Map;
    final wrapper = document['recovery'] as Map;
    final contents = base64Url.decode(wrapper['box'] as String);
    contents[contents.length ~/ 2] ^= 1;
    wrapper['box'] = base64Url.encode(contents);
    await credentials.writeAsString(jsonEncode(document));
    final replacement = guardian.prepareCredential(CredentialChange.restore);
    await expectLater(
      guardian.saveCredential(CredentialChange.restore, recovery, replacement),
      _denied,
    );
    await guardian.unlock(original);
    expect(await guardian.readFor(_profile), hasLength(1));
    expect(await journal.readAsBytes(), before);
  });

  test('Replacing a recovery code revokes the old one', () async {
    await guardian.unlock(original);
    final old = guardian.prepareCredential(CredentialChange.recovery);
    await guardian.saveCredential(CredentialChange.recovery, original, old);
    final replacement = guardian.prepareCredential(CredentialChange.recovery);
    await guardian.saveCredential(
      CredentialChange.recovery,
      original,
      replacement,
    );
    guardian.lock();
    final next = guardian.prepareCredential(CredentialChange.restore);
    await expectLater(
      guardian.saveCredential(CredentialChange.restore, old, next),
      _denied,
    );
    expect(await guardian.hasRecovery(), isTrue);
    await guardian.saveCredential(CredentialChange.restore, replacement, next);
    await guardian.unlock(next);
    expect(await guardian.readFor(_profile), hasLength(1));
  });

  test('Locking an in-flight rotation cancels it and leaves existing credentials intact', () async {
    await guardian.unlock(original);
    final before = await credentials.readAsBytes();
    final replacement = guardian.prepareCredential(CredentialChange.access);
    final changing = guardian.saveCredential(
      CredentialChange.access,
      original,
      replacement,
    );
    final rejected = expectLater(changing, _denied);
    guardian.lock();
    await rejected;
    expect(await credentials.readAsBytes(), before);
    await guardian.unlock(original);
    expect(await guardian.readFor(_profile), hasLength(1));
  });

  test('Concurrent rotations cannot overwrite a successful change using the expired code', () async {
    final other = GuardianController(ReportVault(directory));
    addTearDown(other.lock);
    await guardian.unlock(original);
    await other.unlock(original);
    final first = guardian.prepareCredential(CredentialChange.access);
    final second = other.prepareCredential(CredentialChange.access);
    final left = guardian.saveCredential(
      CredentialChange.access,
      original,
      first,
    );
    final right = other.saveCredential(
      CredentialChange.access,
      original,
      second,
    );
    await Future.wait([left, expectLater(right, _denied)]);
    await expectLater(other.unlock(second), _denied);
    await other.unlock(first);
    expect(await other.readFor(_profile), hasLength(1));
  });
}

// Keep this independent of real filesystem and platform authentication in the
// widget harness. Domain tests above exercise the persisted security decisions.
void credentialFormTests() {
  testWidgets(
    'Replacement is submitted only after confirming the generated code',
    (tester) async {
      final submissions = <(String, String)>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: GuardianCredentialForm(
              change: CredentialChange.restore,
              code: 'new-access-code',
              submit: (current, confirmation) async =>
                  submissions.add((current, confirmation)),
              cancel: () {},
            ),
          ),
        ),
      );
      final fields = find.byType(TextField);
      expect(
        tester
            .widgetList<TextField>(fields)
            .every((field) => field.obscureText),
        isTrue,
      );
      await tester.enterText(fields.first, 'stored-recovery-code');
      await tester.enterText(fields.last, 'does-not-match');
      await tester.tap(find.text(CredentialText.save));
      await tester.pump();
      expect(submissions, isEmpty);
      expect(find.text(CredentialText.confirmDenied), findsOneWidget);
      await tester.enterText(fields.last, 'new-access-code');
      await tester.tap(find.text(CredentialText.save));
      await tester.pump();
      expect(submissions, [('stored-recovery-code', 'new-access-code')]);
      expect(
        tester
            .widgetList<TextField>(fields)
            .every((field) => field.controller!.text.isEmpty),
        isTrue,
      );
    },
  );
}
