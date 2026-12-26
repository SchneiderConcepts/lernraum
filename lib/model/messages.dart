import 'messages_de_at.g.dart';
import 'messages_tr_tr.g.dart';

enum MessageChannel { ui, guardian, help, instruction }

/// Selects bundled interface copy independently of the language of instruction.
abstract final class Messages {
  static const _defaultLocale = 'de_AT';
  static String _ui = _defaultLocale;
  static String _guardian = _defaultLocale;
  static String _help = _defaultLocale;

  static String get ui => _ui;
  static String get help => _help;

  static final _placeholder = RegExp(r'\{([a-zA-Z][a-zA-Z0-9_]*)\}');

  static void configure({
    required String ui,
    required String guardian,
    required String help,
  }) {
    _ui = _supported(ui);
    _guardian = _supported(guardian);
    _help = _supported(help);
  }

  static String text(
    String key, {
    Map<String, Object?> values = const {},
    MessageChannel channel = MessageChannel.ui,
  }) {
    final locale = switch (channel) {
      MessageChannel.ui => _ui,
      MessageChannel.guardian => _guardian,
      MessageChannel.help => _help,
      MessageChannel.instruction => _defaultLocale,
    };
    final localized = locale == 'tr_TR' ? messagesTrTr[key] : null;
    final value = localized ?? messagesDeAt[key] ?? key;
    if (values.isEmpty) return value;
    return value.replaceAllMapped(_placeholder, (match) {
      final name = match[1];
      return values.containsKey(name) ? '${values[name]}' : match[0]!;
    });
  }

  static String _supported(String locale) => switch (locale) {
    'tr_TR' || 'tr-TR' || 'tr' => 'tr_TR',
    _ => _defaultLocale,
  };
}
