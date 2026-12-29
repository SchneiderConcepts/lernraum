part of '../discovery_tasks.dart';

_Rows _german(int grade) {
  final g = grade - 1;
  return [
    for (var i = 0; i < 5; i++) _languageRound(g, i),
    [
      _case(
        const <_Case>[
          (
            'Gruß',
            'Wie begrüßt du jemanden am Morgen?',
            'Guten Morgen!',
            'Gute Nacht!',
            'Am Anfang des Tages ist Morgen.',
            'Achte auf die Tageszeit.',
            'Was sagst du nach dem Aufstehen?',
            'Spiele die Begrüßung.',
          ),
          (
            'Fragen',
            'Welcher Satz fragt nach dem Ort?',
            'Wo ist der Ball?',
            'Wann kommst du?',
            'Wo fragt nach dem Ort.',
            'Suche das Fragewort.',
            'Wann meint die Zeit.',
            'Stelle eine Wo-Frage zu deinem Zimmer.',
          ),
          (
            'Einen Grund nennen',
            'Welches Wort passt? Ich lese, … ich neugierig bin.',
            'weil',
            'aber',
            'Weil leitet die Begründung ein.',
            'Suche einen Grund.',
            'Frage mit Warum.',
            'Begründe eine eigene Wahl.',
          ),
          (
            'Anrede',
            'Wie beginnt eine höfliche Nachricht an Frau Kern?',
            'Sehr geehrte Frau Kern,',
            'Hallo Leute!',
            'Eine persönliche Anrede nennt den Namen.',
            'An wen schreibst du?',
            'Wähle die formelle Anrede.',
            'Entwirf eine Nachricht an Frau Kern.',
          ),
        ][g],
      ),
    ],
  ];
}

List<_Task> _languageRound(int g, int i) {
  final k = g * 5 + i;
  final (noun, article, many, rhyme) = const [
    ('Hut', 'der', 'Hüte', 'Mut'),
    ('Maus', 'die', 'Mäuse', 'Haus'),
    ('Bein', 'das', 'Beine', 'Stein'),
    ('Hand', 'die', 'Hände', 'Sand'),
    ('Zug', 'der', 'Züge', 'Krug'),
    ('Rock', 'der', 'Röcke', 'Stock'),
    ('Glas', 'das', 'Gläser', 'Gras'),
    ('Kuh', 'die', 'Kühe', 'Schuh'),
    ('Topf', 'der', 'Töpfe', 'Kopf'),
    ('Bett', 'das', 'Betten', 'Brett'),
    ('Traum', 'der', 'Träume', 'Baum'),
    ('Nacht', 'die', 'Nächte', 'Macht'),
    ('Fluss', 'der', 'Flüsse', 'Kuss'),
    ('Mund', 'der', 'Münder', 'Hund'),
    ('Schloss', 'das', 'Schlösser', 'Ross'),
    ('Stadt', 'die', 'Städte', 'Blatt'),
    ('Bauch', 'der', 'Bäuche', 'Strauch'),
    ('Buch', 'das', 'Bücher', 'Tuch'),
    ('Wald', 'der', 'Wälder', 'bald'),
    ('Kleid', 'das', 'Kleider', 'Zeit'),
  ][k];
  final (who, verb, past, what, where, quality) = const [
    ('Lena', 'malt', 'malte', 'eine Sonne', 'im Hof', 'hell'),
    ('Oli', 'sucht', 'suchte', 'einen Ball', 'im Park', 'rund'),
    ('Mira', 'baut', 'baute', 'ein Haus', 'im Sand', 'klein'),
    ('Ben', 'kauft', 'kaufte', 'eine Birne', 'am Markt', 'süß'),
    ('Nina', 'sieht', 'sah', 'einen Stern', 'im Garten', 'fern'),
    ('Tim', 'liest', 'las', 'eine Geschichte', 'im Bett', 'spannend'),
    ('Sara', 'findet', 'fand', 'eine Feder', 'am Weg', 'weich'),
    ('Noah', 'pflanzt', 'pflanzte', 'eine Rose', 'im Garten', 'rot'),
    ('Rosa', 'holt', 'holte', 'ein Buch', 'in der Bücherei', 'dick'),
    ('Ari', 'trifft', 'traf', 'einen Freund', 'am Platz', 'nett'),
    ('Fatima', 'schreibt', 'schrieb', 'einen Brief', 'im Zug', 'lang'),
    ('Leo', 'fängt', 'fing', 'einen Ball', 'am Sportplatz', 'blau'),
    ('Marie', 'trägt', 'trug', 'einen Schal', 'in der Schule', 'warm'),
    ('David', 'backt', 'backte', 'ein Brot', 'in der Küche', 'knusprig'),
    ('Anja', 'hört', 'hörte', 'ein Lied', 'im Zimmer', 'leise'),
    ('Emma', 'entdeckt', 'entdeckte', 'eine Höhle', 'am Hang', 'dunkel'),
    ('Ivo', 'beobachtet', 'beobachtete', 'einen Vogel', 'am See', 'bunt'),
    ('Elif', 'erklärt', 'erklärte', 'eine Regel', 'im Turnsaal', 'wichtig'),
    ('Anton', 'zeichnet', 'zeichnete', 'einen Plan', 'im Atelier', 'genau'),
    ('Uma', 'beschreibt', 'beschrieb', 'ein Bild', 'im Museum', 'farbenfroh'),
  ][k];
  final sentence = '$who $verb $where $what.';
  final other = [
    'der',
    'die',
    'das',
  ][(['der', 'die', 'das'].indexOf(article) + 1) % 3];
  final stem = noun[0];
  final alt = stem == 'B' ? 'F' : 'B';
  final spelling = [
    'Trauhm',
    'Nachtt',
    'Flus',
    'Munt',
    'Schlos',
    'Stat',
    'Bauh',
    'Buh',
    'Walt',
    'Kleit',
  ][k % 10];
  final sentenceParts = g < 2 ? [who, verb, what] : [who, verb, '$where $what'];
  final alphabet = [noun, rhyme[0].toUpperCase() + rhyme.substring(1), who];
  // Keep the third initial distinct. Pairs like Bett/Brett need a second letter.
  if (alphabet.map((w) => w[0]).toSet().length < 3) {
    alphabet[2] = [
      'Apfel',
      'Dose',
      'Zebra',
    ].firstWhere((w) => w[0] != alphabet[0][0] && w[0] != alphabet[1][0]);
  }
  alphabet.sort();
  return [
    if (g >= 2)
      _pick(
        'Wortfamilie · $many',
        'Viele $many. Wie schreibst du die Einzahl?',
        noun,
        spelling,
        '„$noun“ und „$many“ gehören zusammen.',
        'Vergleiche die Schreibweisen.',
        'Sprich die Mehrzahl langsam.',
        'Schreibe beide Formen untereinander.',
        'Markiere die gleichen Buchstaben.',
      )
    else
      _pick(
        'Wortanfang · $noun',
        'Mit welchem Buchstaben beginnt „$noun“?',
        stem,
        alt,
        'Das Wort $noun beginnt mit $stem.',
        'Sprich den Anfang langsam.',
        'Vergleiche den ersten Buchstaben.',
        'Schreibe das Wort in die Luft.',
        'Nenne ein weiteres Wort mit $stem.',
      ),
    _pick(
      'Artikel · $noun',
      'Welches Wort passt davor? … $noun',
      article,
      other,
      'Die Wortgruppe lautet „$article $noun“.',
      'Probiere beide Begleiter.',
      'Setze die Gruppe vor „ist da“.',
      'Schreibe das Wort mit Begleiter.',
      'Bilde damit einen Satz.',
    ),
    _pick(
      'Mehrere · $noun',
      'Einmal heißt es „$noun“. Wie heißt es bei zwei?',
      many,
      noun,
      'Einzahl und Mehrzahl heißen $noun und $many.',
      'Denk dir zwei davon.',
      'Setze „viele“ vor die Wörter.',
      'Male oder schreibe die Einzahl.',
      'Stelle die Mehrzahl daneben.',
    ),
    _pick(
      'Reim · $noun',
      'Was klingt am Ende wie „$noun“?',
      rhyme,
      quality,
      '$noun und $rhyme klingen am Ende gleich.',
      'Sprich beide Wörter laut.',
      'Hör auf das Ende.',
      'Sprich das Reimpaar im Takt.',
      'Sag zwei kurze Sätze, die sich reimen.',
    ),
    _pick(
      'Genau lesen · $who',
      '$sentence Wo ist $who?',
      where,
      what,
      '„$where“ gibt den Ort an. „$what“ antwortet auf die Frage nach dem Was.',
      'Suche die Ortsangabe.',
      'Frage mit „Wo?“.',
      'Zeichne den Schauplatz.',
      'Erzähle den Satz an einem anderen Ort.',
    ),
    g < 2
        ? _pick(
            'Tunwort · $who',
            'Was tut $who? $sentence',
            verb,
            quality,
            '„$verb“ beschreibt die Handlung.',
            'Welches Wort passt nach „$who“?',
            'Suche das Wort für die Tätigkeit.',
            'Spiele die Handlung vor.',
            'Bilde einen Satz mit einem anderen Namen.',
          )
        : _pick(
            'Erzählzeit · $who',
            'Aus „$who $verb $what“ wird eine Geschichte von gestern. Welche Form steht im Präteritum?',
            past,
            verb,
            'Im Präteritum heißt es „$who $past $what“.',
            'Vergleiche die Zeitformen.',
            'Beginne mit „Gestern“.',
            'Erzähle den Satz in der Vergangenheit.',
            'Füge eine weitere Handlung hinzu.',
          ),
    _sequence(
      'Satzteile · $who',
      'Lege einen Satz. Beginne mit $who.',
      sentenceParts,
      'Nach $who steht hier „$verb“.',
      'Wer handelt?',
      'Setze das Tunwort an die zweite Stelle.',
      'Lies den Satz vor.',
      'Stelle ihn zu einer Frage um.',
    ),
    _sequence(
      'Wörterbuch · $noun',
      'Ordne diese Wörter nach dem ABC. Eines davon ist $noun.',
      alphabet,
      'Im ABC kommt ${alphabet.first} vor ${alphabet[1]} und dann ${alphabet.last}.',
      'Vergleiche die Wörter Buchstabe für Buchstabe.',
      'Sprich das ABC langsam.',
      'Schreibe die drei Wörter untereinander.',
      'Ordne ein viertes Wort dazu.',
    ),
  ];
}
