import 'package:flutter/material.dart';

import '../model/text_preferences.dart';

class DisplayTypography extends InheritedWidget {
  const DisplayTypography({
    required this.preferences,
    required super.child,
    super.key,
  });

  final TextPreferences preferences;

  static TextPreferences of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<DisplayTypography>()
          ?.preferences ??
      TextPreferences.defaultValues;

  @override
  bool updateShouldNotify(DisplayTypography oldWidget) =>
      oldWidget.preferences != preferences;

  static TextStyle? readable(BuildContext context) => _adjust(
    Theme.of(context).textTheme.bodyLarge?.copyWith(
      fontSize: 21,
      height: 1.65,
      letterSpacing: .5,
      wordSpacing: 2,
    ),
    of(context),
  );

  static TextTheme adjustTheme(TextTheme theme, TextPreferences preferences) {
    TextStyle? adjust(TextStyle? style) => _adjust(style, preferences);
    return TextTheme(
      displayLarge: adjust(theme.displayLarge),
      displayMedium: adjust(theme.displayMedium),
      displaySmall: adjust(theme.displaySmall),
      headlineLarge: adjust(theme.headlineLarge),
      headlineMedium: adjust(theme.headlineMedium),
      headlineSmall: adjust(theme.headlineSmall),
      titleLarge: adjust(theme.titleLarge),
      titleMedium: adjust(theme.titleMedium),
      titleSmall: adjust(theme.titleSmall),
      bodyLarge: adjust(theme.bodyLarge),
      bodyMedium: adjust(theme.bodyMedium),
      bodySmall: adjust(theme.bodySmall),
      labelLarge: adjust(theme.labelLarge),
      labelMedium: adjust(theme.labelMedium),
      labelSmall: adjust(theme.labelSmall),
    );
  }

  static TextStyle? _adjust(TextStyle? style, TextPreferences preferences) =>
      style?.copyWith(
        height: preferences.line == 100
            ? style.height
            : (style.height ?? 1) * preferences.line / 100,
        letterSpacing: preferences.letter == 0
            ? style.letterSpacing
            : (style.letterSpacing ?? 0) +
                  (style.fontSize ?? 14) * preferences.letter / 100,
      );

  static TextScaler scale(TextScaler system, TextPreferences preferences) =>
      preferences.size == 100
      ? system
      : _DisplayTextScaler(system, preferences.size / 100);
}

final class _DisplayTextScaler extends TextScaler {
  const _DisplayTextScaler(this.system, this.factor);

  final TextScaler system;
  final double factor;

  @override
  double scale(double fontSize) => system.scale(fontSize) * factor;

  @override
  double get textScaleFactor => scale(14) / 14;

  @override
  bool operator ==(Object other) =>
      other is _DisplayTextScaler &&
      system == other.system &&
      factor == other.factor;

  @override
  int get hashCode => Object.hash(system, factor);
}
