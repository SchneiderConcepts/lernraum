part 'math_guide_early.dart';
part 'math_guide_later.dart';

/// Data for the German worked examples. Figures represent only the givens.
/// Numerical work that depends on place or order uses aligned step cards.
enum GuideFigure {
  animals,
  baskets,
  balance,
  cards,
  cube,
  cylinder,
  dial,
  dots,
  frame,
  grid,
  groups,
  hands,
  heart,
  join,
  jumps,
  layers,
  mirror,
  net,
  objects,
  parallel,
  path,
  pattern,
  pens,
  pour,
  quarters,
  roll,
  rows,
  square,
  stars,
  strips,
  take,
  ticks,
  up,
  vessel,
}

final class MathGuide {
  const MathGuide(
    this.title,
    this.description,
    this.figure,
    this.values,
    this.steps,
  );

  final String title, description;
  final GuideFigure figure;
  final List<int> values;
  final List<List<String>> steps;

  static const all = <(String, int), MathGuide>{
    ..._earlyGuides,
    ..._laterGuides,
  };
}
