import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/controller/app_controller.dart';
import 'package:lernraum/controller/guardian_controller.dart';
import 'package:lernraum/controller/practice_cursor.dart';
import 'package:lernraum/infrastructure/local_speech.dart';
import 'package:lernraum/view/read_aloud.dart';
import 'package:lernraum/infrastructure/checkpoints.dart';
import 'package:lernraum/infrastructure/profile_store.dart';
import 'package:lernraum/infrastructure/report_vault.dart';
import 'package:lernraum/main.dart';
import 'package:lernraum/model/learner_profile.dart';
import 'package:lernraum/model/learning_observation.dart';
import 'package:lernraum/model/learning_progress.dart';
import 'package:lernraum/model/messages.dart';
import 'package:lernraum/model/profile_preferences.dart';
import 'package:lernraum/model/session_access.dart';
import 'package:lernraum/model/spelling_notebook.dart';

const a = LearnerProfile(id: 'one', name: 'Wolke', grade: 2);
const b = LearnerProfile(id: 'two', name: 'Wolke', grade: 2);
const answer = LearningObservation(
  subject: 'mathematics',
  taskId: 'fiction',
  competency: 'test',
  correct: false,
  supported: false,
  mode: 'practice',
  representation: 'symbolic',
);
final rehearsal = BuildPolicy.resolve('rehearsal', debug: false);

void main() {
  test('only explicit rehearsal is distributable and debug cannot override a blocked identity', () {
    for (final name in [
      'pilot',
      'generalAvailability',
      'pilot,rehearsal',
      'unknown',
    ]) {
      for (final debug in [true, false]) {
        expect(
          () => BuildPolicy.resolve(name, debug: debug),
          throwsFormatException,
        );
      }
    }
    for (final name in ['', 'development']) {
      expect(
        () => BuildPolicy.resolve(name, debug: false),
        throwsFormatException,
      );
      expect(BuildPolicy.resolve(name, debug: true).developmentTools, isTrue);
    }
    expect(rehearsal.developmentTools, isFalse);
    expect(rehearsal.disposableWorkspace, isTrue);
    expect(rehearsal.manifestRevision, isNull);
  });
  test(
    'missing, denied and unavailable device approval never open a roster',
    () async {
      for (final approve in <Future<bool> Function()>[
        () async => false,
        () async => throw StateError('unavailable'),
      ]) {
        final access = SessionAccess(rehearsal, approve);
        expect(access.current, isNull);
        await access.authorize();
        expect(access.denied, isTrue);
        expect(access.current, isNull);
      }
    },
  );
  test(
    'inactive authenticating waits for resume, background invalidates answer',
    () async {
      for (final background in [true, false]) {
        final done = Completer<bool>();
        final access = SessionAccess(rehearsal, () => done.future);
        final request = access.authorize();
        access.foreground(false, inactive: true);
        if (background) access.foreground(false);
        done.complete(true);
        await request;
        expect(access.current, isNull);
        access.foreground(true);
        expect(access.current?.guardian ?? false, !background);
        access.end();
      }
    },
  );
  test(
    'only one handoff, repeated interruption cancels it during drain',
    () async {
      final stopped = Completer<void>();
      final access = SessionAccess(
        rehearsal,
        () async => true,
        disposeSession: () => stopped.future,
      );
      await access.authorize();
      final adult = access.current!;
      final first = access.handoff(adult, a.id);
      expect(adult.valid, isFalse);
      await expectLater(access.handoff(adult, b.id), throwsStateError);
      access.foreground(false);
      access.foreground(false);
      access.foreground(true);
      stopped.complete();
      await first;
      await access.drained;
      expect(access.current, isNull);
      expect(access.state, AccessState.locked);
    },
  );

  testWidgets('deadline invalidates grant without a lifecycle event', (
    tester,
  ) async {
    final access = SessionAccess(rehearsal, () async => true);
    await access.authorize();
    await access.handoff(access.current!, a.id);
    final grant = access.current!;
    await tester.pump(rehearsal.lifetime(false));
    expect(grant.valid, isFalse);
    expect(access.current, isNull);
  });

  testWidgets('a restricted adapter cannot use the debug approval seam', (
    tester,
  ) async {
    await tester.pumpWidget(
      SessionGate(
        directory: Directory.systemTemp,
        policy: rehearsal,
        rules: const ProgressRules(),
        testApproval: () async => true,
        buildSession: (_, _, _, _) => throw StateError('unexpected'),
      ),
    );
    expect(tester.takeException(), isA<StateError>());
  });
  testWidgets('expired challenge and expired work cannot restore a session', (
    tester,
  ) async {
    final answer = Completer<bool>();
    final gate = SessionAccess(rehearsal, () => answer.future);
    final request = gate.authorize();
    await tester.pump(rehearsal.challengeLimit);
    answer.complete(true);
    await request;
    expect(gate.current, isNull);
    await gate.authorize();
    await gate.handoff(gate.current!, a.id);
    final grant = gate.current!;
    final result = Completer<String>();
    final suggestion = result.future.then(
      (value) => grant.allows(a.id) ? value : null,
    );
    await tester.pump(rehearsal.lifetime(false));
    result.complete('old');
    expect(await suggestion, isNull);
  });
  testWidgets('retired speech cannot finish in a new route', (tester) async {
    final playback = Completer<void>();
    final said = <String>[];
    final voice = LocalSpeech(
      piper: PiperSpeech(environment: const {}),
      linuxFallback: (text, slow) {
        said.add(text);
        return true;
      },
      fallbackPlayback: () => playback.future,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: ReadAloud('Mond', compact: true, speech: voice)),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('${SpeechText.play} · Mond'));
    await tester.pump();
    expect(said, ['Mond']);
    await ReadAloud.stopSession();
    await tester.pumpWidget(const MaterialApp(home: Scaffold()));
    playback.complete();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(said, ['Mond']);
  }, skip: !Platform.isLinux);

  late Directory root;
  late ProfileStore raw;
  late ReportVault vault;
  late SessionAccess access;
  late Directory settings;
  setUp(() async {
    root = await Directory.systemTemp.createTemp('wp01-');
    raw = ProfileStore.synthetic(root);
    await raw.save([a, b]);
    settings = Directory.fromUri(root.uri.resolve('settings/'));
    vault = ReportVault(Directory.fromUri(root.uri.resolve('report/')));
    access = SessionAccess(rehearsal, () async => true);
  });
  tearDown(() async {
    access.end();
    await access.drained;
    await root.delete(recursive: true);
  });

  Future<AppController> open(ProfileGrant grant) async {
    final store = ProfileStore(root, grant: grant);
    final drafts = Checkpoints(root, grant: grant);
    final prefs = Checkpoints(settings, grant: grant, settings: true);
    await drafts.load();
    await prefs.load();
    return AppController.authorized(
      store,
      vault.writerFor(grant),
      await store.read(),
      grant,
      rules: const ProgressRules(),
      checkpoints: drafts,
      companionSettings: prefs,
      enrolled: true,
      exitSession: access.end,
      handoff: (_, _, _) => fail('unexpected selection'),
    );
  }

  test(
    'adult creation and removal never select a learner and preserve siblings',
    () async {
      await access.authorize();
      final app = await open(access.current!);
      expect(app.selected, isNull);
      await app.createProfile('Wolke', 2);
      expect(app.selected, isNull);
      expect(app.profiles, hasLength(3));
      await app.removeProfile(a.id, () async {});
      expect(app.selected, isNull);
      expect((await raw.read()).first.id, b.id);
    },
  );
  test('legacy aliases, drafts, preferences, notebook and report remain ID scoped across restart', () async {
    final guardian = GuardianController(vault, approve: (_) async => true);
    final code = await guardian.beginEnrollment('fixture');
    await guardian.enroll(code);
    final initial = Checkpoints.synthetic(settings);
    await initial.save('app', 'appearance', {'mode': 'development'});
    await access.authorize();
    final roster = access.current!;
    await access.handoff(roster, a.id);
    final grant = access.current!;
    final first = await open(grant);
    expect(first.profiles.single.id, a.id);
    expect(first.canManage, isFalse);
    expect(() => jsonEncode(grant), throwsA(isA<JsonUnsupportedObjectError>()));
    expect(() => GuardianController(vault, grant: grant), throwsStateError);
    expect(() => first.select(b), throwsStateError);
    await expectLater(first.createProfile('Wolke', 1), throwsStateError);
    await expectLater(first.removeProfile(a.id, () async {}), throwsStateError);
    await expectLater(
      ProfileStore(root, grant: grant).save([b]),
      throwsStateError,
    );
    expect(() => first.checkpoints!.removeProfile(a.id), throwsStateError);
    expect(() => first.routing(b.id), throwsStateError);
    await expectLater(
      first.saveSpellingEntry(b.id, SpellingEntryKind.word, 'Farn'),
      throwsStateError,
    );
    await first.saveSpellingEntry(a.id, SpellingEntryKind.word, 'Mond');
    await first.savePreferences(
      a.id,
      const ProfilePreferences(focusSteps: true),
    );
    await first.checkpoints!.save(a.id, 'math', {'input': 'one'});
    await first.saveObservation(a.id, answer);
    await first.saveObservation(b.id, answer);
    await expectLater(
      vault.writerFor(grant).record(b.id, answer),
      throwsStateError,
    );
    final delayed = vault.writerFor(grant).record(a.id, answer);
    final cursor = PracticeCursor(first, first.selected);
    cursor.advance('test', 3);
    expect(cursor.read('test'), 3);
    final submission = first.saveObservation(a.id, answer);
    access.end();
    await expectLater(delayed, throwsStateError);
    await submission;
    await first.drain();
    cursor.advance('test', 8);
    expect(cursor.read('test'), 0);
    expect(first.selected, isNull);
    expect(first.profiles, isEmpty);
    expect(first.suggestPractice(a.id, ['test']), isNull);
    expect(first.checkpoints!.read(a.id, 'math'), isNull);
    expect(first.spellingNotebookFor(a.id).entries, isEmpty);
    await access.drained;
    access = SessionAccess(rehearsal, () async => true);
    expect(access.current, isNull);
    await access.authorize();
    await access.handoff(access.current!, b.id);
    final second = await open(access.current!);
    expect(second.selected!.id, b.id);
    expect(second.checkpoints!.read(a.id, 'math'), isNull);
    expect(second.preferencesFor(a.id).focusSteps, isFalse);
    expect(second.spellingNotebookFor(a.id).entries, isEmpty);
    expect(second.spellingNotebookFor(b.id).entries, isEmpty);
    expect(() => first.checkpoints!.save(a.id, 'math', null), throwsStateError);
    await second.saveObservation(b.id, answer);
    await guardian.unlock(code);
    expect(await guardian.readFor(a.id), hasLength(1));
    expect(await guardian.readFor(b.id), hasLength(1));
    guardian.lock();
    final disk = Checkpoints.synthetic(root);
    await disk.load();
    expect(disk.read(a.id, 'math'), {'input': 'one'});
    final prefs = Checkpoints.synthetic(settings);
    await prefs.load();
    expect(
      SpellingNotebook.fromMap(prefs.read(a.id, 'spellingNotebook'))
          .entries
          .single
          .text,
      'Mond',
    );
    expect(
      ProfilePreferences.fromMap(prefs.read(a.id, 'appearance')!).focusSteps,
      isTrue,
    );
    expect((await raw.read()).map((p) => p.id), ['one', 'two']);
  });
  test(
    'ambiguous legacy IDs stop activation without rewriting records',
    () async {
      await raw.save([a, a]);
      final file = File.fromUri(root.uri.resolve('profiles.json'));
      final before = await file.readAsString();
      await access.authorize();
      await expectLater(
        ProfileStore(root, grant: access.current!).read(),
        throwsFormatException,
      );
      expect(await file.readAsString(), before);
    },
  );
  testWidgets(
    'entry, denial, keyboard retry, duplicate confirmation and exit clear routes and semantics',
    (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      var attempts = 0;
      AppController? active;
      final workshops = jsonDecode(
        File('assets/workshops.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      final rounds = jsonDecode(
        File('assets/rounds.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      Future<void> waitForSession(bool roster) async {
        for (
          var i = 0;
          i < 200 &&
              (roster
                  ? active?.rosterOnly != true
                  : active?.selected?.id != a.id);
          i++
        ) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 2)),
          );
          await tester.pump();
        }
        expect(active?.rosterOnly, roster);
        await tester.pump();
      }

      await tester.pumpWidget(
        SessionGate(
          directory: root,
          rules: const ProgressRules(),
          policy: BuildPolicy.resolve('', debug: true),
          testApproval: () async => ++attempts > 1,
          buildSession: (app, guardian, api, intent) {
            active = app;
            return LernraumApp(
              controller: app,
              guardian: guardian,
              api: api,
              rounds: rounds,
              workshopData: workshops,
            );
          },
        ),
      );
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel(RegExp('Wolke')), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text(Messages.text('Session_denied')), findsOneWidget);
      expect(active, isNull);
      await tester.tap(find.text(Messages.text('Session_entry')));
      await waitForSession(true);
      expect(find.byType(ListTile), findsNWidgets(2));
      expect(active!.selected, isNull);
      await tester.tap(find.byType(ListTile).first);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(active!.selected, isNull);
      await tester.tap(find.byType(ListTile).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text(Messages.text('Session_start')));
      await waitForSession(false);
      expect(active!.profiles.single.id, a.id);
      expect(find.bySemanticsLabel(RegExp('Profilkennung')), findsNothing);
      final exit = find.byTooltip(Messages.text('Session_exit'));
      expect(exit, findsOneWidget);
      await tester.tap(exit);
      await tester.pumpAndSettle();
      expect(active!.profiles, isEmpty);
      expect(find.bySemanticsLabel(RegExp('Wolke')), findsNothing);
      expect(find.text(Messages.text('Session_entry')), findsOneWidget);
      active = null;
      await tester.tap(find.text(Messages.text('Session_entry')));
      await waitForSession(true);
      await tester.tap(find.byType(ListTile).last);
      await tester.pumpAndSettle();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel(RegExp('Wolke')), findsNothing);
      expect(find.text(Messages.text('Session_start')), findsNothing);
      expect(active!.profiles, isEmpty);
    },
  );
}
