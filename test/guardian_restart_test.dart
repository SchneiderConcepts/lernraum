import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/model/app_text.dart';
import 'package:lernraum/model/learning_progress.dart';
import 'package:lernraum/view/guardian_credentials.dart';
import 'package:lernraum/view/guardian_page.dart';
import 'package:lernraum/view/overview_text.dart';
import 'package:lernraum/view/profile_maintenance.dart';
import 'package:lernraum/controller/guardian_controller.dart';
import 'package:lernraum/infrastructure/profile_store.dart';
import 'package:lernraum/infrastructure/report_vault.dart';
import 'package:lernraum/infrastructure/vault_cryptography.dart';
import 'package:lernraum/model/learning_observation.dart';

const prior = LearningObservation(
  subject: 'german',
  taskId: 'earlier',
  competency: 'fixture',
  correct: true,
  supported: false,
  mode: 'practice',
);
const newer = LearningObservation(
  subject: 'german',
  taskId: 'later',
  competency: 'fixture',
  correct: true,
  supported: false,
  mode: 'practice',
);
final denied = throwsA(isA<VaultAccessException>());

void main() {
  late Directory root, reports;
  late ReportVault vault;
  late File credentials, oldJournal, profiles;
  late String original, profileId;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('guardian-restart');
    reports = Directory('${root.path}/report');
    vault = ReportVault(reports);
    credentials = File('${reports.path}/guardian.json');
    oldJournal = File('${reports.path}/observations.jsonl');
    profiles = File('${root.path}/profiles.json');
    final store = ProfileStore.synthetic(root);
    final profile = store.create('Wolke', 2);
    profileId = profile.id;
    await store.save([profile]);
    original = vault.generateAccessCode();
    await vault.enroll(original);
    await vault.childWriter.record(profileId, prior);
  });
  tearDown(() => root.delete(recursive: true));

  test(
    'Archives require an active session and the corresponding older credential',
    () async {
      final guardian = GuardianController(vault, approve: (_) async => true);
      addTearDown(guardian.lock);
      await guardian.unlock(original);
      final recovery = guardian.prepareCredential(CredentialChange.recovery);
      await guardian.saveCredential(
        CredentialChange.recovery,
        original,
        recovery,
      );
      await vault.childWriter.record('second', newer);
      final before = await oldJournal.readAsBytes();
      guardian.lock();
      final next = await guardian.beginNewReport('Test');
      await guardian.saveNewReport(next);
      await guardian.unlock(next);
      await vault.childWriter.record(profileId, newer);
      final id = (await guardian.archives()).keys.single;
      Future<List<LearningObservation>> read(
        String code, {
        bool restore = false,
      }) => guardian.readArchive(id, profileId, code, recovery: restore);
      await expectLater(read(next), denied);
      expect((await read(original)).single.taskId, prior.taskId);
      expect((await read(recovery, restore: true)).single.taskId, prior.taskId);
      expect((await guardian.readFor(profileId)).single.taskId, newer.taskId);
      expect(await oldJournal.readAsBytes(), before);
      final pending = read(original);
      guardian.lock();
      await expectLater(pending, denied);
      await expectLater(read(original), denied);
      final third = await guardian.beginNewReport('Test');
      await guardian.saveNewReport(third);
      await guardian.unlock(third);
      expect(await guardian.archives(), hasLength(2));
      expect((await read(original)).single.taskId, prior.taskId);
      expect(await guardian.readFor(profileId), isEmpty);
    },
  );

  testWidgets(
    'Archived observations stay separate from the current profile report',
    (tester) async {
      final guardian = GuardianController(vault, approve: (_) async => true);
      final list = await tester.runAsync(() async {
        final code = await guardian.beginNewReport('Check');
        await guardian.saveNewReport(code);
        await guardian.unlock(code);
        return ProfileStore.synthetic(root).read();
      });
      Future<void> waitFor(String label) async {
        for (var i = 0; i < 120 && find.text(label).evaluate().isEmpty; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 25)),
          );
          await tester.pump(const Duration(milliseconds: 25));
        }
        expect(find.text(label), findsOneWidget);
      }

      await tester.pumpWidget(
        MaterialApp(
          home: GuardianPage(
            controller: guardian,
            profiles: list!,
            competencies: const {'fixture': 'Archivprobe'},
            labels: const {},
            rules: const ProgressRules(),
            create: (_, _, _) async {},
            onEnrolled: () {},
            onHistory: (_, _) => fail('Archive seeded practice'),
          ),
        ),
      );
      await waitFor(OverviewText.archive);
      await tester.tap(find.text(OverviewText.archive));
      await tester.pumpAndSettle();
      expect(find.byType(ProfileMaintenance), findsNothing);
      await tester.enterText(
        find.byWidgetPredicate((w) => w is TextField && w.obscureText),
        original,
      );
      await tester.ensureVisible(find.text(AppText.unlock));
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await tester.tap(find.text(AppText.unlock));
      });
      await waitFor('Archivprobe');
      expect(find.text(AppText.noObservations), findsNothing);
      await tester.ensureVisible(find.text(OverviewText.back));
      await tester.pumpAndSettle();
      await tester.tap(find.text(OverviewText.back));
      await tester.pumpAndSettle();
      expect(find.text('Archivprobe'), findsNothing);
      expect(find.text(AppText.noObservations), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );

  test('Restart keeps original profiles, ciphertext and keys; later activity is separate', () async {
    final oldProfiles = await profiles.readAsBytes();
    final oldEvents = await oldJournal.readAsBytes();
    final oldEnrollment = jsonDecode(await credentials.readAsString());
    final writeBeforeRestart = vault.childWriter;
    final staleSession = await ReportVault(reports).unlock(original);
    final guardian = GuardianController(vault, approve: (_) async => true);
    addTearDown(guardian.lock);
    expect(await guardian.hasRecovery(), isFalse);
    final newCode = await guardian.beginNewReport('Device check');
    await expectLater(guardian.saveNewReport('wrong confirmation'), denied);
    expect(jsonDecode(await credentials.readAsString()), oldEnrollment);
    await guardian.saveNewReport(newCode);
    expect(guardian.isUnlocked, isFalse);
    final reopened = ReportVault(reports);
    await expectLater(reopened.unlock(original), denied);
    final session = await reopened.unlock(newCode);
    expect(await session.readFor(profileId), isEmpty);
    await writeBeforeRestart.record(profileId, newer);
    expect((await session.readFor(profileId)).single.taskId, newer.taskId);
    await expectLater(staleSession.readFor(profileId), denied);
    await expectLater(staleSession.replace(profileId, []), denied);
    staleSession.close();
    expect(await profiles.readAsBytes(), oldProfiles);
    expect(await oldJournal.readAsBytes(), oldEvents);
    final archive = reports.listSync().whereType<File>().singleWhere(
      (file) => file.uri.pathSegments.last.startsWith('archive-before-'),
    );
    final snapshot =
        jsonDecode(await archive.readAsString()) as Map<String, dynamic>;
    expect(snapshot['journal'], 'observations.jsonl');
    expect(snapshot['enrollment'], oldEnrollment);
    final active = jsonDecode(await credentials.readAsString()) as Map;
    expect(active['version'], 2);
    expect(active['recipient'], isNot(oldEnrollment['recipient']));
    final key = await VaultCryptography().openRecipient(
      original,
      snapshot['enrollment'] as Map<String, dynamic>,
    );
    final archivedEvent = await VaultCryptography().open(
      jsonDecode(await oldJournal.readAsString()),
      key,
    );
    key.destroy();
    expect(archivedEvent['event']['taskId'], prior.taskId);
    session.close();
  });

  test(
    'Denied or cancelled device verification leaves the active report intact',
    () async {
      final before = await credentials.readAsBytes();
      final events = await oldJournal.readAsBytes();
      final rejected = GuardianController(vault, approve: (_) async => false);
      await expectLater(rejected.beginNewReport('Device check'), denied);
      final prompted = Completer<void>();
      final decision = Completer<bool>();
      final cancelled = GuardianController(
        vault,
        approve: (_) {
          prompted.complete();
          return decision.future;
        },
      );
      final request = cancelled.beginNewReport('Device check');
      final assertion = expectLater(request, denied);
      await prompted.future;
      cancelled.lock();
      decision.complete(true);
      await assertion;
      expect(await credentials.readAsBytes(), before);
      expect(await oldJournal.readAsBytes(), events);
      expect(
        reports.listSync().where(
          (file) => file.path.contains('archive-before'),
        ),
        isEmpty,
      );
    },
  );

  test('A later restart preserves both previous generations and rejects stale approval', () async {
    final one = GuardianController(vault, approve: (_) async => true);
    final two = GuardianController(
      ReportVault(reports),
      approve: (_) async => true,
    );
    final first = await one.beginNewReport('Device check');
    final stale = await two.beginNewReport('Device check');
    await one.saveNewReport(first);
    await expectLater(two.saveNewReport(stale), denied);
    await vault.childWriter.record(profileId, newer);
    final next = await two.beginNewReport('Device check');
    await two.saveNewReport(next);
    final archives = reports.listSync().whereType<File>().where(
      (file) => file.uri.pathSegments.last.startsWith('archive-before-'),
    );
    expect(archives, hasLength(2));
    for (final archive in archives) {
      final snapshot = jsonDecode(await archive.readAsString());
      expect(
        await File('${reports.path}/${snapshot['journal']}').exists(),
        isTrue,
      );
    }
    await two.unlock(next);
    expect(await two.readFor(profileId), isEmpty);
    two.lock();
  });
  testWidgets('Locked page offers and completes a device-approved restart', (
    tester,
  ) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    var approved = 0;
    var refreshed = false;
    final guardian = GuardianController(
      vault,
      approve: (_) async {
        approved++;
        return true;
      },
    );
    final profiles = await tester.runAsync(
      () => ProfileStore.synthetic(root).read(),
    );
    Future<void> waitFor(String label) async {
      for (var i = 0; i < 80 && find.text(label).evaluate().isEmpty; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 25)),
        );
        await tester.pump(const Duration(milliseconds: 30));
      }
      expect(find.text(label), findsOneWidget);
    }

    await tester.pumpWidget(
      MaterialApp(
        home: GuardianPage(
          controller: guardian,
          profiles: profiles!,
          competencies: const {},
          labels: const {},
          rules: const ProgressRules(),
          create: (_, _, _) async {},
          onEnrolled: () => refreshed = true,
          onHistory: (id, items) {
            expect(id, profileId);
            expect(items, isEmpty);
          },
        ),
      ),
    );
    await waitFor(CredentialText.restart);
    await tester.tap(find.text(CredentialText.restart));
    await tester.pumpAndSettle();
    expect(find.text(CredentialText.restartExplain), findsOneWidget);
    await tester.tap(find.text('Weiter zur Gerätebestätigung'));
    await waitFor(AppText.keepCode);
    await tester.pumpAndSettle();
    expect(approved, 1);
    final code = tester
        .widgetList<Text>(find.byType(Text))
        .map((item) => item.data)
        .whereType<String>()
        .singleWhere((value) => RegExp(r'^[A-Za-z0-9_-]{24}$').hasMatch(value));
    final messenger = tester.binding.defaultBinaryMessenger;
    String? copied;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        copied = (call.arguments as Map)['text'] as String;
      }
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
    expect(
      find.descendant(
        of: find.byType(SelectionArea),
        matching: find.text(code),
      ),
      findsOneWidget,
    );
    expect(copied, isNull);
    await tester.tap(find.text(CredentialText.copy));
    await tester.pumpAndSettle();
    expect(copied, code);
    expect(find.text(CredentialText.copied), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), copied!);
    await tester.ensureVisible(find.text(CredentialText.restartConfirm));
    await tester.tap(find.text(CredentialText.restartConfirm));
    await waitFor(CredentialText.restartSaved);
    expect(refreshed, isTrue);
    await waitFor(AppText.unlock);
    await tester.pumpWidget(const SizedBox());
  });
}
