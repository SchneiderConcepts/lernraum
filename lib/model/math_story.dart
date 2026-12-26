/// The role of each sentence in the curated arithmetic stories.
final class MathStory {
  const MathStory._(this.original, this.sentences);

  final String original;
  final List<String> sentences;

  int get questionIndex => sentences.length - 1;
  int get actionIndex => questionIndex - 1;

  static MathStory? fromText(String? original) {
    if (original == null) return null;
    final sentences = original.trim().split(RegExp(r'(?<=[.!?])\s+'));
    if (sentences.length < 2 ||
        sentences
            .take(sentences.length - 1)
            .any((text) => text.endsWith('?')) ||
        !sentences.last.endsWith('?')) {
      return null;
    }
    return MathStory._(original, List.unmodifiable(sentences));
  }
}
