import 'language_foundations.dart';

/// Extra listening and language exercises, grouped by reading stage.
abstract final class FoundationVariety {
  static Iterable<FoundationExercise> more(
    FoundationTopic topic,
    bool early,
  ) sync* {
    final rows = switch (topic) {
      FoundationTopic.syllables => early ? _clap : _long,
      FoundationTopic.sounds => early ? _sounds : _otherSounds,
      FoundationTopic.wordFamilies => early ? _families : _moreFamilies,
      FoundationTopic.listening => early ? _listen : _moreListening,
    };
    for (final (i, row) in rows.indexed) {
      final parts = row.split('|');
      final word = parts.first;
      final syllables = word.split('-');
      final whole = syllables.join();
      final clapping = topic == FoundationTopic.syllables;
      final listening = topic == FoundationTopic.listening;
      final sound = topic == FoundationTopic.sounds;
      final answer = clapping ? '${syllables.length}' : parts[1];
      final choices = clapping
          ? [
              for (
                var n = syllables.length <= 2 ? 1 : syllables.length - 2;
                n <= (syllables.length <= 2 ? 3 : syllables.length);
                n++
              )
                '$n',
            ]
          : [answer, parts[2], parts[3]];
      final index = [1, 2, 0, 2, 1, 0, 0, 2][i];
      if (!choices.remove(answer)) throw StateError(row);
      choices.insert(index, answer);
      yield FoundationExercise(
        id: 'practice-${topic.name}-${early ? 'a' : 'b'}-$i',
        topic: topic,
        instruction: switch (topic) {
          FoundationTopic.syllables =>
            'Sprich das Wort langsam und klatsche mit.',
          FoundationTopic.sounds => 'Hör auf den ersten Laut.',
          FoundationTopic.wordFamilies => 'Suche ein verwandtes Wort.',
          FoundationTopic.listening => 'Hör genau zu. Du kannst auch mitlesen.',
        },
        passage: whole,
        cards: [(text: whole, picture: null)],
        question: clapping
            ? 'Wie oft klatschst du bei „$whole“?'
            : listening
            ? parts[4]
            : sound
            ? 'Welches Wort beginnt so wie „$word“?'
            : 'Welches Wort gehört zur Wortfamilie von „$word“?',
        options: choices,
        answerIndex: index,
        hint: clapping
            ? 'Klopfe beim Sprechen langsam auf den Tisch. Zähle jedes Klopfen.'
            : listening
            ? parts[5]
            : sound
            ? 'Sag erst „$word“ und dann die anderen Wörter. Hör nur auf den Anfang.'
            : 'Suche den Wortteil, der in beiden Wörtern steckt und das Gleiche bedeutet.',
        explanation: clapping
            ? 'So klingt es beim Klatschen: ${syllables.join(' – ')}.'
            : listening
            ? parts[6]
            : sound
            ? '„$word“ und „$answer“ fangen mit demselben Laut an.'
            : '„$word“ und „$answer“ sind verwandt. ${parts[4]}',
      );
    }
  }

  static const _clap = [
    'Bus',
    'Ba-na-ne',
    'Ha-se',
    'Ro-bo-ter',
    'Brot',
    'Sa-la-mi',
    'Ta-sche',
    'En-te',
  ];
  static const _long = [
    'Ka-me-ra',
    'Lo-ko-mo-ti-ve',
    'Re-gen-bo-gen',
    'A-na-nas',
    'Schnee',
    'Ge-mü-se',
    'Feu-er-wehr',
    'Mo-tor-rad',
  ];
  static const _sounds = [
    'Maus|Mond|Haus|Boot',
    'Sonne|Seil|Ball|Hut',
    'Lampe|Löwe|Dose|Tasse',
    'Nase|Nuss|Mund|Fisch',
    'Fisch|Feder|Tisch|Regen',
    'Dose|Dach|Zug|Rose',
    'Hase|Hut|Wald|Apfel',
    'Regen|Rad|Buch|Ente',
  ];
  static const _otherSounds = [
    'Schnee|Schiff|Sonne|Ziege',
    'Wiese|Wolke|Vogel|Blitz',
    'Fahne|Vogel|Wasser|Pferd',
    'Zange|Zitrone|Sessel|Schirm',
    'Koffer|Kiste|Garten|Paket',
    'Blatt|Besen|Platz|Dach',
    'Pfeil|Pfote|Fenster|Ball',
    'Eule|Äuglein|Auto|Erde',
  ];
  static const _families = [
    'malen|Maler|Stift|Farbe|Ein Maler malt.',
    'spielen|Spielplatz|Wiese|Ball|Am Spielplatz kannst du spielen.',
    'lesen|Lesebuch|Heft|Seite|In einem Lesebuch kannst du lesen.',
    'fahren|Fahrrad|Bus|Weg|Mit dem Fahrrad kannst du fahren.',
    'schreiben|Schreibheft|Brief|Papier|Ins Schreibheft kannst du schreiben.',
    'kochen|Kochtopf|Suppe|Löffel|Im Kochtopf kannst du kochen.',
    'tanzen|Tanz|Lied|Musik|Wer tanzt, macht einen Tanz.',
    'bauen|Baustelle|Haus|Ziegel|Auf der Baustelle wird gebaut.',
  ];
  static const _moreFamilies = [
    'laufen|Läuferin|Turnschuh|Sportfest|Eine Läuferin läuft.',
    'fliegen|Flugzeug|Wolke|Himmel|Ein Flugzeug fliegt.',
    'Wald|Wäldchen|Baum|Wiese|Ein Wäldchen ist ein kleiner Wald.',
    'lesen|Vorleserin|Bücherei|Seite|Eine Vorleserin liest vor.',
    'Haus|Häuschen|Dach|Wohnung|Ein Häuschen ist ein kleines Haus.',
    'kühlen|Kühlschrank|Winter|Eis|Im Kühlschrank bleibt das Essen kühl.',
    'Wasser|bewässern|Garten|Regen|Beim Bewässern verteilst du Wasser.',
    'tragen|Träger|Rucksack|Koffer|Ein Träger trägt etwas.',
  ];
  static const _listen = [
    'Mia hat einen roten Ball. Der blaue Ball gehört Leo.|Rot|Blau|Grün|Welche Farbe hat Mias Ball?|Hör auf den Namen Mia.|Mias Ball ist rot.',
    'Oma stellt die Vase ans Fenster. Eine Rose kommt hinein.|Eine Rose|Ein Blatt|Eine Feder|Was steckt in der Vase?|Achte auf den zweiten Satz.|Oma steckt eine Rose hinein.',
    'Am Morgen regnet es. Zu Mittag scheint die Sonne.|Zu Mittag|Am Abend|Am Morgen|Wann scheint die Sonne?|Was kommt nach dem Regen?|Zu Mittag scheint die Sonne.',
    'Eine Katze schläft im Korb. Ein Hund liegt daneben.|Die Katze|Der Hund|Der Hase|Wer schläft im Korb?|Wer ist im Korb und wer daneben?|Die Katze liegt im Korb.',
    'Amir malt einen Berg. Oben malt er Schnee.|Schnee|Einen Baum|Ein Haus|Was malt Amir oben auf den Berg?|Hör auf das Wort oben.|Oben liegt Schnee.',
    'Nina putzt die Zähne. Dann liest sie ein Buch.|Lesen|Essen|Singen|Was macht Nina nach dem Zähneputzen?|Was passiert nach dem Wort dann?|Nina liest ein Buch.',
    'Das gelbe Boot fährt los. Am Ufer bleibt ein rotes Boot.|Das rote|Das gelbe|Das blaue|Welches Boot bleibt am Ufer?|Welches Boot fährt nicht los?|Das rote Boot bleibt am Ufer.',
    'Im Garten hüpft ein Frosch. Dann springt er in den Teich.|In den Teich|Ins Haus|Auf den Baum|Wohin springt der Frosch zuletzt?|Hör auf den letzten Satz.|Er springt in den Teich.',
  ];
  static const _moreListening = [
    'Vor dem Turnen holt Jo die Bälle. Erst nach dem Turnen räumt er die Matten weg.|Die Bälle holen|Die Matten wegräumen|Die Halle verlassen|Was tut Jo vor dem Turnen?|Unterscheide vor und nach.|Jo holt zuerst die Bälle.',
    'Am Montag ist die Bücherei geschlossen. Die Klasse kommt deshalb einen Tag später.|Am Dienstag|Am Sonntag|Am Mittwoch|Wann besucht die Klasse die Bücherei?|Zähle ab Montag einen Tag weiter.|Der Tag nach Montag ist Dienstag.',
    'Ein Windstoß weht das Blatt vom Tisch. Mila legt einen Stein auf das nächste Blatt.|Damit es liegen bleibt|Damit es trocknet|Damit es bunt wird|Warum nimmt Mila den Stein?|Was ist mit dem ersten Blatt passiert?|Der Stein hält das Blatt fest.',
    'Der Bus hält zuerst beim Markt, dann beim Park und zuletzt am Bahnhof.|Beim Park|Beim Markt|Am Bahnhof|Wo hält er direkt nach dem Markt?|Hör auf die mittlere Station.|Nach dem Markt kommt der Park.',
    'Lea bringt Brot und Käse mit. Sam hat die Äpfel schon eingepackt. Wasser gibt es vor Ort.|Die Äpfel|Das Brot|Das Wasser|Was hat Sam eingepackt?|Achte auf den Namen Sam.|Sam hat die Äpfel eingepackt.',
    'Für den Ausflug war der Wald geplant. Nach dem Sturm bleibt der Weg gesperrt. Die Klasse besucht das Museum.|Ins Museum|In den Wald|Ins Kino|Wohin geht die Klasse tatsächlich?|Was ändert sich nach dem Sturm?|Die Klasse besucht das Museum.',
    'Der Hund hört den Schlüssel schon, bevor die Tür aufgeht. Er läuft zur Tür und wedelt mit dem Schwanz.|Den Schlüssel|Die Klingel|Ein Lied|Was hört der Hund zuerst?|Was hört er vor dem Öffnen der Tür?|Der Hund hört den Schlüssel.',
    'Die Vorstellung beginnt um vier Uhr. Der Einlass ist eine halbe Stunde davor.|Um halb vier|Um vier|Um halb fünf|Ab wann darf man hinein?|Gehe von vier Uhr eine halbe Stunde zurück.|Eine halbe Stunde vor vier ist halb vier.',
  ];
}
