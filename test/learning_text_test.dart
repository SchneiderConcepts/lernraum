import 'dart:ui' show LocaleStringAttribute;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lernraum/model/help_translations.dart';
import 'package:lernraum/model/messages.dart';
import 'package:lernraum/view/learning_text.dart';

void main() {
  testWidgets(
    'Mixed profile speaks task, translated hint and fallback in their own languages',
    (tester) async {
      addTearDown(() {
        Messages.configure(ui: 'de_AT', guardian: 'de_AT', help: 'de_AT');
        HelpTranslations.loadTurkish(null);
      });
      Messages.configure(ui: 'tr_TR', guardian: 'de_AT', help: 'tr_TR');
      HelpTranslations.loadTurkish({'hint': 'İlk cümleyi oku.'});

      final translated = HelpTranslations.resolve(
        'hint',
        'Lies den ersten Satz.',
      );
      final fallback = HelpTranslations.resolve(
        'missing',
        'Achte auf den Punkt.',
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Column(
            children: [
              Semantics(
                key: const ValueKey('instruction'),
                container: true,
                child: const LearningText.instruction('Lies die Geschichte.'),
              ),
              Semantics(
                key: const ValueKey('hint'),
                container: true,
                liveRegion: true,
                child: LearningText.help(translated),
              ),
              Semantics(
                key: const ValueKey('fallback'),
                container: true,
                child: LearningText.help(fallback),
              ),
            ],
          ),
        ),
      );

      for (final (key, text, locale) in [
        ('instruction', 'Lies die Geschichte.', const Locale('de', 'AT')),
        ('hint', 'İlk cümleyi oku.', const Locale('tr', 'TR')),
        ('fallback', 'Achte auf den Punkt.', const Locale('de', 'AT')),
      ]) {
        expect(find.text(text), findsOneWidget);
        final data = tester
            .getSemantics(find.byKey(ValueKey(key)))
            .getSemanticsData();
        final attribute =
            data.attributedLabel.attributes.single as LocaleStringAttribute;
        expect(data.label, text);
        expect(attribute.locale, locale);
        expect(attribute.range, TextRange(start: 0, end: text.length));
      }
    },
  );

  testWidgets('A translated action keeps the exercise phrase in German', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Semantics(
          key: const ValueKey('action'),
          container: true,
          child: LearningText.instructionAction(
            'Der Brief kommt an.',
            actionLabel: '3. Der Brief kommt an. ifadesini kaldır',
            instruction: 'Der Brief kommt an.',
          ),
        ),
      ),
    );
    expect(find.text('Der Brief kommt an.'), findsOneWidget);
    final data = tester
        .getSemantics(find.byKey(const ValueKey('action')))
        .getSemanticsData();
    final attribute =
        data.attributedLabel.attributes.single as LocaleStringAttribute;
    expect(attribute.locale, const Locale('de', 'AT'));
    expect(attribute.range.textInside(data.label), 'Der Brief kommt an.');
  });

  test('Built-in workshop fallback keeps its own language', () {
    final help = HelpTranslations.resolve(
      'missing',
      'Önce say.',
      originalLocale: 'tr_TR',
    );
    expect(help, (text: 'Önce say.', locale: 'tr_TR'));
  });
}
