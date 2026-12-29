part of '../discovery_tasks.dart';

_Rows _math(int grade) {
  final g = grade - 1;
  return [for (var i = 0; i < 6; i++) _mathRound(g, i)];
}

List<_Task> _mathRound(int g, int i) {
  final item = ['Perlen', 'Bücher', 'Murmeln', 'Stifte', 'Marken', 'Steine'][i];
  final small = [2, 3, 5, 4, 6, 7][i];
  final a = [5 + i, 18 + 5 * i, 135 + 36 * i, 1250 + 205 * i][g];
  final b = [small, 9 + small, 28 + 9 * small, 250 + 25 * small][g];
  final jump = [1, 5, 12, 25][g];
  final n = [3 + i, 15 + 2 * i, 32 + 3 * i, 54 + 5 * i][g];
  final part = [1 + i % 3, 6 + i, 12 + 2 * i, 19 + 3 * i][g];
  final price = [2, 4, 6, 9][g];
  final pieces = i + 2;
  final budget = [15, 40, 60, 90][g];
  final hours = 1 + i % 3;
  final cost = g == 0 ? small : price * pieces;
  final shape = g == 0
      ? ['Dreieck', 'Quadrat', 'Rechteck', 'Dreieck', 'Quadrat', 'Rechteck'][i]
      : ['Dreieck', 'Quadrat', 'Fünfeck', 'Sechseck', 'Achteck', 'Zehneck'][i];
  final corners = g == 0 ? [3, 4, 4, 3, 4, 4][i] : [3, 4, 5, 6, 8, 10][i];
  final copies = g == 0 && i >= 3 ? 2 : [1, 2, 4, 7][g];
  final start = [2, 10, 60, 100][g] + i * jump;
  final units = ['Schritte', 'cm', 'm', 'km'][g];
  final lane = [2, 7, 9, 12][g];
  final distance = lane * pieces;
  final time = [2, 5, 10, 15][g];
  final begin = [7, 9, 11, 13, 15, 17][i];
  final minutes = time * (i + 1);
  final topic = ['Hefte', 'Stifte', 'Blöcke', 'Bücher', 'Mappen', 'Pinsel'][i];
  return [
    _pick(
      'Sammlung · $item',
      'Du hast $a $item und bekommst $b dazu. Wie viele sind es?',
      '${a + b}',
      '${a - b}',
      '$a + $b = ${a + b}. Dazu heißt, die Menge wächst.',
      'Wird es mehr oder weniger?',
      'Beginne bei $a und zähle $b weiter.',
      'Zeichne zwei Felder für die Mengen.',
      'Nimm die zweite Menge wieder weg.',
    ),
    _amount(
      'Lücke · $item',
      'Von $n Stück fehlen noch $part. Wie viele $item hast du schon?',
      n - part,
      'Du brauchst insgesamt $n. $n − $part = ${n - part}.',
      'Was hast du schon?',
      'Ziehe $part von $n ab.',
      'Zeichne einen Streifen für alle $n Stück.',
      'Markiere, was fehlt.',
    ),
    _sequence(
      'Sprünge ab $start',
      'Starte bei $start. Zähle immer $jump weiter. Ordne die Zahlen.',
      [for (var k = 1; k <= 3; k++) '${start + k * jump}'],
      'Nach jedem Sprung kommen $jump dazu. Der letzte Punkt ist ${start + 3 * jump}.',
      'Suche die kleinste Zahl.',
      'Rechne zuerst $start plus $jump.',
      'Markiere die vier Zahlen auf einer Linie.',
      'Springe in Gedanken zurück zum Start.',
    ),
    _amount(
      'Einkauf · $topic',
      g == 0
          ? 'Du hast $budget Euro. Du zahlst $cost Euro. Wie viel bleibt?'
          : 'Du hast $budget Euro. Du kaufst $pieces $topic zu je $price Euro. Wie viel Euro bleiben?',
      budget - cost,
      'Du zahlst $cost Euro. Von $budget Euro bleiben ${budget - cost} Euro.',
      'Wie viel gibst du aus?',
      'Ziehe den Kaufpreis vom Geld ab.',
      'Zeichne einen Kassazettel.',
      'Zähle Preis und Restgeld zusammen.',
    ),
    _amount(
      'Ecken · $shape${copies == 1 ? '' : ' auf $copies Karten'}',
      g == 0
          ? (i < 3
                ? 'Du zeichnest ein $shape. Wie viele Ecken zählst du?'
                : 'Du zeichnest ein $shape und noch ein $shape. Wie viele Ecken zählst du zusammen?')
          : 'Auf $copies Karten ist je ein $shape. Wie viele Ecken sind es zusammen?',
      corners * copies,
      g == 0
          ? (copies == 1
                ? 'Die Form hat $corners Ecken.'
                : '$corners und $corners sind ${2 * corners} Ecken.')
          : 'Die Form hat $corners Ecken. $copies mal $corners ergibt ${copies * corners}.',
      'Zähle zuerst bei einer Form.',
      'Fahre am Rand entlang.',
      'Zeichne die Form.',
      'Markiere den Startpunkt und zähle einmal rundherum.',
    ),
    _both(
      'Strecken · $distance $units',
      'Welche zwei Rechnungen ergeben die Länge $distance $units?',
      '$lane + ${distance - lane}',
      '${distance + 2} − 2',
      '${distance + 2} − 1',
      'Die beiden passenden Rechnungen ergeben $distance. Beim Abziehen von 1 bleibt eins zu viel.',
      'Prüfe jede Rechnung einzeln.',
      'Bei plus 2 musst du auch 2 zurückgehen.',
      'Zeichne eine Strecke mit zwei Teilen.',
      'Beschrifte die beiden Teile und die ganze Strecke.',
    ),
    if (g == 0)
      _amount(
        'Uhr · ${7 + i % 4} plus $hours',
        'Es ist ${7 + i % 4} Uhr. Welche Stunde zeigt die Uhr $hours ${hours == 1 ? 'Stunde' : 'Stunden'} später?',
        7 + i % 4 + hours,
        'Der kleine Zeiger geht $hours ${hours == 1 ? 'Zahl' : 'Zahlen'} weiter.',
        'Schau auf den kleinen Zeiger.',
        'Zähle auf der Uhr weiter.',
        'Male eine Uhr.',
        'Zeige die neue Zeit.',
      )
    else
      _pick(
        'Uhr · $begin Uhr',
        'Start um $begin Uhr. Wie spät ist es $minutes Minuten später?',
        '${begin + minutes ~/ 60}:${(minutes % 60).toString().padLeft(2, '0')} Uhr',
        '${begin + minutes ~/ 60 + 1}:${(minutes % 60).toString().padLeft(2, '0')} Uhr',
        '60 Minuten sind eine Stunde. Hier vergehen ${minutes ~/ 60} ganze Stunden und ${minutes % 60} Minuten.',
        'Beginne bei der vollen Stunde.',
        'Zähle die Minuten ab der Startzeit.',
        'Zeichne die Startzeit auf einer Uhr.',
        'Zeige mit dem Finger, wie weit der Minutenzeiger wandert.',
      ),
  ];
}
