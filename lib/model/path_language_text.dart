part 'path_language_text_first.dart';
part 'path_language_text_later.dart';

enum LanguageCue {
  arrow,
  audio,
  bird,
  book,
  box,
  bubble,
  chair,
  clock,
  draw,
  eye,
  flower,
  food,
  hand,
  letters,
  listen,
  magnet,
  moon,
  note,
  pencil,
  people,
  person,
  pet,
  pin,
  question,
  scissors,
  search,
  speak,
  table,
  train,
  tree,
  water,
  window,
}

final class LanguageMaterialRow {
  const LanguageMaterialRow(
    this.pieces, {
    this.heading,
    this.cue,
    this.wholeWord,
  });

  final List<String> pieces;
  final String? heading;
  final LanguageCue? cue;
  final String? wholeWord;
}

/// Source phrases and reading cues for guided German routes.
/// Route indexes are zero-based, in the order used by the lesson catalog.
abstract final class PathLanguageText {
  static const supports = <(String, int), List<LanguageMaterialRow>>{
    ..._firstGrade,
    ..._laterGrades,
  };

  static List<LanguageMaterialRow>? forRoute(String goalId, int routeIndex) =>
      supports[(goalId, routeIndex)];
}
