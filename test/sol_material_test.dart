import 'package:lernraum/view/storybook.dart';

import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/controller/workshop_controller.dart';
import 'package:lernraum/model/language_task.dart';
import 'package:lernraum/model/number_board.dart';
import 'package:lernraum/model/number_task.dart';
import 'package:lernraum/model/token_order.dart';
import 'package:lernraum/model/workshop_task.dart';
import 'package:lernraum/view/language_material.dart';
import 'package:lernraum/view/number_material.dart';
import 'package:lernraum/view/workshop_strings.dart';
import 'package:lernraum/view/workshops.dart';

final _asset = jsonDecode(
  File('assets/workshops.json').readAsStringSync(),
) as Map<String, dynamic>;

List<Map<String, dynamic>> _tasks(String subject) =>
    (_asset[subject] as List<Object?>).cast<Map<String, dynamic>>();

Finder _byKey(String value) => find.byKey(ValueKey(value));

void _narrowWindow(WidgetTester tester) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(320, 800);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}

Future<void> _material(
  WidgetTester tester,
  WorkshopController controller,
  Widget Function() view,
) => tester.pumpWidget(
  MaterialApp(
    home: Scaffold(
      body: ListenableBuilder(
        listenable: controller,
        builder: (_, _) => SingleChildScrollView(child: view()),
      ),
    ),
  ),
);

final _rowLabel = RegExp(r'^Reihe \d+: ');

int _fieldDots(WidgetTester tester, Finder field, int rowCount) {
  final semanticRows = tester
      .widgetList<Semantics>(
        find.descendant(of: field, matching: find.byType(Semantics)),
      )
      .map((node) => node.properties.label)
      .whereType<String>()
      .where(_rowLabel.hasMatch)
      .toList();
  expect(semanticRows, hasLength(rowCount));
  return semanticRows
      .expand((row) => row.replaceFirst(_rowLabel, '').split(', '))
      .where((cell) => cell == WorkshopStrings.point)
      .length;
}

void _choose<T>(WidgetTester tester, T option) {
  final dropdown = tester.widget<StoryChoice<T>>(find.byType(StoryChoice<T>));
  expect(dropdown.values, contains(option));
  dropdown.onChanged!(option);
}

Iterable<String> _announcedText(WidgetTester tester) => tester
    .widgetList<Semantics>(find.byType(Semantics))
    .where((node) => node.properties.liveRegion == true)
    .expand(
      (node) => find
          .descendant(of: find.byWidget(node), matching: find.byType(Text))
          .evaluate()
          .map((element) {
            final text = element.widget as Text;
            return text.data ?? text.textSpan?.toPlainText();
          }),
    )
    .whereType<String>();

// Scroll the lesson itself, even when a nested writing field or a tile
// handles gestures at the center of the test window.
Future<void> _reveal(WidgetTester tester, Finder target, String id) async {
  for (int step = 0; step < 40 && target.evaluate().isEmpty; step++) {
    final state = tester.state<ScrollableState>(find.byType(Scrollable).first);
    state.position.jumpTo(
      (state.position.pixels + 120).clamp(0.0, state.position.maxScrollExtent),
    );
    await tester.pumpAndSettle();
  }
  expect(target, findsOneWidget, reason: id);
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'Every activity exposes its first tip and example in the native page',
    (tester) async {
      final schemas = <WorkshopKind, List<Map<String, dynamic>>>{
        WorkshopKind.number: _tasks('number'),
        WorkshopKind.language: _tasks('language'),
      };
      for (final MapEntry(key: kind, value: tasks) in schemas.entries) {
        for (final record in tasks) {
          final id = record['id'] as String;
          await tester.pumpWidget(
            MaterialApp(
              home: WorkshopPage(
                key: ValueKey(id),
                kind: kind,
                grade: (record['grade'] as int?) ?? 1,
                tasks: tasks,
                onObservation: (_) async {},
              ),
            ),
          );
          await tester.pumpAndSettle();
          await tester.tap(find.text(discoverMore));
          await tester.pumpAndSettle();
          _choose(tester, WorkshopMode.assessment);
          await tester.pumpAndSettle();
          if (kind == WorkshopKind.number) {
            _choose(tester, record['range'] as int);
            await tester.pumpAndSettle();
          }
          _choose(tester, id);
          await tester.pumpAndSettle();
          final tip = find.text(WorkshopStrings.showHint);
          await _reveal(tester, tip, id);
          final before = _announcedText(tester).toSet();
          tester
              .widget<TextButton>(
                find.ancestor(of: tip, matching: find.byType(TextButton)),
              )
              .onPressed!();
          await tester.pumpAndSettle();
          final afterTip = _announcedText(tester).toSet();
          final addedTip = afterTip.difference(before);
          expect(addedTip, hasLength(1), reason: 'Accessible tip for $id');
          final example = find.text(WorkshopStrings.showExample);
          await _reveal(tester, example, id);
          tester
              .widget<TextButton>(
                find.ancestor(of: example, matching: find.byType(TextButton)),
              )
              .onPressed!();
          await tester.pumpAndSettle();
          final addedExample = _announcedText(tester)
              .toSet()
              .difference(afterTip);
          expect(
            addedExample,
            hasLength(1),
            reason: 'Accessible example for $id',
          );
          if (kind == WorkshopKind.language) {
            expect(addedTip.single, record['hint']);
            expect(addedExample.single, record['example']);
          }
          expect(tester.takeException(), isNull, reason: 'Guidance for $id');
        }
      }
    },
  );

  testWidgets('Every German material and tile fits a narrow readable view', (
    tester,
  ) async {
    _narrowWindow(tester);
    final tasks = _tasks('language');
    final controller = WorkshopController(
      grade: 1,
      kind: WorkshopKind.language,
      tasks: tasks,
      onObservation: (_) async {},
    );
    addTearDown(controller.dispose);
    controller.selectMode(WorkshopMode.assessment);
    await _material(
      tester,
      controller,
      () => LanguageMaterial(controller: controller, readable: true),
    );
    for (final task in tasks.map(LanguageTask.fromMap)) {
      controller.selectScope(task.grade);
      controller.selectTask(task.id);
      await tester.pump();
      expect(controller.languageTask?.id, task.id);
      expect(find.text(task.title), findsOneWidget);
      expect(find.text(task.prompt), findsOneWidget);
      if (task.context case final passage?) {
        expect(find.text(passage), findsOneWidget);
      }
      for (final tile in task.tiles) {
        final button = tester.widget<OutlinedButton>(
          _byKey('language-tile-${tile.id}'),
        );
        expect(
          button.onPressed,
          isNotNull,
          reason: 'Unselected tile ${tile.id} of ${task.id}',
        );
        expect(
          find.byTooltip(WorkshopStrings.addTile(tile.label)),
          findsOneWidget,
        );
      }
      controller.editTokens(TokenMove.add, task.tiles.first.id);
      await tester.pump();
      expect(_byKey('language-order-${task.tiles.first.id}'), findsOneWidget);
      expect(
        find.byTooltip(WorkshopStrings.removeTile(task.tiles.first.label)),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull, reason: 'Material for ${task.id}');
    }
  });

  testWidgets('Number views agree at every range and place-value boundary', (
    tester,
  ) async {
    _narrowWindow(tester);
    final controller = WorkshopController(
      grade: 1,
      kind: WorkshopKind.number,
      tasks: _tasks('number'),
      onObservation: (_) async {},
    );
    addTearDown(controller.dispose);
    controller.setAutomatic(true);
    await _material(
      tester,
      controller,
      () => NumberMaterial(controller: controller),
    );
    const values = <int, List<int>>{
      10: [0, 9, 10],
      20: [0, 19, 20],
      100: [0, 47, 99, 100],
      1000: [0, 101, 999, 1000],
    };
    for (final MapEntry(key: maximum, value: amounts) in values.entries) {
      controller.selectScope(maximum);
      for (final amount in amounts) {
        final additions = amount - controller.board.total;
        for (var index = 0; index < additions; index++) {
          controller.moveUnits(NumberMove.add);
        }
        expect(controller.board.total, amount);
        for (final representation in NumberRepresentation.values) {
          controller.setRepresentation(representation);
          await tester.pump();
          expect(
            tester.widget<Text>(_byKey('number-total')).data,
            'Gesamtwert $amount',
          );
          final counts = <int>[
            amount % 10,
            (amount ~/ 10) % 10,
            (amount ~/ 100) % 10,
            amount ~/ 1000,
          ];
          const weights = [1, 10, 100, 1000];
          const materialNames = [
            'Einerwürfel',
            'Zehnerschachtel',
            'Hunderterschachtel',
            'Tausenderschachtel',
          ];
          switch (representation) {
            case NumberRepresentation.boxes:
              for (
                var level = 0;
                level < weights.length && weights[level] <= maximum;
                level++
              ) {
                expect(
                  tester.widget<Text>(_byKey('number-box-$level')).data,
                  '${counts[level]} ${materialNames[level]}${level > 0 && counts[level] != 1 ? 'n' : ''}',
                );
              }
            case NumberRepresentation.dienes:
              for (final (level, count) in counts.indexed) {
                for (var index = 0; index < count; index++) {
                  expect(_byKey('dienes-$level-$index'), findsOneWidget);
                }
                expect(_byKey('dienes-$level-$count'), findsNothing);
              }
            case NumberRepresentation.field:
              final capacity = math.min(maximum, 100);
              final field = _byKey('number-field');
              final fullFields = amount > capacity ? amount ~/ capacity : 0;
              expect(
                find.descendant(
                  of: field,
                  matching: find.text('${capacity}er-Feld'),
                ),
                findsOneWidget,
              );
              if (fullFields != 0) {
                expect(
                  find.text('Volle Hunderterfelder: $fullFields'),
                  findsOneWidget,
                );
              }
              expect(
                _fieldDots(
                      tester,
                      field,
                      capacity ~/ (capacity >= 20 ? 10 : 5),
                    ) +
                    capacity * fullFields,
                amount,
              );
            case NumberRepresentation.line:
              expect(
                find.descendant(
                  of: _byKey('number-line'),
                  matching: find.text('Position am Zahlenstrahl: $amount'),
                ),
                findsOneWidget,
              );
            case NumberRepresentation.placeTable:
              final table = tester.widget<Table>(_byKey('number-place-table'));
              final rows = table.children.map(
                (row) =>
                    row.children.cast<Text>().map((cell) => cell.data).toList(),
              );
              expect(rows, [
                ['Stelle', 'Ziffer', 'Wert'],
                for (var level = 3; level >= 0; level--)
                  if (maximum >= weights[level])
                    [
                      WorkshopStrings.places[level],
                      '${counts[level]}',
                      '${counts[level] * weights[level]}',
                    ],
              ]);
            case NumberRepresentation.symbolic:
              final terms = [
                for (var level = 3; level >= 0; level--)
                  if (counts[level] != 0) counts[level] * weights[level],
              ];
              expect(
                tester.widget<Text>(_byKey('number-equation')).data,
                '$amount = ${terms.isEmpty ? 0 : terms.join(' + ')}',
              );
          }
          expect(
            tester.takeException(),
            isNull,
            reason: '$maximum: $representation of $amount',
          );
        }
      }
    }
  });

  testWidgets(
    'All assessed quantity items expose countable fields and hide the answer',
    (tester) async {
      _narrowWindow(tester);
      final tasks = _tasks('number');
      final controller = WorkshopController(
        grade: 1,
        kind: WorkshopKind.number,
        tasks: tasks,
        onObservation: (_) async {},
      );
      addTearDown(controller.dispose);
      controller.selectMode(WorkshopMode.assessment);
      await _material(
        tester,
        controller,
        () => NumberMaterial(controller: controller),
      );
      for (final task
          in tasks
              .map(NumberTask.fromMap)
              .where((task) => task.operation == NumberActivity.quantity)) {
        controller.selectScope(task.range);
        controller.selectTask(task.id);
        await tester.pump();
        expect(_byKey('number-total'), findsNothing);
        final field = _byKey('number-field');
        final capacity = math.min(task.range, 100);
        expect(
          _fieldDots(tester, field, capacity ~/ (capacity >= 20 ? 10 : 5)),
          task.value,
        );
      }
    },
  );
}
