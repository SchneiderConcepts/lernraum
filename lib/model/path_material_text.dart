abstract final class GuidedIllustrationText {
  static const bundle = 'Eine Zehnerstange und zwei einzelne Einerwürfel.';
  static const clock =
      'Der lange Zeiger zeigt auf die Zwölf und der kurze auf die Fünf.';
  static const hundreds = 'Eine Hunderterplatte und drei einzelne Einerwürfel.';
}

/// Descriptions of the German worked examples, without the computed answer.
enum PathMaterialText {
  compare(
    'Zwei Reihen untereinander. Oben neun Punkte, unten elf. Beide beginnen links an derselben Stelle.',
  ),
  ten(
    'Zehnerfeld mit zwei Reihen. Oben fünf Punkte, unten vier Punkte und ein freier Platz. Rechts daneben drei weitere Punkte.',
  ),
  towers(
    'Zwei Türme stehen auf derselben Linie. Links sieben gleich große Bausteine, rechts fünf.',
  ),
  rows('Fünf Reihen mit je vier Punkten untereinander.'),
  columns(
    'Drei Reihen mit je sechs Kreuzen. Die Kreuze stehen genau untereinander.',
  ),
  thirds(
    'Zwei gleich lange Streifen. Der obere hat drei gleich große Teile, der untere sechs. In beiden ist der erste Teil schraffiert.',
  ),
  fifths(
    'Fünf gleich große Gruppen mit je vier Punkten. Die ersten beiden Gruppen haben einen zweiten Rahmen.',
  ),
  covered(
    'Sieben Spalten mit je drei Kästchen. Die letzte Spalte ist mit einem Kreuz abgedeckt.',
  );

  const PathMaterialText(this.description);
  final String description;
}
