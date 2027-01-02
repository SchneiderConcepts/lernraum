import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/controller/app_controller.dart';
import 'package:lernraum/controller/guardian_controller.dart';
import 'package:lernraum/infrastructure/checkpoints.dart';
import 'package:lernraum/infrastructure/profile_store.dart';
import 'package:lernraum/infrastructure/report_vault.dart';
import 'package:lernraum/main.dart';
import 'package:lernraum/model/app_text.dart';
import 'package:lernraum/model/learner_profile.dart';
import 'package:lernraum/model/learning_observation.dart';
import 'package:lernraum/model/profile_preferences.dart';
import 'package:lernraum/services/observation_writer.dart';
import 'package:lernraum/view/read_aloud.dart';
import 'package:lernraum/view/round_strings.dart';
import 'package:lernraum/view/rounds.dart';
import 'package:lernraum/view/workshops.dart';
import 'package:lernraum/view/workshop_strings.dart';

class _Writer implements ObservationWriter {
  @override
  Future<void> record(String id, LearningObservation event) async {}
}

Map<String, dynamic> _asset(String name) =>
    jsonDecode(File('assets/$name.json').readAsStringSync())
        as Map<String, dynamic>;
final _rounds = _asset('rounds'), _workshops = _asset('workshops');
const _profile = LearnerProfile(id: 'demo', name: 'Wolke', grade: 1);
const _preferences = ProfilePreferences(
  focusSteps: true,
  narration: NarrationMode.manual,
);

void _phone(WidgetTester t) {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = const Size(360, 740);
  addTearDown(t.view.resetPhysicalSize);
  addTearDown(t.view.resetDevicePixelRatio);
}

Widget _lesson(Widget page) => MaterialApp(
  home: SpeechScope(preferences: _preferences, grade: 1, child: page),
);
Future<void> _tap(WidgetTester t, Finder target) async {
  await t.ensureVisible(target);
  await t.pumpAndSettle();
  await t.tap(target);
  await t.pumpAndSettle();
}

void main() {
  final start = find.byKey(const ValueKey('start-step'));
  testWidgets('A short tip comes first, and the keyboard has a check action', (
    t,
  ) async {
    _phone(t);
    await t.pumpWidget(
      _lesson(
        RoundPage(
          grade: 1,
          kind: RoundKind.math,
          tasks: (_rounds['math'] as List).cast<Map<String, dynamic>>(),
          onObservation: (_) async {},
        ),
      ),
    );
    await _tap(t, start);
    await _tap(t, find.text('Hilf mir'));
    expect(
      find.text('Beginne bei 4 und zähle 3 weiter.', findRichText: true),
      findsOneWidget,
    );
    expect(
      find.textContaining('Vergleichen wir', findRichText: true),
      findsNothing,
    );
    final field = find.byKey(const ValueKey('practice-answer'));
    await t.enterText(field, '7');
    t.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(t.view.resetViewInsets);
    await t.pumpAndSettle();
    final check = find.byTooltip(RoundStrings.check);
    expect(check.hitTestable(), findsOneWidget);
    await t.tap(check);
    await t.pumpAndSettle();
    expect(find.text(RoundStrings.next), findsOneWidget);
  });

  final input = find.byKey(const ValueKey('practice-answer'));
  testWidgets(
    'A corrected number clears old feedback, a pause retains input, each new task starts with its prompt',
    (t) async {
      _phone(t);
      final events = <LearningObservation>[];
      await t.pumpWidget(
        _lesson(
          RoundPage(
            grade: 1,
            kind: RoundKind.math,
            tasks: (_rounds['math'] as List).cast<Map<String, dynamic>>(),
            onObservation: (e) async => events.add(e),
          ),
        ),
      );
      expect(input, findsNothing);
      await _tap(t, start);
      await t.enterText(input, '6');
      await _tap(t, find.text(RoundStrings.check));
      expect(find.text(RoundStrings.skip).hitTestable(), findsOneWidget);
      expect(find.textContaining('Schau noch einmal'), findsOneWidget);
      await t.enterText(input, '7');
      await t.pumpAndSettle();
      expect(find.textContaining('Schau noch einmal'), findsNothing);
      expect(events.where((e) => e.answered), hasLength(1));
      await _tap(t, find.byTooltip(RoundStrings.pause));
      await _tap(t, find.text(RoundStrings.resume));
      expect(t.widget<TextField>(input).controller!.text, '7');
      await _tap(t, find.text(RoundStrings.check));
      expect(find.text(RoundStrings.next).hitTestable(), findsOneWidget);
      await _tap(t, find.text(RoundStrings.next));
      expect(start, findsOneWidget);
      expect(input, findsNothing);
    },
  );
  testWidgets(
    'Reading choices appear on request and the next action stays in view',
    (t) async {
      _phone(t);
      await t.pumpWidget(
        _lesson(
          RoundPage(
            grade: 1,
            kind: RoundKind.reading,
            tasks: (_rounds['reading'] as List).cast<Map<String, dynamic>>(),
            onObservation: (_) async {},
          ),
        ),
      );
      final choice = find.byKey(const ValueKey('practice-choice-1'));
      expect(choice, findsNothing);
      await _tap(t, start);
      await _tap(t, choice);
      await _tap(t, find.text(RoundStrings.check));
      expect(find.text(RoundStrings.next).hitTestable(), findsOneWidget);
    },
  );
  testWidgets(
    'Ten units expose the bundle action with undo, without switching the add button',
    (t) async {
      _phone(t);
      await t.pumpWidget(
        _lesson(
          WorkshopPage(
            grade: 1,
            kind: WorkshopKind.number,
            tasks: (_workshops['number'] as List).cast<Map<String, dynamic>>(),
            onObservation: (_) async {},
          ),
        ),
      );
      for (var i = 0; i < 10; i++) {
        await _tap(t, find.text(WorkshopStrings.add));
      }
      final bundle = find.text(WorkshopStrings.bundle[0]);
      expect(bundle.hitTestable(), findsOneWidget);
      expect(find.text(WorkshopStrings.add), findsOneWidget);
      await _tap(t, bundle);
      expect(bundle, findsNothing);
      await _tap(t, find.text(WorkshopStrings.undo));
      expect(bundle, findsOneWidget);
    },
  );
  testWidgets(
    'The instruction is shown first and the final tile brings checking into view',
    (t) async {
      _phone(t);
      await t.pumpWidget(
        _lesson(
          WorkshopPage(
            grade: 1,
            kind: WorkshopKind.language,
            instructionsOnly: true,
            tasks: (_workshops['language'] as List)
                .cast<Map<String, dynamic>>(),
            onObservation: (_) async {},
          ),
        ),
      );
      final pen = find.text('Den Stift nehmen', findRichText: true);
      expect(pen, findsNothing);
      await _tap(t, start);
      await _tap(t, pen);
      await _tap(t, find.text('Einen Kreis malen', findRichText: true));
      expect(find.text(WorkshopStrings.check).hitTestable(), findsOneWidget);
      await _tap(t, find.text(WorkshopStrings.check));
      expect(find.text('Nächste Aufgabe').hitTestable(), findsOneWidget);
    },
  );
  testWidgets('Home reopens a draft from memory for the same profile only', (
    t,
  ) async {
    _phone(t);
    final root = Directory.systemTemp.createTempSync('focus-');
    addTearDown(() => root.deleteSync(recursive: true));
    const other = LearnerProfile(id: 'other', name: 'See', grade: 2);
    final settings = Checkpoints.synthetic(root);
    final app = AppController.synthetic(
      ProfileStore.synthetic(root),
      _Writer(),
      [_profile, other],
      companionSettings: settings,
    );
    addTearDown(app.dispose);
    await t.runAsync(() => app.savePreferences(_profile.id, _preferences));
    await t.pumpWidget(
      LernraumApp(
        controller: app,
        guardian: () => GuardianController(ReportVault(root)),
        rounds: _rounds,
        workshopData: _workshops,
      ),
    );
    await t.pumpAndSettle();
    await _tap(t, find.text(AppText.mathRound));
    await _tap(t, start);
    await t.enterText(input, '17');
    await _tap(t, find.byType(BackButton));
    expect(app.lastLesson(other), isNull);
    expect(app.roundDraft(other, 'math'), isNull);
    expect(app.roundDraft(_profile.withGrade(2), 'math'), isNull);
    final resume = find.byKey(const ValueKey('resume-lesson'));
    expect(resume.hitTestable(), findsOneWidget);
    await _tap(t, resume);
    expect(t.widget<TextField>(input).controller!.text, '17');
  });
  testWidgets(
    'Retry support progresses from a hint to a picture and guided steps',
    (t) async {
      _phone(t);
      final events = <LearningObservation>[];
      await t.pumpWidget(
        _lesson(
          RoundPage(
            grade: 1,
            kind: RoundKind.math,
            tasks: (_rounds['math'] as List).cast<Map<String, dynamic>>(),
            onObservation: (e) async => events.add(e),
          ),
        ),
      );
      await _tap(t, start);
      for (var i = 1; i <= 3; i++) {
        await t.enterText(input, '6');
        await _tap(t, find.text(RoundStrings.check));
        expect(events.where((e) => e.event == 'help'), hasLength(i - 1));
        final offer = find.byKey(const ValueKey('retry-offer'));
        await _tap(t, offer);
        if (i == 1)
          expect(
            find.textContaining('Beginne bei 4', findRichText: true),
            findsOneWidget,
          );
        if (i == 2) expect(find.text('Mit einem Bild probieren'), findsWidgets);
        if (i == 3) {
          expect(find.text('Was ist gefragt?'), findsOneWidget);
          await _tap(t, find.text('Nächster Schritt'));
          expect(
            find.textContaining('Beginne bei 4', findRichText: true),
            findsOneWidget,
          );
          await _tap(t, find.text('Nächster Schritt'));
          expect(find.text('Mit einem Bild probieren'), findsOneWidget);
        }
        await _tap(t, find.text('Jetzt selbst probieren'));
      }
      await t.enterText(input, '7');
      await _tap(t, find.text(RoundStrings.check));
      expect(events.last.correct, isTrue);
      expect(events.last.supported, isTrue);
    },
  );
}
