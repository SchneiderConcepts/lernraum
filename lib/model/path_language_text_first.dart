part of 'path_language_text.dart';

const _firstGrade = <(String, int), List<LanguageMaterialRow>>{
  ('D1.01', 0): [
    LanguageMaterialRow(
      ["„Ich mag Schnee.“"],
      heading: "Ein Kind spricht",
      cue: LanguageCue.speak,
    ),
    LanguageMaterialRow(
      ["Was hast du gehört?"],
      heading: "Du hörst zu",
      cue: LanguageCue.listen,
    ),
  ],
  ('D1.01', 1): [
    LanguageMaterialRow(["Schneidet noch."], heading: "Ein anderes Kind"),
    LanguageMaterialRow(
      ["Brauchst die Schere.", "Was kannst du sagen?"],
      heading: "Du",
      cue: LanguageCue.scissors,
    ),
  ],
  ('D1.01', 2): [
    LanguageMaterialRow(
      ["„Mein … schläft.“"],
      heading: "Hör den Satz.",
      cue: LanguageCue.listen,
    ),
    LanguageMaterialRow(["Wer schläft?"], heading: "Erinnerst du dich?"),
  ],
  ('D1.01', 3): [
    LanguageMaterialRow(
      ["Brauchst einen Stift."],
      heading: "Du",
      cue: LanguageCue.pencil,
    ),
    LanguageMaterialRow(
      ["„Darf ich …?“", "„Kann ich …?“"],
      heading: "Anfang deiner Frage",
      cue: LanguageCue.speak,
    ),
  ],
  ('D1.02', 0): [
    LanguageMaterialRow(
      ["Ein Kind sieht zu dir."],
      heading: "Hinter dem Fenster",
      cue: LanguageCue.window,
    ),
    LanguageMaterialRow(
      ["Zeig einen Gruß ohne Worte."],
      heading: "Bei dir",
      cue: LanguageCue.hand,
    ),
  ],
  ('D1.02', 1): [
    LanguageMaterialRow(
      ["„Komm zu mir.“"],
      heading: "Ganz nah",
      cue: LanguageCue.people,
    ),
    LanguageMaterialRow(
      ["„Komm zu mir.“"],
      heading: "Weit weg auf der Wiese",
      cue: LanguageCue.tree,
    ),
  ],
  ('D1.02', 2): [
    LanguageMaterialRow(
      ["Weit weg."],
      heading: "Dein Freund",
      cue: LanguageCue.person,
    ),
    LanguageMaterialRow(
      ["Nur eine Bewegung.", "Keine Worte."],
      heading: "Du",
      cue: LanguageCue.hand,
    ),
  ],
  ('D1.02', 3): [
    LanguageMaterialRow(
      ["Ein Baby schläft."],
      heading: "Neben dir",
      cue: LanguageCue.moon,
    ),
    LanguageMaterialRow(
      ["„Ich möchte etwas sagen.“"],
      heading: "Du",
      cue: LanguageCue.speak,
    ),
  ],
  ('D1.03', 0): [
    LanguageMaterialRow(["F", "i", "sch"], cue: LanguageCue.letters),
  ],
  ('D1.03', 1): [
    LanguageMaterialRow(["Lies: rot."], heading: "Ein Schritt"),
    LanguageMaterialRow(
      ["Lies: ein roter Stift."],
      heading: "Noch ein Schritt",
      cue: LanguageCue.pencil,
    ),
  ],
  ('D1.03', 2): [
    LanguageMaterialRow(
      ["M", "A"],
      heading: "Zwei Laute, direkt verbunden",
      cue: LanguageCue.letters,
    ),
  ],
  ('D1.03', 3): [
    LanguageMaterialRow(["Steh auf."], heading: "Ein Auftrag"),
    LanguageMaterialRow(["Lies es. Tu es."], cue: LanguageCue.chair),
  ],
  ('D1.04', 0): [
    LanguageMaterialRow(
      ["Nuri pustet."],
      heading: "Die Blase",
      cue: LanguageCue.bubble,
    ),
    LanguageMaterialRow(
      ["Was passiert dort?"],
      heading: "Auf der Hand",
      cue: LanguageCue.hand,
    ),
  ],
  ('D1.04', 1): [
    LanguageMaterialRow(
      ["Thema im Titel: Meer."],
      heading: "Buch",
      cue: LanguageCue.book,
    ),
    LanguageMaterialRow(
      ["Thema im Titel: Drache."],
      heading: "Hörgeschichte",
      cue: LanguageCue.audio,
    ),
  ],
  ('D1.04', 2): [
    LanguageMaterialRow(["Ali"], heading: "Wer?", cue: LanguageCue.person),
    LanguageMaterialRow(
      ["Eine Schachtel und ein Stift"],
      heading: "Dabei",
      cue: LanguageCue.box,
    ),
    LanguageMaterialRow(["„Ali …“", "„Dann …“"], heading: "Satzanfänge"),
  ],
  ('D1.04', 3): [
    LanguageMaterialRow(
      ["Über welches Tier willst du lesen?"],
      heading: "Ein Buch auswählen",
      cue: LanguageCue.book,
    ),
    LanguageMaterialRow([
      "Schau auf die Wörter im Titel.",
    ], cue: LanguageCue.search),
  ],
  ('D1.05', 0): [
    LanguageMaterialRow(
      ["Knete"],
      heading: "In deiner Hand",
      cue: LanguageCue.hand,
    ),
    LanguageMaterialRow(
      ["„Ich rolle …“"],
      heading: "Dein Satzanfang",
      cue: LanguageCue.draw,
    ),
  ],
  ('D1.05', 1): [
    LanguageMaterialRow(
      ["Am Fenster sehe ich …"],
      heading: "Satzanfang",
      cue: LanguageCue.window,
    ),
  ],
  ('D1.05', 2): [
    LanguageMaterialRow(["Eine Katze"], heading: "Wer?", cue: LanguageCue.pet),
    LanguageMaterialRow(
      ["Auf einem Sessel"],
      heading: "Wo?",
      cue: LanguageCue.chair,
    ),
  ],
  ('D1.05', 3): [
    LanguageMaterialRow(
      ["Das Kind …"],
      heading: "Satzanfang",
      cue: LanguageCue.person,
    ),
    LanguageMaterialRow(["Sag, was es tut."], cue: LanguageCue.arrow),
  ],
  ('D1.06', 0): [
    LanguageMaterialRow(
      ["„Dort habe ich den Schlüssel gefunden.“"],
      heading: "Du hörst",
      cue: LanguageCue.listen,
    ),
    LanguageMaterialRow([
      "Welcher Platz ist mit „dort“ gemeint?",
    ], heading: "Du fragst nach"),
  ],
  ('D1.06', 1): [
    LanguageMaterialRow(
      ["„Ich zog es an.“"],
      heading: "Du erzählst",
      cue: LanguageCue.speak,
    ),
    LanguageMaterialRow([
      "Welches Kleidungsstück meinst du?",
    ], heading: "Du erklärst genauer"),
  ],
  ('D1.06', 2): [
    LanguageMaterialRow(
      ["Den Platz finden."],
      heading: "Eine Sache ist versteckt.",
      cue: LanguageCue.box,
    ),
    LanguageMaterialRow([
      "Eines fragt nach dem Platz.",
      "Eines fragt nach der Zeit.",
    ], heading: "Fragewörter"),
  ],
  ('D1.06', 3): [
    LanguageMaterialRow(
      ["„Ich habe etwas gemalt.“"],
      heading: "Vorher",
      cue: LanguageCue.listen,
    ),
    LanguageMaterialRow(
      ["„Ich habe … gemalt.“"],
      heading: "Genauer",
      cue: LanguageCue.draw,
    ),
  ],
  ('D1.07', 0): [
    LanguageMaterialRow(["Tomate"], cue: LanguageCue.food),
    LanguageMaterialRow(
      ["Einmal klatschen."],
      heading: "Jeder Sprechteil",
      cue: LanguageCue.hand,
    ),
  ],
  ('D1.07', 1): [
    LanguageMaterialRow(
      ["Mund"],
      heading: "Das ganze Wort",
      cue: LanguageCue.speak,
    ),
    LanguageMaterialRow([
      "Langsam sprechen und den Anfang nachfahren.",
    ], cue: LanguageCue.pencil),
  ],
  ('D1.07', 2): [
    LanguageMaterialRow(["Hase"], heading: "Das Wort", cue: LanguageCue.pet),
    LanguageMaterialRow(
      ["Bei jedem Teil klatschen."],
      heading: "Beim Sprechen",
      cue: LanguageCue.hand,
    ),
  ],
  ('D1.07', 3): [
    LanguageMaterialRow(["Nase"], cue: LanguageCue.speak),
    LanguageMaterialRow(
      ["Was hörst du ganz am Anfang?"],
      heading: "Die erste Stelle",
      cue: LanguageCue.letters,
    ),
  ],
  ('D1.08', 0): [
    LanguageMaterialRow(
      ["Wol", "ke"],
      heading: "Halte an der Naht kurz an.",
      cue: LanguageCue.speak,
    ),
  ],
  ('D1.08', 1): [
    LanguageMaterialRow(
      ["Wort einmal laut lesen."],
      heading: "Vorlage zur Ampel ansehen",
      cue: LanguageCue.eye,
    ),
    LanguageMaterialRow(
      ["Schreiben und erst danach vergleichen."],
      heading: "Dann abdecken",
      cue: LanguageCue.hand,
    ),
  ],
  ('D1.08', 2): [
    LanguageMaterialRow(
      ["Rose"],
      heading: "Das ganze Wort",
      cue: LanguageCue.flower,
    ),
    LanguageMaterialRow(
      ["Hör auf das Ende."],
      heading: "Beim Sprechen",
      cue: LanguageCue.listen,
    ),
  ],
  ('D1.08', 3): [
    LanguageMaterialRow(["Oma"], heading: "Kurz ansehen", cue: LanguageCue.eye),
    LanguageMaterialRow(
      ["Merke dir den Anfang."],
      heading: "Dann abdecken",
      cue: LanguageCue.hand,
    ),
  ],
  ('D1.09', 0): [
    LanguageMaterialRow(
      ["ein Vogel"],
      heading: "Ein Tier",
      cue: LanguageCue.bird,
    ),
    LanguageMaterialRow(
      ["viele Vögel"],
      heading: "Mehrere Tiere",
      cue: LanguageCue.bird,
    ),
  ],
  ('D1.09', 1): [
    LanguageMaterialRow(["Tisch"], heading: "Groß", cue: LanguageCue.table),
    LanguageMaterialRow(
      ["Tischchen"],
      heading: "Klein",
      cue: LanguageCue.table,
    ),
  ],
  ('D1.09', 2): [
    LanguageMaterialRow(
      ["Ein Stift.", "Daneben noch ein Stift."],
      heading: "Auf dem Tisch",
      cue: LanguageCue.pencil,
    ),
    LanguageMaterialRow([
      "Beginne mit der Zahl.",
    ], heading: "Sag, was du siehst."),
  ],
  ('D1.09', 3): [
    LanguageMaterialRow(
      ["Ein Hund"],
      heading: "Zum Vergleichen",
      cue: LanguageCue.pet,
    ),
    LanguageMaterialRow([
      "Klingt es nach einem kleinen Tier?",
    ], heading: "Beim zweiten Wort"),
  ],
  ('D1.10', 0): [
    LanguageMaterialRow(
      ["„Der Zug“"],
      heading: "Zum Vergleichen",
      cue: LanguageCue.train,
    ),
    LanguageMaterialRow(["„Der Zug hält.“"], cue: LanguageCue.train),
  ],
  ('D1.10', 1): [
    LanguageMaterialRow(
      ["Schau auf „Clown“."],
      heading: "Sehen",
      cue: LanguageCue.eye,
    ),
    LanguageMaterialRow(
      ["Sprich „Clown“ aus."],
      heading: "Hören",
      cue: LanguageCue.listen,
    ),
  ],
  ('D1.10', 2): [
    LanguageMaterialRow(
      ["„Mira lacht.“"],
      heading: "Hör den ganzen Satz.",
      cue: LanguageCue.listen,
    ),
    LanguageMaterialRow(["Mira"], heading: "Wer?", cue: LanguageCue.person),
    LanguageMaterialRow(["Ergänze das Tunwort."], heading: "Was tut sie?"),
  ],
  ('D1.10', 3): [
    LanguageMaterialRow(
      ["Sonne", "Suppe"],
      heading: "Wortanfänge lesen",
      cue: LanguageCue.eye,
    ),
    LanguageMaterialRow(
      ["Sag beide Wörter langsam."],
      heading: "Dazu sprechen",
      cue: LanguageCue.speak,
    ),
  ],
};
