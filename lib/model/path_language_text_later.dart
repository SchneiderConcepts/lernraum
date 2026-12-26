part of 'path_language_text.dart';

const _laterGrades = <(String, int), List<LanguageMaterialRow>>{
  ('D2.01', 0): [
    LanguageMaterialRow(
      ["Deine Stifte sind auf dem Boden."],
      heading: "Die Lage",
      cue: LanguageCue.pencil,
    ),
    LanguageMaterialRow(
      ["„Ich bin …“"],
      heading: "Dein Gefühl",
      cue: LanguageCue.person,
    ),
    LanguageMaterialRow(
      ["„Kannst du …?“"],
      heading: "Deine Bitte",
      cue: LanguageCue.speak,
    ),
  ],
  ('D2.01', 1): [
    LanguageMaterialRow(
      ["„Für unser Plakat wünsche ich mir einen grünen Rand.“"],
      heading: "Ein Kind schlägt vor",
      cue: LanguageCue.speak,
    ),
    LanguageMaterialRow(
      ["„Habe ich dich richtig verstanden? Du …“"],
      heading: "Du fragst nach",
      cue: LanguageCue.listen,
    ),
  ],
  ('D2.02', 0): [
    LanguageMaterialRow(
      ["„Der Becher ist voll.“"],
      heading: "Ein Satz zum Vorlesen",
      cue: LanguageCue.water,
    ),
    LanguageMaterialRow(
      ["Sprich den Satz zweimal und betone jedes Mal ein anderes Wort."],
      heading: "Zum Ausprobieren",
      cue: LanguageCue.speak,
    ),
  ],
  ('D2.02', 1): [
    LanguageMaterialRow(
      ["Zuerst waschen wir die Birnen.", "Danach schneiden wir sie."],
      heading: "Zwei Schritte",
      cue: LanguageCue.food,
    ),
    LanguageMaterialRow([
      "Mach dort eine kurze Pause, wo ein Schritt fertig ist.",
    ], heading: "Stimme"),
  ],
  ('D2.03', 0): [
    LanguageMaterialRow([
      "Nach dem Läuten",
      "geht die Gruppe",
      "in den Turnsaal.",
    ]),
  ],
  ('D2.03', 1): [
    LanguageMaterialRow(
      ["Besuch: Tierpark", "Treffen: am Tor", "Einpacken: Trinkflasche"],
      heading: "Aushang",
      cue: LanguageCue.note,
    ),
  ],
  ('D2.04', 0): [
    LanguageMaterialRow(
      ["Hält sich die Ohren zu.", "Weicht zurück."],
      heading: "Was macht Eda?",
      cue: LanguageCue.person,
    ),
    LanguageMaterialRow(
      ["Ein Mixer."],
      heading: "Was ist in der Nähe?",
      cue: LanguageCue.box,
    ),
  ],
  ('D2.04', 1): [
    LanguageMaterialRow(
      ["Tierkartei", "Erfundene Tiergeschichte"],
      heading: "Zwei Fundstellen",
      cue: LanguageCue.book,
    ),
    LanguageMaterialRow(
      ["Eine Auskunft über das Alter von Tieren."],
      heading: "Deine Suchfrage",
      cue: LanguageCue.search,
    ),
  ],
  ('D2.05', 0): [
    LanguageMaterialRow(
      ["Ein Spielteil fehlt."],
      heading: "Unsere Gruppe",
      cue: LanguageCue.people,
    ),
    LanguageMaterialRow(
      ["Was können wir uns ausborgen?"],
      heading: "Andere Gruppe",
      cue: LanguageCue.speak,
    ),
  ],
  ('D2.05', 1): [
    LanguageMaterialRow(["Ein Kind"], heading: "Wer?", cue: LanguageCue.person),
    LanguageMaterialRow(
      ["Beim Blumentopf"],
      heading: "Wo?",
      cue: LanguageCue.window,
    ),
    LanguageMaterialRow(
      ["Es klopft."],
      heading: "Was geschieht?",
      cue: LanguageCue.listen,
    ),
  ],
  ('D2.06', 0): [
    LanguageMaterialRow(
      ["„Ich habe dein Heft in den Kasten gelegt.“"],
      heading: "Auf dem Zettel",
      cue: LanguageCue.note,
    ),
    LanguageMaterialRow(
      ["Kasten neben der Tür", "Kasten beim Fenster"],
      heading: "Im Raum",
      cue: LanguageCue.box,
    ),
  ],
  ('D2.06', 1): [
    LanguageMaterialRow(
      ["der Film beginnt wir setzen uns"],
      heading: "Zum Vorlesen",
      cue: LanguageCue.speak,
    ),
    LanguageMaterialRow([
      "Wo endet der erste Gedanke?",
    ], heading: "Beim Prüfen"),
  ],
  ('D2.07', 0): [
    LanguageMaterialRow(
      ["B", "b"],
      heading: "Zwei Buchstaben",
      cue: LanguageCue.pencil,
    ),
    LanguageMaterialRow(["Brot"], heading: "Übungswort"),
  ],
  ('D2.07', 1): [
    LanguageMaterialRow(
      ["Schau auf die Stelle nach dem W."],
      heading: "Vorlage zur Wiese ansehen",
      cue: LanguageCue.eye,
    ),
    LanguageMaterialRow(
      ["Schreibe zuerst aus dem Kopf."],
      heading: "Abdecken und prüfen",
      cue: LanguageCue.hand,
    ),
  ],
  ('D2.08', 0): [
    LanguageMaterialRow(
      ["Regenjacke"],
      heading: "Ein langes Wort",
      cue: LanguageCue.letters,
    ),
    LanguageMaterialRow([
      "Zuerst das Wetter.",
      "Danach ein Kleidungsstück.",
    ], heading: "Suche die Naht."),
  ],
  ('D2.08', 1): [
    LanguageMaterialRow(["Ta", "nne"], wholeWord: "Tanne"),
    LanguageMaterialRow(["Ta", "sse"], wholeWord: "Tasse"),
  ],
  ('D2.09', 0): [
    LanguageMaterialRow(
      ["tanzen", "Tanzschuh", "Tanzgruppe"],
      heading: "Drei Wörter zum Vergleichen",
      cue: LanguageCue.letters,
    ),
    LanguageMaterialRow([
      "Markiere für dich, was in allen drei Wörtern vorkommt.",
    ], heading: "Zum Auffinden"),
  ],
  ('D2.09', 1): [
    LanguageMaterialRow(
      ["„einpacken“", "„auspacken“"],
      heading: "Zwei Wortformen",
      cue: LanguageCue.box,
    ),
    LanguageMaterialRow([
      "Das Buch kommt wohin?",
      "Das Buch kommt woher?",
    ], heading: "Zum Vergleichen"),
  ],
  ('D2.10', 0): [
    LanguageMaterialRow([
      "„Du kommst mit.“",
      "„Kommst du mit?“",
    ], heading: "Sprich beide Sätze."),
    LanguageMaterialRow(
      ["Bei welchem Satz wartest du auf eine Antwort?"],
      heading: "Hör auf die Stimme.",
      cue: LanguageCue.listen,
    ),
  ],
  ('D2.10', 1): [
    LanguageMaterialRow(["Der schwere Sack fällt."], heading: "Lesestreifen"),
    LanguageMaterialRow(
      ["Wer oder was?", "Wie ist er?", "Was tut er?"],
      heading: "Zum Fragen",
      cue: LanguageCue.search,
    ),
  ],
  ('D3.01', 0): [
    LanguageMaterialRow(
      [
        "Am Mittwoch besuchen wir die Feuerwehr.",
        "Wir treffen uns um neun Uhr vor der Schule.",
      ],
      heading: "Zum Zuhören",
      cue: LanguageCue.listen,
    ),
    LanguageMaterialRow(["Tag", "Zeit", "Treffpunkt"], heading: "Zum Merken"),
  ],
  ('D3.01', 1): [
    LanguageMaterialRow(
      ["„Leg das Material dorthin.“"],
      heading: "Auftrag",
      cue: LanguageCue.listen,
    ),
    LanguageMaterialRow(
      ["Der Gegenstand ist klar.", "Der Platz ist noch unklar."],
      heading: "Was bleibt offen?",
      cue: LanguageCue.question,
    ),
  ],
  ('D3.02', 0): [
    LanguageMaterialRow(
      ["Ein Freund", "Bekannt"],
      heading: "Gespräch 1",
      cue: LanguageCue.person,
    ),
    LanguageMaterialRow(
      ["Eine Kursleiterin", "Noch unbekannt"],
      heading: "Gespräch 2",
      cue: LanguageCue.person,
    ),
    LanguageMaterialRow([
      "Eine Bastelvorlage finden.",
    ], heading: "Dein Anliegen"),
  ],
  ('D3.02', 1): [
    LanguageMaterialRow(
      ["Ein Magnet", "Eine Büroklammer"],
      heading: "Vorführung",
      cue: LanguageCue.magnet,
    ),
    LanguageMaterialRow(
      ["Was wird das Publikum gleich sehen?"],
      heading: "Für den Einstieg",
      cue: LanguageCue.speak,
    ),
  ],
  ('D3.03', 0): [
    LanguageMaterialRow(["Bühne"], heading: "Treffpunkt", cue: LanguageCue.pin),
    LanguageMaterialRow(
      ["Eine Stunde"],
      heading: "Dauer",
      cue: LanguageCue.clock,
    ),
    LanguageMaterialRow(
      ["Festes Papier"],
      heading: "Material",
      cue: LanguageCue.note,
    ),
  ],
  ('D3.03', 1): [
    LanguageMaterialRow(
      ["Beim Tauwetter schmilzt das Eis am Wegrand."],
      heading: "Erster Lesestreifen",
      cue: LanguageCue.eye,
    ),
    LanguageMaterialRow(
      ["Kleine Rinnsale laufen in den Graben."],
      heading: "Zweiter Lesestreifen",
      cue: LanguageCue.eye,
    ),
    LanguageMaterialRow(
      ["Was tut es im Satz?", "Woher könnte es kommen?"],
      heading: "Wortstelle prüfen",
      cue: LanguageCue.search,
    ),
  ],
  ('D3.04', 0): [
    LanguageMaterialRow([
      "Bela hielt den Brief fest umklammert.",
      "Erst als jemand ihn anlächelte, öffnete er ihn.",
    ], heading: "Belegstellen"),
    LanguageMaterialRow(
      ["Suche Wörter, die eine Bewegung oder Haltung zeigen."],
      heading: "Zu deiner Vermutung",
      cue: LanguageCue.search,
    ),
  ],
  ('D3.04', 1): [
    LanguageMaterialRow([
      "Eine Figur hört Kichern hinter einer Tür.",
    ], heading: "Gleicher Anfang"),
    LanguageMaterialRow([
      "Tür auf.",
      "Zwei Kinder kichern.",
    ], heading: "Schluss A"),
    LanguageMaterialRow([
      "Die Figur geht weiter.",
      "Das Kichern folgt ihr.",
    ], heading: "Schluss B"),
  ],
  ('D3.05', 0): [
    LanguageMaterialRow(
      ["Anfang", "Problem", "Lösung"],
      heading: "Plan für die Geschichte",
      cue: LanguageCue.note,
    ),
  ],
  ('D3.05', 1): [
    LanguageMaterialRow(
      ["Apfelsaft", "Wasser", "Glas", "Löffel"],
      heading: "Material zum Vorstellen",
      cue: LanguageCue.water,
    ),
    LanguageMaterialRow([
      "Stell dir vor, du hältst den Löffel ins Glas. Was muss schon darin sein?",
    ], heading: "Probe"),
  ],
  ('D3.06', 0): [
    LanguageMaterialRow(
      ["„Die Probe ist drüben.“"],
      heading: "So steht es im Entwurf",
      cue: LanguageCue.note,
    ),
    LanguageMaterialRow(
      ["Welches Stockwerk?", "Welcher Raum?"],
      heading: "Aus Sicht eines anderen Kindes",
      cue: LanguageCue.pin,
    ),
  ],
  ('D3.06', 1): [
    LanguageMaterialRow([
      "Die Eule ging durch die Luft.",
    ], heading: "Alte Fassung"),
    LanguageMaterialRow(
      ["Ihre Bewegung.", "Die Stille um sie herum."],
      heading: "Was soll man sich vorstellen?",
      cue: LanguageCue.bird,
    ),
  ],
  ('D3.07', 0): [
    LanguageMaterialRow(
      ["ein Berg", "viele Berge"],
      heading: "Zwei Formen",
      cue: LanguageCue.letters,
    ),
    LanguageMaterialRow(
      ["Achte auf dieselbe Stelle in beiden Formen."],
      heading: "Beim Sprechen",
      cue: LanguageCue.listen,
    ),
  ],
  ('D3.07', 1): [
    LanguageMaterialRow(
      ["Mitte"],
      heading: "Wortbild",
      cue: LanguageCue.letters,
    ),
    LanguageMaterialRow(
      [
        "Sprich zuerst das ganze Wort. Vergleiche dann die Stelle nach dem kurzen i.",
      ],
      heading: "Hören und ansehen",
      cue: LanguageCue.listen,
    ),
  ],
  ('D3.08', 0): [
    LanguageMaterialRow(
      ["„kalt“", "„Kälte“"],
      heading: "Zwei verwandte Formen",
      cue: LanguageCue.letters,
    ),
    LanguageMaterialRow([
      "Was ändert sich beim Selbstlaut?",
    ], heading: "Stelle vergleichen"),
  ],
  ('D3.08', 1): [
    LanguageMaterialRow(
      ["Wort: Tiger"],
      heading: "Wörterbuchsuche",
      cue: LanguageCue.book,
    ),
    LanguageMaterialRow(
      ["Langes i hören.", "An derselben Stelle die Buchstaben vergleichen."],
      heading: "Beim Prüfen",
      cue: LanguageCue.search,
    ),
  ],
  ('D3.09', 0): [
    LanguageMaterialRow(
      ["Die Suppe schmeckt …"],
      heading: "Satzrahmen",
      cue: LanguageCue.food,
    ),
    LanguageMaterialRow(
      ["Salz", "ig"],
      heading: "Wortteile",
      cue: LanguageCue.letters,
    ),
  ],
  ('D3.09', 1): [
    LanguageMaterialRow(
      ["„ziehen“", "„zerren“"],
      heading: "Zwei Verben",
      cue: LanguageCue.hand,
    ),
    LanguageMaterialRow([
      "Vergleiche, wie viel Kraft du in deiner Bewegung zeigst.",
    ], heading: "Zum Nachspielen"),
  ],
  ('D3.10', 0): [
    LanguageMaterialRow([
      "Der helle Mond leuchtet.",
      "Der runde Mond leuchtet.",
    ], heading: "Satzvergleich"),
    LanguageMaterialRow(
      ["Was bleibt gleich?", "Was ändert sich?"],
      heading: "Zum Untersuchen",
      cue: LanguageCue.search,
    ),
  ],
  ('D3.10', 1): [
    LanguageMaterialRow([
      "Am Bach sammelt Fini Treibholz.",
    ], heading: "Satzstreifen"),
    LanguageMaterialRow([
      "Fini …",
      "Welche Wörter kannst du zusammen verschieben?",
    ], heading: "Beim Umstellen"),
  ],
  ('D4.01', 0): [
    LanguageMaterialRow(
      ["Wunsch: Musik bei der Jause."],
      heading: "Eine Stimme im Klassenrat",
      cue: LanguageCue.people,
    ),
    LanguageMaterialRow(
      ["Wunsch: ungestört reden."],
      heading: "Eine andere Stimme",
      cue: LanguageCue.people,
    ),
    LanguageMaterialRow([
      "Beide Anliegen mit eigenen Worten festhalten.",
    ], heading: "Deine Aufgabe"),
  ],
  ('D4.01', 1): [
    LanguageMaterialRow(
      ["Zwei Personen sprechen gleichzeitig."],
      heading: "Was du hörst",
      cue: LanguageCue.listen,
    ),
    LanguageMaterialRow(
      ["Beide Gedanken sollen gehört werden."],
      heading: "Ziel der Gesprächsleitung",
      cue: LanguageCue.people,
    ),
  ],
  ('D4.02', 0): [
    LanguageMaterialRow(
      ["Luftballon", "Wolle", "Papierstreifen"],
      heading: "Versuch",
      cue: LanguageCue.bubble,
    ),
    LanguageMaterialRow(
      ["Was hast du gesehen?", "Was vermutest du?"],
      heading: "Dein Bericht",
      cue: LanguageCue.eye,
    ),
  ],
  ('D4.02', 1): [
    LanguageMaterialRow(
      ["Eine Sanduhr"],
      heading: "Was ihr anschaut",
      cue: LanguageCue.clock,
    ),
    LanguageMaterialRow(
      ["„Wo rinnt der Sand durch?“"],
      heading: "Die Rückfrage",
      cue: LanguageCue.question,
    ),
    LanguageMaterialRow(
      ["Verwende eine Geste, die deine Worte verständlich macht."],
      heading: "Beim Antworten",
      cue: LanguageCue.hand,
    ),
  ],
  ('D4.03', 0): [
    LanguageMaterialRow([
      "Eintritt frei",
      "Ab 8 Jahren",
    ], heading: "Rätselrunde"),
    LanguageMaterialRow(["3 Euro", "Ab 8 Jahren"], heading: "Figurenwerkstatt"),
    LanguageMaterialRow([
      "Eintritt frei",
      "Ab 10 Jahren",
    ], heading: "Spielenachmittag"),
  ],
  ('D4.03', 1): [
    LanguageMaterialRow(
      ["Platte: flacher Gegenstand", "Platte: Tonträger"],
      heading: "Ein Wort, zwei Bedeutungen",
      cue: LanguageCue.book,
    ),
    LanguageMaterialRow([
      "Die Tischlerin legte die dicke Platte auf zwei Böcke.",
    ], heading: "Satzprobe"),
  ],
  ('D4.04', 0): [
    LanguageMaterialRow([
      "Am Mittwoch eröffnet im Park ein neuer Spielplatz.",
    ], heading: "Ausschnitt A"),
    LanguageMaterialRow([
      "Der Wind am Zaun",
      "beginnt zu raunen.",
    ], heading: "Ausschnitt B"),
  ],
  ('D4.04', 1): [
    LanguageMaterialRow(
      ["Überraschende Enden"],
      heading: "Ein Leseinteresse",
      cue: LanguageCue.book,
    ),
    LanguageMaterialRow([
      "Zuerst ein vermeintliches Monster.",
      "Später die Erklärung mit dem Schatten.",
    ], heading: "Zur Geschichte"),
    LanguageMaterialRow(
      ["Welche Eigenschaft des Textes passt zum Interesse?"],
      heading: "Für deine Empfehlung",
      cue: LanguageCue.speak,
    ),
  ],
  ('D4.05', 0): [
    LanguageMaterialRow(
      ["Schulfest am Samstag", "Beginn: 10 Uhr"],
      heading: "Älteres Plakat",
      cue: LanguageCue.note,
    ),
    LanguageMaterialRow(
      ["Beginn auf 11 Uhr verschoben"],
      heading: "Aktuelle Mitteilung",
      cue: LanguageCue.note,
    ),
  ],
  ('D4.05', 1): [
    LanguageMaterialRow(
      ["Zeichentreffen", "Zeit und Ort sind schon genannt."],
      heading: "Plakat",
      cue: LanguageCue.draw,
    ),
    LanguageMaterialRow([
      "Informieren",
      "Zum Mitmachen einladen",
    ], heading: "Schreibabsichten"),
  ],
  ('D4.06', 0): [
    LanguageMaterialRow([
      "Frische Semmeln dufteten bis vor die Tür.",
      "Es war angenehm.",
    ], heading: "Zum Vergleichen"),
    LanguageMaterialRow(
      ["Sehen", "Hören", "Riechen", "Fühlen"],
      heading: "Welche Sinne helfen?",
      cue: LanguageCue.eye,
    ),
  ],
  ('D4.06', 1): [
    LanguageMaterialRow(
      ["„Wir treffen uns an der Haltesteele.“"],
      heading: "Im Entwurf",
      cue: LanguageCue.note,
    ),
    LanguageMaterialRow(
      [
        "Wissen die eingeladenen Kinder, wie sie hinkommen?",
        "Sind die Wörter richtig geschrieben?",
      ],
      heading: "Zwei Prüfblickwinkel",
      cue: LanguageCue.search,
    ),
  ],
  ('D4.07', 0): [
    LanguageMaterialRow(["Dieb"], heading: "Einzahl", cue: LanguageCue.person),
    LanguageMaterialRow(
      ["Diebe"],
      heading: "Mehrzahl",
      cue: LanguageCue.people,
    ),
    LanguageMaterialRow(
      ["Sprich die Wörter. Achte auf den Mitlaut am Ende der Einzahl."],
      heading: "Prüfstelle",
      cue: LanguageCue.listen,
    ),
  ],
  ('D4.07', 1): [
    LanguageMaterialRow(["er trägt"], heading: "Gebeugte Form"),
    LanguageMaterialRow(["tragen"], heading: "Grundform"),
    LanguageMaterialRow([
      "Vergleiche den Selbstlaut an derselben Stelle.",
    ], heading: "Zwischen den Wörtern"),
  ],
  ('D4.08', 0): [
    LanguageMaterialRow(
      ["Rhythmus"],
      heading: "Wort zum Nachschlagen",
      cue: LanguageCue.book,
    ),
    LanguageMaterialRow([
      "Schreibung im Wörterbuch ansehen.",
      "Anfang und Mitte mit deinem Entwurf vergleichen.",
    ], heading: "Vergleich"),
  ],
  ('D4.08', 1): [
    LanguageMaterialRow(["gegen"], heading: "wider"),
    LanguageMaterialRow(["erneut"], heading: "wieder"),
  ],
  ('D4.09', 0): [
    LanguageMaterialRow(
      ["Küchen", "tisch"],
      heading: "Wortbauplan",
      cue: LanguageCue.letters,
    ),
    LanguageMaterialRow(["Tisch", "küche"], heading: "Zum Vergleich"),
    LanguageMaterialRow([
      "Welcher Teil sagt, was der Gegenstand ist?",
    ], heading: "Beim Deuten"),
  ],
  ('D4.09', 1): [
    LanguageMaterialRow(["„glitzern“", "„glühen“"], heading: "Zwei Verben"),
    LanguageMaterialRow(
      ["Viele kleine Lichtpunkte.", "Ein heißes Metallstück."],
      heading: "Zwei Vorstellungen",
      cue: LanguageCue.eye,
    ),
  ],
  ('D4.10', 0): [
    LanguageMaterialRow(
      ["Nuri ruft, dass der Vorhang aufgeht."],
      heading: "Was erzählt wird",
      cue: LanguageCue.speak,
    ),
    LanguageMaterialRow([
      "Begleitsatz",
      "Doppelpunkt",
      "Wörtliche Rede",
    ], heading: "Satzrahmen zum Prüfen"),
  ],
  ('D4.10', 1): [
    LanguageMaterialRow([
      "Gestern ist das Boot ans Ufer getrieben.",
    ], heading: "Satzstreifen"),
    LanguageMaterialRow(
      ["Wann?", "Wer oder was?", "Was geschah?"],
      heading: "Zum Untersuchen",
      cue: LanguageCue.search,
    ),
  ],
};
