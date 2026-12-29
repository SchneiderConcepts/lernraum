import 'dart:ui' show LocaleStringAttribute;

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

import '../model/help_translations.dart';
import '../model/messages.dart';

/// Adds a language attribute to the text read by assistive technology while
/// preserving the surrounding control's role, gestures and focus order.
class LearningText extends StatelessWidget {
  const LearningText(this.text, {required this.locale, super.key, this.style});

  const LearningText.instruction(this.text, {super.key, this.style})
    : locale = 'de_AT';

  LearningText.help(LocalizedHelp help, {super.key})
    : text = help.text,
      locale = help.locale,
      style = null;

  LearningText.selectedHelp(this.text, {super.key, this.style})
    : locale = Messages.help;

  final String text;
  final String locale;
  final TextStyle? style;

  static Locale language(String locale) => switch (locale) {
    'en_GB' => const Locale('en', 'GB'),
    'tr_TR' => const Locale('tr', 'TR'),
    _ => const Locale('de', 'AT'),
  };

  static AttributedString instructionLabel(String text) =>
      _instructionPart(text, 0, text);

  static Widget instructionAction(
    String text, {
    required String actionLabel,
    required String instruction,
  }) => Semantics(
    attributedLabel: _instructionPart(
      actionLabel,
      actionLabel.indexOf(instruction),
      instruction,
    ),
    excludeSemantics: true,
    child: Text(text),
  );

  static AttributedString _instructionPart(
    String label,
    int start,
    String instruction,
  ) => AttributedString(
    label,
    attributes: [
      if (start >= 0 && instruction.isNotEmpty)
        LocaleStringAttribute(
          locale: const Locale('de', 'AT'),
          range: TextRange(start: start, end: start + instruction.length),
        ),
    ],
  );

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(text: text, locale: language(locale)),
    style: style,
  );
}
