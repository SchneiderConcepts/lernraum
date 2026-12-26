final class TextPreferences {
  const TextPreferences({this.size = 100, this.line = 100, this.letter = 0});

  static const defaultValues = TextPreferences();
  static const maxSize = 150;
  static const maxLine = 160;
  static const maxLetter = 12;

  final int size;
  final int line;
  final int letter;

  factory TextPreferences.fromJson(Map<String, dynamic>? json) {
    final values = json ?? const {};
    return TextPreferences(
      size: _read(values['textSize'], 100, maxSize, 5),
      line: _read(values['lineSpacing'], 100, maxLine, 5),
      letter: _read(values['letterSpacing'], 0, maxLetter, 1),
    );
  }

  static int _read(Object? value, int min, int max, int step) {
    if (value is! num || !value.isFinite || value < min || value > max) {
      return min;
    }
    return min + ((value - min) / step).round() * step;
  }

  TextPreferences copyWith({int? size, int? line, int? letter}) =>
      TextPreferences(
        size: size ?? this.size,
        line: line ?? this.line,
        letter: letter ?? this.letter,
      );

  Map<String, int> toJson() => {
    'textSize': size,
    'lineSpacing': line,
    'letterSpacing': letter,
  };
}
