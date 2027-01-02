import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/controller/app_controller.dart';
import 'package:lernraum/controller/guardian_controller.dart';
import 'package:lernraum/infrastructure/checkpoints.dart';
import 'package:lernraum/infrastructure/profile_store.dart';
import 'package:lernraum/infrastructure/report_vault.dart';
import 'package:lernraum/model/app_text.dart';
import 'package:lernraum/model/companion_identity.dart';
import 'package:lernraum/model/learner_profile.dart';
import 'package:lernraum/model/learning_observation.dart';
import 'package:lernraum/view/guardian_page.dart';
import 'package:lernraum/view/profile_maintenance.dart';

const _first = LearnerProfile(id: 'demo', name: 'Stern', grade: 1);
const _other = LearnerProfile(id: 'demo-other', name: 'Stern', grade: 1);
const _companion = CompanionIdentity(CompanionAnimal.owl, CompanionName.knopf);
const _answer = LearningObservation(
  subject: 'mathematics',
  taskId: 'test-task',
  competency: 'test',
  correct: true,
  supported: false,
  mode: 'practice',
  representation: 'symbolic',
);

void main() {
  late Directory root, draftDirectory;
  late Checkpoints drafts, settings;
  late ProfileStore store;
  late AppController app;
  late GuardianController guardian;
  late String code;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('profile-removal');
    draftDirectory = Directory.fromUri(root.uri.resolve('drafts/'));
    drafts = Checkpoints.synthetic(draftDirectory);
    settings = Checkpoints.synthetic(
      Directory.fromUri(root.uri.resolve('settings/')),
    );
    store = ProfileStore.synthetic(root);
    await store.save([_first, _other]);
    final vault = ReportVault(Directory.fromUri(root.uri.resolve('reports/')));
    guardian = GuardianController(vault, approve: (_) async => true);
    code = await guardian.beginEnrollment('Test');
    await guardian.enroll(code);
    app = AppController.synthetic(
      store,
      vault.childWriter,
      [_first, _other],
      checkpoints: drafts,
      companionSettings: settings,
    );
  });

  tearDown(() async {
    guardian.lock();
    app.dispose();
    await root.delete(recursive: true);
  });

  test(
    'Only guardians can move a learner between grades without mixing drafts',
    () async {
      Future<void> change(int grade) =>
          guardian.changeGrade(_first.id, grade, app.changeGrade);
      await expectLater(change(2), throwsA(isA<VaultAccessException>()));
      await guardian.unlock(code);
      await expectLater(change(5), throwsRangeError);
      await drafts.save(_first.id, 'math', {'answer': 3});
      await app.saveCompanion(_first.id, _companion);
      await app.saveObservation(_first.id, _answer);
      await change(4);
      final saved = await store.read();
      expect(saved.first.grade, 4);
      expect(saved.last.toJson(), _other.toJson());
      expect(app.selected, app.profiles.first);
      expect(app.selected!.grade, 4);
      expect(drafts.read(_first.id, saved.first.draftArea('math')), isNull);
      await drafts.save(_first.id, saved.first.draftArea('math'), {
        'answer': 8,
      });
      await change(1);
      expect(
        drafts.read(_first.id, (await store.read()).first.draftArea('math')),
        {'answer': 3},
      );
      expect(await guardian.readFor(_first.id), hasLength(1));
      expect(app.companionFor(_first.id), isNotNull);
      app.select(_other);
      await change(4);
      expect(app.selected, _other);
      expect(drafts.read(_first.id, app.profiles.first.draftArea('math')), {
        'answer': 8,
      });
    },
  );

  testWidgets('Guardian saves a grade from the profile selector', (
    tester,
  ) async {
    await tester.runAsync(() => guardian.unlock(code));
    Future<void>? pending;
    await tester.pumpWidget(
      MaterialApp(
        home: GuardianPage(
          controller: guardian,
          profiles: app.profiles,
          rules: app.rules,
          competencies: const {},
          labels: const {},
          onEnrolled: () {},
          onHistory: (_, _) {},
          create: app.createProfile,
          changeGrade: (id, grade) {
            final write = guardian.changeGrade(id, grade, app.changeGrade);
            pending = write;
            return write.then((_) => app.profiles);
          },
        ),
      ),
    );
    await tester.tap(find.byType(DropdownMenu<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppText.gradeNumber(2)).last);
    await tester.pumpAndSettle();
    expect(app.selected!.grade, 1);
    await tester.runAsync(() async {
      await tester.tap(find.text(AppText.save));
      await pending!;
    });
    await tester.pumpAndSettle();
    expect(app.selected!.grade, 2);
    expect(find.text(AppText.profileLabel(_first.name, 2, null)), findsWidgets);
  });

  test('Removing requires an unlocked session and affects only the selected profile', () async {
    for (final profile in [_first, _other]) {
      await drafts.save(profile.id, 'math', {'answer': 3});
      await drafts.save(profile.id, 'reading', {'answer': 'demo'});
      await app.saveCompanion(profile.id, _companion);
      await app.saveObservation(profile.id, _answer);
    }
    await settings.save('app', 'appearance', {'theme': 'dark'});
    await expectLater(
      guardian.deleteProfile(_first.id, app.removeProfile),
      throwsA(isA<VaultAccessException>()),
    );
    expect(app.selected, _first);
    expect(app.profiles, [_first, _other]);

    await guardian.unlock(code);
    await guardian.deleteReport(_first.id);
    expect(app.profiles, [_first, _other]);
    expect(drafts.read(_first.id, 'math'), isNotNull);
    expect(app.companionFor(_first.id), isNotNull);

    // A write started before deletion must finish before the report is cleaned.
    final pending = app.saveObservation(_first.id, _answer);
    await guardian.deleteProfile(_first.id, app.removeProfile);
    await pending;
    await app.saveObservation(_first.id, _answer);
    expect(await guardian.readFor(_first.id), isEmpty);
    expect(await guardian.readFor(_other.id), hasLength(1));
    expect((await store.read()).map((profile) => profile.id), [_other.id]);
    expect(app.profiles, [_other]);
    expect(app.selected, isNull);
    expect(app.companionFor(_first.id), isNull);

    final restoredDrafts = Checkpoints.synthetic(draftDirectory);
    final restoredSettings = Checkpoints.synthetic(
      Directory.fromUri(root.uri.resolve('settings/')),
    );
    await restoredDrafts.load();
    await restoredSettings.load();
    expect(restoredDrafts.read(_first.id, 'math'), isNull);
    expect(restoredDrafts.read(_first.id, 'reading'), isNull);
    expect(restoredDrafts.read(_other.id, 'math'), isNotNull);
    expect(restoredSettings.read(_first.id, 'companion'), isNull);
    expect(restoredSettings.read(_other.id, 'companion'), _companion.toMap());
    expect(restoredSettings.read('app', 'appearance'), {'theme': 'dark'});

    await guardian.deleteProfile(_other.id, app.removeProfile);
    expect(app.profiles, isEmpty);
    expect(app.selected, isNull);
  });

  test('A failed cleanup keeps a profile available for retry', () async {
    await guardian.unlock(code);
    final obstruction = File.fromUri(root.uri.resolve('drafts'));
    await obstruction.writeAsString('test');
    await expectLater(
      guardian.deleteProfile(_first.id, app.removeProfile),
      throwsA(isA<FileSystemException>()),
    );
    expect(app.selected, _first);
    expect((await store.read()).map((profile) => profile.id), [
      _first.id,
      _other.id,
    ]);

    await obstruction.delete();
    await guardian.deleteProfile(_first.id, app.removeProfile);
    expect((await store.read()).map((profile) => profile.id), [_other.id]);
    expect(app.selected, isNull);
  });

  testWidgets(
    'Deletion confirms the selected duplicate and leaves learner access unset',
    (tester) async {
      await tester.runAsync(() => guardian.unlock(code));
      Future<void>? pendingDeletion;
      await tester.pumpWidget(
        MaterialApp(
          home: GuardianPage(
            controller: guardian,
            profiles: app.profiles,
            rules: app.rules,
            competencies: const {},
            labels: const {},
            onEnrolled: () {},
            onHistory: (_, _) {},
            create: app.createProfile,
            deleteProfile: (id) {
              final deletion = guardian.deleteProfile(id, app.removeProfile);
              pendingDeletion = deletion;
              return deletion.then((_) => app.profiles);
            },
          ),
        ),
      );

      final menu = find.byType(DropdownMenu<LearnerProfile>);
      final input = find.descendant(of: menu, matching: find.byType(TextField));
      final selectedLabel = AppText.profileLabel(_first.name, _first.grade, 1);
      String? selection() => tester.widget<TextField>(input).controller?.text;
      expect(selection(), selectedLabel);
      expect(
        tester
            .widget<DropdownMenu<LearnerProfile>>(menu)
            .dropdownMenuEntries
            .last
            .label,
        AppText.profileLabel(_other.name, _other.grade, 2),
      );

      final maintenance = find.text(MaintenanceText.title);
      await tester.scrollUntilVisible(
        maintenance,
        220,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(maintenance);
      await tester.pumpAndSettle();
      final request = find.text(MaintenanceText.deleteProfile);
      final confirm = find.text(MaintenanceText.confirmProfile);
      Future<void> tapVisible(Finder target) async {
        await tester.ensureVisible(target);
        await tester.pumpAndSettle();
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      expect(find.text(MaintenanceText.delete), findsOneWidget);
      expect(confirm, findsNothing);
      await tapVisible(request);
      expect(
        find.text(MaintenanceText.describeRemoval(selectedLabel)),
        findsOneWidget,
      );
      await tapVisible(find.text(AppText.cancel));
      expect(confirm, findsNothing);
      expect(app.selected, _first);
      await tapVisible(request);
      await tester.ensureVisible(confirm);
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await tester.tap(confirm);
        await pendingDeletion!;
      });
      await tester.pump();
      await tester.scrollUntilVisible(
        menu,
        -220,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump();
      expect(selection(), isEmpty);
      expect(
        tester
            .widget<DropdownMenu<LearnerProfile>>(menu)
            .dropdownMenuEntries
            .single
            .label,
        AppText.profileLabel(_other.name, _other.grade, null),
      );
      expect(app.selected, isNull);
    },
  );
}
