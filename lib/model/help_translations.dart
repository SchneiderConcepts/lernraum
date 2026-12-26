import 'messages.dart';

typedef LocalizedHelp = ({String text, String locale});

/// The offline Turkish hints are supplemental to the German lesson content.
abstract final class HelpTranslations {
  static Map<String, String> _turkish = const {};

  static void loadTurkish(Object? catalog) {
    _turkish = {
      if (catalog case final Map<String, dynamic> entries)
        for (final entry in entries.entries)
          if (entry.value case final String hint when hint.trim().isNotEmpty)
            entry.key: hint.trim(),
    };
  }

  static String text(String key, String original, {String? fallbackKey}) =>
      resolve(key, original, fallbackKey: fallbackKey).text;

  static LocalizedHelp resolve(
    String key,
    String original, {
    String? fallbackKey,
    String originalLocale = 'de_AT',
  }) {
    if ((_turkish[key] ?? _turkish[fallbackKey]) case final translation?
        when Messages.help == 'tr_TR') {
      return (text: translation, locale: 'tr_TR');
    }
    return (text: original, locale: originalLocale);
  }
}
