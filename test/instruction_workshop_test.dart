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

Map<String, dynamic> _catalog(String name) =>
    jsonDecode(File('assets/$name.json').readAsStringSync())
        as Map<String, dynamic>;

void main() {
  testWidgets('Instruction workshop keeps the original and a separate draft', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(680, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const child = LearnerProfile(id: 'first', name: 'Wolke', grade: 1);
    const other = LearnerProfile(id: 'second', name: 'Stern', grade: 1);
    final directory = Directory.systemTemp.createTempSync('instruction-draft');
    addTearDown(() => directory.deleteSync(recursive: true));
    final vault = ReportVault(directory);
    final drafts = Checkpoints.synthetic(directory);
    final app = AppController.synthetic(
      ProfileStore.synthetic(directory),
      vault.childWriter,
      [child, other],
      checkpoints: drafts,
    );
    await tester.pumpWidget(
      LernraumApp(
        controller: app,
        guardian: () => GuardianController(vault),
        rounds: _catalog('rounds'),
        workshopData: _catalog('workshops'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Mehr entdecken'), findsNothing);
    final entry = find.text('Aufgabenwerkstatt');
    final original = find.text(
      'Nimm zuerst den Stift. Neben dir steht ein Becher. Male dann einen Kreis.',
    );
    await tester.tap(entry);
    await tester.pumpAndSettle();
    expect(original, findsOneWidget);
    expect(find.text('Den Becher wegräumen'), findsOneWidget);
    expect(find.text('Reime entdecken'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('language-tile-tile-3')));
    await tester.pumpAndSettle();
    for (
      var check = 0;
      check < 100 && drafts.read(child.id, 'instructions') == null;
      check++
    ) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump();
    }
    expect(original, findsOneWidget);
    expect(drafts.read(child.id, 'instructions')?['tokens'], ['tile-3']);
    expect(drafts.read(child.id, 'language'), isNull);
    expect(drafts.read(other.id, 'instructions'), isNull);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(entry);
    await tester.pumpAndSettle();
    expect(original, findsOneWidget);
    expect(find.text('Den Stift nehmen'), findsWidgets);
    final selectedTile = tester.widget<OutlinedButton>(
      find.byKey(const ValueKey('language-tile-tile-3')),
    );
    expect(selectedTile.onPressed, isNull);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Sprachwerkstatt'), findsOneWidget);
  });
}
