import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/model/break_game.dart';
import 'package:lernraum/model/break_game_text.dart';
import 'package:lernraum/model/messages.dart';
import 'package:lernraum/view/break_games.dart';
import 'package:lernraum/view/read_aloud.dart';

Widget _app(int grade) => MaterialApp(
  home: Scaffold(
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: BreakGames(grade: grade),
    ),
  ),
);

Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void main() {
  test('Each picture pair has a complete grid and one change per grade', () {
    for (var grade = 1; grade <= 4; grade++) {
      for (var round = 0; round < BreakGameCatalog.pictureRoundCount; round++) {
        final picture = BreakGameCatalog.pictureFor(grade, round);
        expect(picture.cells.length % picture.columns, 0);
        expect(picture.differenceCount, grade);
      }
    }
  });

  testWidgets('A child can switch between games and leave without finishing', (
    tester,
  ) async {
    await tester.pumpWidget(_app(1));
    await _tap(tester, find.text(BreakGameText.title(BreakGameKind.movement)));
    expect(find.text(BreakGameText.movement(1, 0)), findsOneWidget);
    await _tap(tester, find.text(BreakGameText.nextMovement));
    expect(find.text(BreakGameText.movement(1, 1)), findsOneWidget);
    await _tap(tester, find.text(BreakGameText.allGames));

    await _tap(tester, find.text(BreakGameText.title(BreakGameKind.numbers)));
    final round = BreakGameCatalog.numbersFor(1).first;
    expect(find.text(round.equation), findsOneWidget);
    await _tap(tester, find.text('${round.choices.first}'));
    expect(find.text(BreakGameText.anotherNumber), findsOneWidget);
    await _tap(tester, find.text('${round.answer}'));
    expect(find.text(BreakGameText.matched), findsOneWidget);
    await _tap(tester, find.text(BreakGameText.nextNumber));
    expect(find.text(BreakGameText.matched), findsNothing);
    await _tap(tester, find.text(BreakGameText.allGames));
    expect(find.text(BreakGameText.invitation), findsOneWidget);
  });

  testWidgets(
    'Picture differences are navigable and selected cells are named',
    (tester) async {
      tester.view.physicalSize = const Size(320, 620);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(_app(4));
      await _tap(
        tester,
        find.text(BreakGameText.title(BreakGameKind.pictures)),
      );
      expect(find.text(BreakGameText.picturePrompt(4)), findsOneWidget);
      final picture = BreakGameCatalog.pictureFor(4, 0);
      await _tap(tester, find.byKey(const ValueKey((true, 2))));
      expect(find.text(BreakGameText.same), findsOneWidget);
      for (var index = 0; index < picture.cells.length; index++) {
        if (!picture.differsAt(index)) continue;
        final cell = find.byKey(ValueKey((true, index)));
        expect(tester.getSemantics(cell).label, contains('Zeile'));
        await _tap(tester, cell);
      }
      expect(find.text(BreakGameText.complete), findsOneWidget);
      await _tap(tester, find.text(BreakGameText.nextPicture));
      expect(find.text(BreakGameText.scene(1)), findsOneWidget);
      expect(find.text(BreakGameText.complete), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('The Turkish interface offers a German transcript and a return', (
    tester,
  ) async {
    Messages.configure(ui: 'tr_TR', guardian: 'tr_TR', help: 'tr_TR');
    addTearDown(
      () => Messages.configure(ui: 'de_AT', guardian: 'de_AT', help: 'de_AT'),
    );
    await tester.pumpWidget(_app(2));
    await _tap(tester, find.text('Dinleme hikâyesi'));
    expect(find.byType(ReadAloud), findsOneWidget);
    await _tap(tester, find.text('Hikâyeyi oku'));
    expect(find.textContaining('Mila stellt sich'), findsOneWidget);
    await _tap(tester, find.text('Ritim oyunu'));
    expect(
      tester.widget<ReadAloud>(find.byType(ReadAloud)).passage,
      'Klopf, klopf. Klatsch. Klopf, klopf. Klatsch.',
    );
    await _tap(tester, find.text('Ritmi oku'));
    expect(find.textContaining('Klopf, klopf'), findsOneWidget);
    await _tap(tester, find.text('Tüm mola oyunları'));
    expect(find.byType(ReadAloud), findsNothing);
    expect(find.text('İstersen bir mola oyunu seç.'), findsOneWidget);
  });
}
