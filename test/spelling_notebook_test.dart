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
import 'package:lernraum/model/learner_profile.dart';
import 'package:lernraum/model/learning_observation.dart';
import 'package:lernraum/model/spelling_notebook.dart';
import 'package:lernraum/model/spelling_practice.dart';
import 'package:lernraum/services/observation_writer.dart';
import 'package:lernraum/view/spelling_text.dart';

const _child = LearnerProfile(id: 'test-wolke', name: 'Wolke', grade: 1);
const _other = LearnerProfile(id: 'test-stern', name: 'Stern', grade: 3);

class _Writer implements ObservationWriter {
  @override
  Future<void> record(String profileId, LearningObservation observation) async {
    fail('Spelling notebook and practice must not write observations');
  }
}

Map<String, dynamic> _catalog(String name) =>
    jsonDecode(File('assets/$name.json').readAsStringSync())
        as Map<String, dynamic>;

void main() {
  test(
    'Notebook keeps validated entries local and removes them with the profile',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'spelling-notebook',
      );
      addTearDown(() => directory.delete(recursive: true));
      final store = ProfileStore.synthetic(directory);
      final settings = Checkpoints.synthetic(directory);
      final app = AppController.synthetic(store, _Writer(), [
        _child,
        _other,
      ], companionSettings: settings);
      addTearDown(app.dispose);
      await Future.wait([
        app.saveSpellingEntry(
          _child.id,
          SpellingEntryKind.reminder,
          ' Nach der Pause lese ich meinen Satz noch einmal. ',
        ),
        app.saveSpellingEntry(_child.id, SpellingEntryKind.word, 'Café'),
        app.saveSpellingEntry(_other.id, SpellingEntryKind.word, 'Brücke'),
      ]);
      final notes = app.spellingNotebookFor(_child.id).entries;
      expect(notes.map((entry) => entry.text), [
        'Nach der Pause lese ich meinen Satz noch einmal.',
        'Café',
      ]);
      await expectLater(
        app.saveSpellingEntry(_child.id, SpellingEntryKind.word, 'zwei Wörter'),
        throwsFormatException,
      );
      await app.saveSpellingEntry(
        _child.id,
        SpellingEntryKind.word,
        'Fahrrad',
        id: notes.last.id,
      );
      await app.removeSpellingEntry(_child.id, notes.first.id);
      expect(
        jsonEncode(app.personalizationFor(_child.id)!.toMap()),
        isNot(contains('Fahrrad')),
      );

      final reloaded = Checkpoints.synthetic(directory);
      await reloaded.load();
      final restored = AppController.synthetic(store, _Writer(), [
        _child,
        _other,
      ], companionSettings: reloaded);
      addTearDown(restored.dispose);
      expect(
        restored.spellingNotebookFor(_child.id).entries.single.text,
        'Fahrrad',
      );
      final deleting = restored.removeProfile(_child.id, () async {});
      await expectLater(
        restored.saveSpellingEntry(_child.id, SpellingEntryKind.word, 'Sonne'),
        throwsStateError,
      );
      await deleting;
      expect(
        restored.spellingNotebookFor(_other.id).entries.single.text,
        'Brücke',
      );
      final afterRemoval = Checkpoints.synthetic(directory);
      await afterRemoval.load();
      expect(afterRemoval.read(_child.id, 'spellingNotebook'), isNull);
    },
  );

  test(
    'Spelling practice compares complete, case-sensitive words and sentences',
    () {
      const notebook = SpellingNotebook.empty();
      final copy = SpellingPractice.tasks(SpellingMode.copy, 1, notebook).first;
      expect(copy.firstDifference('  Die  Maus ist klein. '), isNull);
      expect(copy.firstDifference('die Maus ist klein.'), (
        position: 1,
        kind: SpellingDifferenceKind.capitalization,
      ));
      final missing = SpellingPractice.tasks(
        SpellingMode.missingLetters,
        1,
        notebook,
      ).first;
      expect(missing.firstDifference('Wolke'), isNull);
      expect(missing.firstDifference('Wole'), (
        position: 4,
        kind: SpellingDifferenceKind.character,
      ));
      final doubleConsonant = SpellingPractice.tasks(
        SpellingMode.doubleConsonants,
        2,
        notebook,
      ).first;
      expect(doubleConsonant.firstDifference('Sonne'), isNull);
      expect(doubleConsonant.firstDifference('Sone'), (
        position: 4,
        kind: SpellingDifferenceKind.doubleConsonant,
      ));
      expect(const SpellingTask('Ball', 'Ball').firstDifference('Bal'), (
        position: 4,
        kind: SpellingDifferenceKind.doubleConsonant,
      ));
      expect(const SpellingTask('Boot', 'Boot').firstDifference('Bot'), (
        position: 3,
        kind: SpellingDifferenceKind.character,
      ));
      final uppercase = SpellingPractice.tasks(
        SpellingMode.capitalization,
        4,
        notebook,
      ).first;
      expect(uppercase.firstDifference(uppercase.reference), (
        position: 1,
        kind: SpellingDifferenceKind.capitalization,
      ));
      expect(uppercase.firstDifference(uppercase.answer), isNull);
      expect(
        SpellingPractice.tasks(SpellingMode.ownWords, 1, notebook),
        isEmpty,
      );
    },
  );

  testWidgets(
    'The language workshop lets children save and practise their own words',
    (tester) async {
      tester.view.physicalSize = const Size(680, 1100);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final directory = Directory.systemTemp.createTempSync(
        'spelling-workshop',
      );
      addTearDown(() => directory.deleteSync(recursive: true));
      final vault = ReportVault(directory);
      final settings = Checkpoints.synthetic(directory);
      final app = AppController.synthetic(
        ProfileStore.synthetic(directory),
        _Writer(),
        [_child],
        companionSettings: settings,
      );
      addTearDown(app.dispose);
      await tester.pumpWidget(
        LernraumApp(
          controller: app,
          guardian: () => GuardianController(vault),
          workshopData: _catalog('workshops'),
          rounds: _catalog('rounds'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sprachwerkstatt'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Übung wechseln'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(SpellingText.open));
      await tester.pumpAndSettle();
      expect(
        SpellingText.rule('SpellingText_ruleConsonantCkTz'),
        contains('Herz, Bank'),
      );
      await tester.tap(find.text(SpellingText.addWord));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), 'Schlüssel');
      await tester.tap(find.text(SpellingText.save));
      for (
        var attempt = 0;
        attempt < 50 && app.spellingNotebookFor(_child.id).entries.isEmpty;
        attempt++
      ) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump();
      }
      await tester.pumpAndSettle();
      expect(
        app.spellingNotebookFor(_child.id).entries.single.text,
        'Schlüssel',
      );
      await tester.tap(find.text(SpellingText.exercises));
      await tester.pumpAndSettle();
      await tester.tap(find.text(SpellingText.mode(SpellingMode.copy)));
      await tester.pumpAndSettle();
      await tester.tap(find.text(SpellingText.mode(SpellingMode.ownWords)));
      await tester.pumpAndSettle();
      expect(find.text('Schlüssel', findRichText: true), findsOneWidget);
      await tester.tap(find.text(SpellingText.hide));
      await tester.pumpAndSettle();
      expect(find.text('Schlüssel', findRichText: true), findsNothing);
      await tester.enterText(find.byType(TextField), 'Schlüsel');
      await tester.pumpAndSettle();
      await tester.tap(find.text(SpellingText.compare));
      await tester.pumpAndSettle();
      expect(find.text(SpellingText.retry), findsOneWidget);
      expect(
        find.text(
          SpellingText.difference((
            position: 7,
            kind: SpellingDifferenceKind.doubleConsonant,
          )),
          findRichText: true,
        ),
        findsOneWidget,
      );
      expect(find.text('Schlüssel', findRichText: true), findsNothing);
      await tester.tap(find.text(SpellingText.showSolution));
      await tester.pumpAndSettle();
      expect(find.text('Schlüssel', findRichText: true), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Schlüssel');
      await tester.pumpAndSettle();
      await tester.tap(find.text(SpellingText.compare));
      await tester.pumpAndSettle();
      expect(find.text(SpellingText.correct), findsOneWidget);
    },
  );
}
