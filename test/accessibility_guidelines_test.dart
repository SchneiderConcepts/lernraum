import 'package:lernraum/controller/curriculum_controller.dart';

import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/controller/app_controller.dart';
import 'package:lernraum/controller/guardian_controller.dart';
import 'package:lernraum/infrastructure/profile_store.dart';
import 'package:lernraum/infrastructure/local_speech.dart';
import 'package:lernraum/infrastructure/report_vault.dart';
import 'package:lernraum/main.dart';
import 'package:lernraum/model/app_text.dart';
import 'package:lernraum/model/curriculum.dart';
import 'package:lernraum/model/learner_profile.dart';
import 'package:lernraum/model/messages.dart';
import 'package:lernraum/model/profile_preferences.dart';
import 'package:lernraum/model/learning_observation.dart';
import 'package:lernraum/model/learning_progress.dart';
import 'package:lernraum/view/companion_text.dart';
import 'package:lernraum/view/curriculum_page.dart';
import 'package:lernraum/view/guardian_page.dart';
import 'package:lernraum/view/progress_report.dart';
import 'package:lernraum/view/read_aloud.dart';
import 'package:lernraum/view/rounds.dart';
import 'package:lernraum/view/workshop_strings.dart';
import 'package:lernraum/view/workshops.dart';

const _profile = LearnerProfile(id: 'sample', name: 'Wolke', grade: 1);

Map<String, dynamic> _map(String asset) =>
    jsonDecode(File('assets/$asset.json').readAsStringSync())
        as Map<String, dynamic>;

LernraumApp _app({bool profile = true}) {
  final folder = Directory.systemTemp.createTempSync('a11y-fixture-');
  addTearDown(() => folder.deleteSync(recursive: true));
  final vault = ReportVault(folder);
  final controller = AppController.synthetic(
    ProfileStore.synthetic(folder),
    vault.childWriter,
    profile ? [_profile] : [],
  );
  addTearDown(controller.dispose);
  return LernraumApp(
    controller: controller,
    guardian: () => GuardianController(vault),
    rounds: _map('rounds'),
    workshopData: _map('workshops'),
    curriculum: {
      for (final subject in CurriculumSubject.values)
        subject: CurriculumCatalog.fromList(
          subject,
          jsonDecode(
            File('assets/curriculum/${subject.name}.json').readAsStringSync(),
          ) as List,
        ),
    },
  );
}

void _viewport(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _guidelines(WidgetTester tester, String page) async {
  final results = [
    for (final rule in [
      labeledTapTargetGuideline,
      androidTapTargetGuideline,
      textContrastGuideline,
    ])
      (rule, await rule.evaluate(tester)),
  ];
  final failures = results
      .where((result) => !result.$2.passed)
      .map((result) => '${result.$1.description}\n${result.$2.reason}');
  expect(failures, isEmpty, reason: page);
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      190,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'Before profile creation, language and contrast settings stay accessible in both themes',
    (tester) async {
      _viewport(tester, const Size(640, 1650));
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      addTearDown(
        () => Messages.configure(ui: 'de_AT', guardian: 'de_AT', help: 'de_AT'),
      );
      await tester.pumpWidget(_app(profile: false));
      await tester.pumpAndSettle();
      await _tap(tester, find.byTooltip(AppText.textDisplayMenu));
      await _guidelines(tester, 'First-run language options');
      await _tap(
        tester,
        find.byKey(
          const ValueKey(('Sprache der App', PreferenceLanguage.turkish)),
        ),
      );
      expect(find.text('Uygulama dili'), findsOneWidget);
      expect(Messages.help, 'de_AT');
      await _tap(tester, find.text('Yüksek karşıtlık'));
      await _tap(tester, find.text('Hareketi azalt'));
      for (final brightness in Brightness.values) {
        tester.platformDispatcher.platformBrightnessTestValue = brightness;
        await tester.pumpAndSettle();
        final context = tester.element(find.text('Yüksek karşıtlık'));
        expect(MediaQuery.highContrastOf(context), isTrue);
        expect(MediaQuery.disableAnimationsOf(context), isTrue);
        expect(Theme.of(context).brightness, brightness);
        await _guidelines(
          tester,
          'Turkish high contrast display settings in $brightness',
        );
      }
    },
  );

  testWidgets(
    'Home without a profile and the keyboard-operated profile form pass accessibility guidelines',
    (tester) async {
      _viewport(tester, const Size(800, 1400));
      final semantics = tester.ensureSemantics();
      try {
        await tester.pumpWidget(_app(profile: false));
        await tester.pumpAndSettle();
        await _guidelines(tester, 'Home without profiles');
        final add = find.ancestor(
          of: find.text(AppText.addProfile),
          matching: find.bySubtype<OutlinedButton>(),
        );
        for (
          var index = 0;
          index < 8 &&
              !(FocusManager.instance.primaryFocus?.context
                      ?.findAncestorWidgetOfExactType<OutlinedButton>() !=
                  null);
          index++
        ) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
        }
        expect(add, findsOneWidget);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(find.byType(TextField), findsNWidgets(2));
        await _guidelines(tester, 'Profile form');
      } finally {
        semantics.dispose();
      }
    },
  );

  testWidgets(
    'Rounds, read aloud, companion and number workshop expose usable targets and contrast',
    (tester) async {
      _viewport(tester, const Size(800, 1700));
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      final semantics = tester.ensureSemantics();
      try {
        await tester.pumpWidget(_app());
        await tester.pumpAndSettle();
        await _tap(tester, find.text(AppText.mathRound));
        expect(find.byType(RoundPage), findsOneWidget);
        expect(find.text(SpeechText.play), findsOneWidget);
        await _guidelines(tester, 'Math round and read aloud');
        await _tap(tester, find.text(CompanionText.open));
        await _guidelines(tester, 'Open companion');
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        await _tap(tester, find.text(AppText.readingRound));
        await _guidelines(tester, 'Reading round');
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        await _tap(tester, find.text(AppText.number));
        expect(find.byType(WorkshopPage), findsOneWidget);
        await _guidelines(tester, 'Number workshop');
        await _tap(tester, find.text(WorkshopStrings.add));
        await _guidelines(tester, 'Number workshop with material');
      } finally {
        semantics.dispose();
      }
    },
  );

  testWidgets(
    'Curriculum stays operable at 200 percent text on a narrow screen',
    (tester) async {
      _viewport(tester, const Size(320, 740));
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final semantics = tester.ensureSemantics();
      try {
        await tester.pumpWidget(_app());
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text(AppText.mathCurriculum), findsNothing);
        expect(find.text(AppText.germanCurriculum), findsNothing);
        final catalog = CurriculumCatalog.fromList(
          CurriculumSubject.math,
          jsonDecode(File('assets/curriculum/math.json').readAsStringSync())
              as List,
        );
        await tester.pumpWidget(
          MaterialApp(
            home: CurriculumPage(
              controller: CurriculumController(
                catalog,
                1,
                onObservation: (_) async {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final page = find.byType(CurriculumPage);
        expect(page, findsOneWidget);
        expect(tester.takeException(), isNull);
        await _guidelines(tester, 'Curriculum overview at 200 percent');
        await _tap(tester, find.byKey(const ValueKey('M1.01')));
        final read = find.text(SpeechText.play);
        if (read.evaluate().isEmpty) {
          await tester.scrollUntilVisible(
            read,
            160,
            scrollable: find.byType(Scrollable).first,
          );
        }
        await tester.ensureVisible(read);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await _guidelines(tester, 'Curriculum lesson at 200 percent');
      } finally {
        semantics.dispose();
      }
    },
  );

  testWidgets(
    'The report reflows with right-to-left layout and text at 200 percent',
    (tester) async {
      _viewport(tester, const Size(320, 740));
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final semantics = tester.ensureSemantics();
      try {
        await tester.pumpWidget(
          MaterialApp(
            builder: (_, child) =>
                Directionality(textDirection: TextDirection.rtl, child: child!),
            home: Scaffold(
              body: ListView(
                children: const [
                  ProgressReport(
                    events: [
                      LearningObservation(
                        subject: 'mathematics',
                        taskId: 'math-focused',
                        competency: 'subtraction',
                        correct: true,
                        supported: false,
                        mode: 'practice',
                      ),
                    ],
                    competencies: {'subtraction': 'Subtrahieren'},
                    labels: {'math-focused': '16 − 7'},
                    rules: ProgressRules(),
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          Directionality.of(tester.element(find.byType(ProgressReport))),
          TextDirection.rtl,
        );
        await _tap(tester, find.text('Subtrahieren'));
        expect(
          find.text(
            ReportText.breaks(
              LearningProgress(const [], const ProgressRules()),
            ),
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
        await _guidelines(tester, 'Right-to-left report');
      } finally {
        semantics.dispose();
      }
    },
  );

  testWidgets(
    'Read aloud reports speech state and keeps speed choice keyboard operable',
    (tester) async {
      String? spoken;
      bool? slow;
      final semantics = tester.ensureSemantics();
      try {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: ReadAloud(
                'Lies den Beispielsatz.',
                speech: LocalSpeech(
                  piper: PiperSpeech(environment: const {}),
                  linuxFallback: (text, slowMode) {
                    spoken = text;
                    slow = slowMode;
                    return true;
                  },
                ),
              ),
            ),
          ),
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        expect(
          tester.widget<FilterChip>(find.byType(FilterChip)).selected,
          isTrue,
        );
        await tester.tap(find.text(SpeechText.play));
        await tester.pumpAndSettle();
        expect(spoken, 'Lies den Beispielsatz.');
        expect(slow, isTrue);
        expect(
          find.bySemanticsLabel(RegExp(SpeechText.started)),
          findsOneWidget,
        );
        await tester.tap(find.byTooltip(SpeechText.stop));
        await tester.pumpAndSettle();
        expect(find.bySemanticsLabel(SpeechText.stopped), findsOneWidget);
        final status = tester.getSemantics(
          find.byKey(const ValueKey('speech-status')),
        );
        expect(
          status.getSemanticsData().hasFlag(ui.SemanticsFlag.isLiveRegion),
          isTrue,
        );
        await _guidelines(tester, 'Read-aloud status');
      } finally {
        semantics.dispose();
      }
    },
    skip: !Platform.isLinux,
  );

  testWidgets(
    'The protected report entry keeps credential actions accessible',
    (tester) async {
      _viewport(tester, const Size(800, 1400));
      final semantics = tester.ensureSemantics();
      try {
        await tester.pumpWidget(_app());
        await tester.pumpAndSettle();
        await tester.runAsync(() async {
          await tester.tap(find.text(AppText.guardian));
          await tester.pump(const Duration(milliseconds: 400));
          await Future<void>.delayed(const Duration(milliseconds: 120));
        });
        await tester.pump();
        expect(find.byType(GuardianPage), findsOneWidget);
        expect(tester.takeException(), isNull);
        await _guidelines(tester, 'Protected report entry');
      } finally {
        semantics.dispose();
      }
    },
  );
}
