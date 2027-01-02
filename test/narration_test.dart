import 'dart:io';
import 'dart:ui' show LocaleStringAttribute;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/controller/app_controller.dart';
import 'package:lernraum/infrastructure/checkpoints.dart';
import 'package:lernraum/infrastructure/profile_store.dart';
import 'package:lernraum/infrastructure/report_vault.dart';
import 'package:lernraum/infrastructure/transfer.dart';
import 'package:lernraum/model/learner_profile.dart';
import 'package:lernraum/model/math_story.dart';
import 'package:lernraum/model/messages.dart';
import 'package:lernraum/infrastructure/local_speech.dart';
import 'package:lernraum/model/profile_preferences.dart';
import 'package:lernraum/view/curriculum_visual.dart';
import 'package:lernraum/view/math_story_bridge.dart';
import 'package:lernraum/view/read_aloud.dart';
import 'package:lernraum/view/subitizing_page.dart';
import 'package:lernraum/view/subitizing_text.dart';
import 'package:lernraum/view/text_display_page.dart';

void main() {
  testWidgets('A clock describes geometry without converting hands into time', (
    tester,
  ) async {
    Future<String> clock(String time) async {
      await tester.pumpWidget(
        MaterialApp(home: Scaffold(body: CurriculumVisual('clock:$time'))),
      );
      return tester.getSemantics(find.byType(CurriculumVisual)).label;
    }

    final exact = await clock('3:00');
    expect(exact, contains('Kurzer Zeiger – ganz rechts'));
    expect(exact, contains('Langer Zeiger – ganz oben'));
    expect(exact, isNot(contains('3')));
    final offset = await clock('12:32');
    expect(offset, contains('zwischen den Markierungen'));
    expect(offset, contains('ganz unten, dann 2 kleine Striche'));
    expect(offset, isNot(contains('32')));
    expect(offset, isNot(contains('Minuten')));
  });
  testWidgets(
    'Each story sentence has a separate German voice action with localized help',
    (tester) async {
      Messages.configure(ui: 'tr_TR', help: 'tr_TR', guardian: 'de_AT');
      addTearDown(
        () => Messages.configure(ui: 'de_AT', help: 'de_AT', guardian: 'de_AT'),
      );
      final story = MathStory.fromText(
        'Da sind drei Äpfel. Einer fällt herunter. Wie viele bleiben?',
      )!;
      await tester.pumpWidget(MaterialApp(home: MathStoryBridge(story)));
      final readers = tester.widgetList<ReadAloud>(find.byType(ReadAloud));
      expect(
        readers.where((r) => r.autoStart).single.passage,
        startsWith('Welcher Satz'),
      );
      for (final sentence in story.sentences) {
        final label = '${SpeechText.play} · $sentence';
        final node = tester.getSemantics(find.bySemanticsLabel(label));
        final attributes = node
            .getSemanticsData()
            .attributedLabel
            .attributes
            .whereType<LocaleStringAttribute>();
        expect(attributes.map((a) => a.locale), [
          const Locale('tr', 'TR'),
          const Locale('de', 'AT'),
        ]);
        expect(attributes.last.range.textInside(label), sentence);
      }
      expect(find.text(MathStoryText.foundAction), findsNothing);
    },
  );
  testWidgets(
    'Dot prompts and feedback can be spoken without reading out the answer',
    (tester) async {
      await tester.pumpWidget(const MaterialApp(home: SubitizingPage()));
      ReadAloud current() => tester
          .widgetList<ReadAloud>(find.byType(ReadAloud))
          .singleWhere((r) => r.autoStart);
      expect(current().passage, SubitizingText.smallPrompt);
      await tester.enterText(
        find.byKey(const ValueKey('subitizing-answer')),
        '7',
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text(SubitizingText.check));
      await tester.tap(find.text(SubitizingText.check));
      await tester.pumpAndSettle();
      expect(current().passage, SubitizingText.tryAgain);
    },
  );
  test('Focus mode follows the selected profile, reloads and survives encrypted transfer', () async {
    final root = await Directory.systemTemp.createTemp('lernraum-focus-');
    addTearDown(() => root.delete(recursive: true));
    const first = LearnerProfile(id: 'one', name: 'Stern', grade: 1);
    const second = LearnerProfile(id: 'two', name: 'Wolke', grade: 1);
    final vault = ReportVault(root);
    AppController restore(Checkpoints settings) => AppController.synthetic(
      ProfileStore.synthetic(root),
      vault.childWriter,
      [first, second],
      companionSettings: settings,
    );
    final app = restore(Checkpoints.synthetic(root));
    addTearDown(app.dispose);
    ProfilePreferences selected() => app.preferencesFor(app.selected!.id);
    expect(selected().focusSteps, isFalse);
    await app.savePreferences(
      first.id,
      selected().copyWith(
        focusSteps: true,
        narration: NarrationMode.manual,
        preferPiper: false,
      ),
    );
    app.select(second);
    expect(selected().focusSteps, isFalse);
    expect(selected().narration, NarrationMode.firstGrade);
    app.select(first);
    expect(selected().focusSteps, isTrue);
    final stored = Checkpoints.synthetic(root);
    await stored.load();
    final restarted = restore(stored);
    addTearDown(restarted.dispose);
    expect(restarted.preferencesFor(first.id).focusSteps, isTrue);
    expect(restarted.preferencesFor(second.id).focusSteps, isFalse);
    final blob = await Transfer.seal(
      first,
      const [],
      personalization: app.personalizationFor(first.id),
    );
    final result = await Transfer.open(blob.payload, blob.code);
    expect(result.personalization!.preferences!.toMap(), selected().toMap());
    final legacy = selected().toMap()..remove('focusSteps');
    expect(ProfilePreferences.fromTransfer(legacy).focusSteps, isFalse);
    expect(
      () => ProfilePreferences.fromTransfer({...legacy, 'focusSteps': 'yes'}),
      throwsFormatException,
    );
  });
  test(
    'Legacy profiles use grade defaults and transfers preserve speech choices',
    () {
      final raw = ProfilePreferences.defaultValues.toMap()
        ..remove('narration')
        ..remove('preferPiper');
      final legacy = ProfilePreferences.fromTransfer(raw);
      expect(legacy.narration.startsFor(1), isTrue);
      expect(legacy.narration.startsFor(2), isFalse);
      expect(legacy.preferPiper, isTrue);
      for (final mode in NarrationMode.values) {
        final choice = legacy.copyWith(narration: mode, preferPiper: false);
        final imported = ProfilePreferences.fromTransfer(choice.toMap());
        expect(imported.narration, mode);
        expect(imported.preferPiper, isFalse);
      }
      expect(
        () => ProfilePreferences.fromTransfer({...raw, 'narration': 'invalid'}),
        throwsFormatException,
      );
      expect(
        () => ProfilePreferences.fromTransfer({...raw, 'preferPiper': 1}),
        throwsFormatException,
      );
    },
  );

  test('Speak math in German while preserving times, syllables and words', () {
    expect(
      LocalSpeech.spokenText('3 − 1 = 2. 4 × 3. 10 : 2.'),
      '3 minus 1 ist gleich 2. 4 mal 3. 10 geteilt durch 2.',
    );
    expect(
      LocalSpeech.spokenText('1/4 von 12 cm. 2/3 von 9 m².'),
      'ein Viertel von 12 Zentimeter. 2 Drittel von 9 Quadratmeter.',
    );
    expect(
      LocalSpeech.spokenText('8:15 Uhr. Ha-se. Eine 2 mal aufschreiben.'),
      '8:15 Uhr. Ha-se. Eine 2 mal aufschreiben.',
    );
  });

  testWidgets(
    'The settings page offers manual narration and a German voice preview before profile creation',
    (tester) async {
      tester.view.physicalSize = const Size(320, 680);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      var value = ProfilePreferences.defaultValues;
      await tester.pumpWidget(
        MaterialApp(
          home: StatefulBuilder(
            builder: (context, change) => TextDisplayPage(
              profileScope: false,
              preferences: value,
              onChanged: (next) => change(() => value = next),
            ),
          ),
        ),
      );
      final focus = find.byKey(const ValueKey('focus-steps'));
      await tester.scrollUntilVisible(focus, 210);
      await tester.pumpAndSettle();
      await tester.tap(focus);
      await tester.pumpAndSettle();
      expect(value.focusSteps, isTrue);
      final control = find.byKey(const ValueKey(NarrationMode.manual));
      await tester.scrollUntilVisible(control, 210);
      await tester.pumpAndSettle();
      await tester.tap(control);
      await tester.pumpAndSettle();
      expect(value.narration, NarrationMode.manual);
      if (Platform.isLinux) {
        final piper = find.byKey(const ValueKey('prefer-piper'));
        await tester.scrollUntilVisible(piper, 210);
        await tester.pumpAndSettle();
        expect(tester.getRect(piper).height, lessThan(680));
        expect(piper.hitTestable(), findsOneWidget);
        await tester.tap(piper);
        await tester.pumpAndSettle();
        expect(value.preferPiper, isFalse);
      }
      await tester.scrollUntilVisible(find.byType(ReadAloud), 210);
      await tester.pumpAndSettle();
      expect(
        tester.widget<ReadAloud>(find.byType(ReadAloud)).autoStart,
        isFalse,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Automatic instructions are grade-specific, play once per attempt and yield to manual reading',
    (tester) async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      final said = <String>[];
      LocalSpeech fake() => LocalSpeech(
        piper: PiperSpeech(environment: const {}),
        fallbackPlayback: () async {},
        linuxFallback: (text, slow) {
          said.add(text);
          return true;
        },
      );
      final speech = fake(), manual = fake();
      Widget app({
        int grade = 1,
        bool accessible = false,
        NarrationMode mode = NarrationMode.firstGrade,
        Object attempt = 1,
        bool show = true,
      }) => MaterialApp(
        home: Scaffold(
          body: MediaQuery(
            data: MediaQueryData(accessibleNavigation: accessible),
            child: SpeechScope(
              grade: grade,
              preferences: ProfilePreferences(narration: mode),
              child: Column(
                children: [
                  if (show)
                    ReadAloud(
                      'Zähle.',
                      autoStart: true,
                      autoKey: attempt,
                      speech: speech,
                    ),
                  ReadAloud('Apfel', speech: manual, compact: true),
                ],
              ),
            ),
          ),
        ),
      );
      Future<void> pump(Widget w) async {
        await tester.pumpWidget(w);
        await tester.pumpAndSettle();
      }

      await pump(app(grade: 2));
      expect(said, isEmpty);
      await pump(app(mode: NarrationMode.manual));
      expect(said, isEmpty);
      await pump(app(accessible: true));
      expect(said, isEmpty);
      await pump(app());
      expect(said, ['Zähle.']);
      await pump(app());
      await pump(app(show: false));
      await pump(app());
      expect(said, ['Zähle.']);
      await pump(app(attempt: 2));
      expect(said, ['Zähle.', 'Zähle.']);
      await tester.tap(find.byTooltip('${SpeechText.play} · Apfel'));
      await tester.pumpAndSettle();
      expect(said, ['Zähle.', 'Zähle.', 'Apfel']);
      // The fake voice completed synchronously. An already finished
      // instruction must not expose an active stop button.
      expect(
        tester
            .widget<IconButton>(
              find.widgetWithIcon(IconButton, Icons.stop_circle_outlined),
            )
            .onPressed,
        isNull,
      );
      expect(find.text(SpeechText.note), findsOneWidget);
      await pump(app(mode: NarrationMode.always, grade: 4, attempt: 3));
      expect(said.last, 'Zähle.');
      final before = said.length;
      final nav = tester.state<NavigatorState>(find.byType(Navigator));
      nav.push(
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: Text('Pause')),
        ),
      );
      await tester.pumpAndSettle();
      nav.pop();
      await tester.pumpAndSettle();
      expect(said, hasLength(before));
      expect(find.text(SpeechText.note), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
    skip: !Platform.isLinux,
  );
}
