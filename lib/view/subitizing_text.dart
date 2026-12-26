import '../model/messages.dart';

abstract final class SubitizingText {
  static String _text(String key, {Map<String, Object?> values = const {}}) =>
      Messages.text('SubitizingText_$key', values: values);

  static String get open => _text('open');
  static String get title => _text('title');
  static String get small => _text('small');
  static String get grouped => _text('grouped');
  static String get smallPrompt => _text('smallPrompt');
  static String get groupPrompt => _text('groupPrompt');
  static String get cover => _text('cover');
  static String get show => _text('show');
  static String get hidden => _text('hidden');
  static String get textAlternative => _text('textAlternative');
  static String get picture => _text('picture');
  static String get dot => _text('dot');
  static String get empty => _text('empty');
  static String get answer => _text('answer');
  static String get check => _text('check');
  static String get correct => _text('correct');
  static String get tryAgain => _text('tryAgain');
  static String get next => _text('next');
  static String get leave => _text('leave');

  static String spoken(String key) =>
      Messages.text('SubitizingText_$key', channel: MessageChannel.instruction);

  static String group(int group) => _text('group', values: {'group': group});
  static String row(int row, String cells) =>
      _text('row', values: {'row': row, 'cells': cells});
}
