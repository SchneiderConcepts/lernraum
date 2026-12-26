enum FoundationTopic { sounds, syllables, wordFamilies, listening }

enum FoundationPicture {
  home,
  door,
  chair,
  umbrella,
  tree,
  clock,
  book,
  bicycle,
  note,
}

typedef FoundationCard = ({String text, FoundationPicture? picture});

final class FoundationExercise {
  const FoundationExercise({
    required this.id,
    required this.topic,
    required this.instruction,
    required this.passage,
    required this.cards,
    required this.question,
    required this.options,
    required this.answerIndex,
    required this.hint,
    required this.explanation,
  });

  final String id;
  final FoundationTopic topic;
  final String instruction;
  final String passage;
  final List<FoundationCard> cards;
  final String question;
  final List<String> options;
  final int answerIndex;
  final String hint;
  final String explanation;

  bool accepts(int index) => index >= 0 && index < options.length;

  bool isCorrect(int index) => accepts(index) && index == answerIndex;
}
