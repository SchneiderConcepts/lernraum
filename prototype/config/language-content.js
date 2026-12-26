const locale = 'de-AT';
const version = '1';
const review = 'provisional';
const country = 'AT';
const curriculumSource = 'at-primary-german';
const spellingSource = 'de-official-spelling-2024';
const sharpS = 'de-official-sharp-s-2024';
const regionalSource = 'at-january-variant';
const representations = Object.freeze(['tiles']);
const ids = Object.freeze({
  letters: 'language.grapheme.recognition',
  syllables: 'language.syllable.segmentation',
  words: 'language.word.formation',
  vocabulary: 'language.vocabulary.comprehension',
  sentences: 'language.sentence.formation',
  instructions: 'language.instruction.sequencing',
  reading: 'language.reading.comprehension',
  spelling: 'language.spelling.strategies',
  grammar: 'language.grammar.word_classes',
  stories: 'language.story.sequencing'
});

export const languageSourceReferences = Object.freeze([
  {
    id: curriculumSource, title: 'Lehrplan der Volksschule, Anlage A, Deutsch',
    institution: 'Republik Österreich', type: 'regulation', version: 'BGBl. II Nr. 178/2025',
    url: 'https://ris.bka.gv.at/eli/bgbl/1963/134/ANL1/NOR40271469',
    publicationDate: '2025', retrieved: '2026-12-13', country,
    competencies: Object.values(ids), evidence: 'binding-curriculum', review: 'source-checked',
    usage: 'reference-and-original-summary'
  },
  {
    id: spellingSource, title: 'Amtliches Regelwerk der deutschen Rechtschreibung, § 13 E1',
    institution: 'Rat für deutsche Rechtschreibung', type: 'official-rulebook', version: '2024',
    url: 'https://grammis.ids-mannheim.de/rechtschreibung/6175',
    publicationDate: '2024', retrieved: '2026-12-13', country,
    competencies: [ids.spelling], evidence: 'official-spelling-rule', review: 'source-checked',
    usage: 'reference-and-individual-spelling-variants'
  },
  {
    id: sharpS, title: 'Amtliches Regelwerk der deutschen Rechtschreibung, § 25',
    institution: 'Rat für deutsche Rechtschreibung', type: 'official-rulebook', version: '2024',
    url: 'https://grammis.ids-mannheim.de/rechtschreibung/6180',
    publicationDate: '2024', retrieved: '2026-12-13', country,
    competencies: [ids.spelling], evidence: 'official-spelling-rule', review: 'source-checked',
    usage: 'reference-and-original-activity'
  },
  {
    id: regionalSource, title: 'Jänner',
    institution: 'Dudenredaktion', type: 'dictionary-entry', version: 'web',
    url: 'https://www.duden.de/rechtschreibung/Jaenner',
    publicationDate: null, retrieved: '2026-12-13', country,
    competencies: [ids.vocabulary], evidence: 'regional-usage-reference', review: 'source-checked',
    usage: 'reference-and-individual-lexical-forms'
  }
]);

export const languageResources = Object.freeze({
  january: {
    id: 'january', word: 'Jänner', acceptedVariants: ['Jänner', 'Januar'],
    grammaticalProperties: { wordClass: 'noun', gender: 'masculine' }, locale, version, review,
    meaning: 'Erster Monat des Jahres', sources: [curriculumSource, regionalSource],
    usage: 'original-activity-with-individual-lexical-forms'
  },
  flower: {
    id: 'flower', word: 'Blume', syllables: ['Blu', 'me'],
    grammaticalProperties: { wordClass: 'noun', gender: 'feminine' }, locale, version, review,
    sources: [curriculumSource], usage: 'original-prototype-material'
  },
  rose: {
    id: 'rose', word: 'Rose', graphemes: ['R', 'o', 's', 'e'],
    grammaticalProperties: { wordClass: 'noun', gender: 'feminine' }, locale, version, review,
    sources: [curriculumSource], usage: 'original-prototype-material'
  }
});

const exact = (...sequence) => ({ strategy: 'exact', sequence });
const alternatives = (...sequences) => ({ strategy: 'alternatives', sequences });
const sentenceStructure = (...blocks) => ({ strategy: 'structure', blocks, connector: 'und', terminator: '.' });

function task(id, grade, kind, definition) {
  const { labels, competency = ids[kind], sources = [curriculumSource], ...rest } = definition;
  const tiles = labels.map((label, index) => ({ id: `tile-${index + 1}`, label }));
  return {
    id, grade, kind, competency, locale, version, review, sources,
    usage: 'original-prototype-material', tiles, ...rest
  };
}

const tasks = [
  task('letters-rose', 1, 'letters', {
    title: 'Rose bauen', prompt: 'Baue das Wort Rose aus Buchstaben.',
    labels: ['s', 'e', 'R', 'o'], validation: exact(...languageResources.rose.graphemes),
    hint: 'Schau auf den ersten Buchstaben. Mit welchem beginnt Rose?',
    example: 'Das Wort Hase beginnt mit H. Danach kommen a, s und e.'
  }),
  task('letters-scarf', 1, 'letters', {
    title: 'Schal bauen', prompt: 'Baue das Wort Schal. Sch bleibt als Baustein zusammen.',
    labels: ['l', 'a', 'Sch', 'S'], validation: exact('Sch', 'a', 'l'),
    hint: 'Beginne mit dem Baustein aus drei Buchstaben.',
    example: 'Auch das Wort Schule beginnt mit dem Baustein Sch.'
  }),
  task('syllables-flower', 1, 'syllables', {
    title: 'Blume zerlegen', prompt: 'Wähle die beiden Silben von Blume in der richtigen Reihenfolge.',
    labels: ['me', 'Bl', 'Blu'], validation: exact(...languageResources.flower.syllables),
    hint: 'Sprich das Wort langsam. Achte auf den ersten Teil.',
    example: 'Bei Lampe hörst du zuerst Lam und dann pe.'
  }),
  task('syllables-table', 2, 'syllables', {
    title: 'Tafel zerlegen', prompt: 'Wähle die Silben von Tafel und lege sie in die richtige Reihenfolge.',
    labels: ['fel', 'Taf', 'Ta'], validation: exact('Ta', 'fel'), transfer: true,
    hint: 'Achte beim langsamen Sprechen auf die beiden Teile.',
    example: 'Das Wort Rose besteht aus den Teilen Ro und se.'
  }),
  task('words-rabbit', 1, 'words', {
    title: 'Hase aus Silben bauen', prompt: 'Baue Hase aus zwei Silben.',
    labels: ['se', 'Ha', 'sa'], validation: exact('Ha', 'se'),
    hint: 'Hase beginnt mit Ha.',
    example: 'Aus Ro und se entsteht Rose.'
  }),
  task('words-door', 2, 'words', {
    title: 'Haustür bauen', prompt: 'Wähle die zwei Wortbausteine von Haustür in der richtigen Reihenfolge.',
    labels: ['Tür', 'Garten', 'Haus'], validation: exact('Haus', 'Tür'),
    hint: 'Die Tür gehört zum Haus. Welches Wort steht zuerst?',
    example: 'Garten und Tür ergeben zusammen Gartentür.'
  }),
  task('words-january', 3, 'words', {
    title: 'Der erste Monat', prompt: 'Wähle einen passenden Namen für den ersten Monat im Jahr.',
    competency: ids.vocabulary, sources: [curriculumSource, regionalSource],
    labels: ['Februar', 'Januar', 'Jänner'],
    validation: { strategy: 'dictionary', entries: ['january'] },
    hint: 'Welcher Monat beginnt direkt nach Silvester?',
    example: 'Für denselben Monat können im deutschen Sprachraum verschiedene Namen üblich sein.'
  }),
  task('sentences-actions', 2, 'sentences', {
    title: 'Zwei Handlungen verbinden', prompt: 'Mia liest. Amir malt. Verbinde die beiden Aussagen mit und zu einem Satz. Du kannst mit jeder Aussage beginnen.',
    labels: ['malt', 'Amir', 'liest', 'und', '.', 'Mia'],
    validation: sentenceStructure(['Mia', 'liest'], ['Amir', 'malt']),
    hint: 'Wer liest? Wer malt? Lege zuerst eine vollständige Aussage.',
    example: '„Eli baut und Nika zeichnet.“ geht genauso wie „Nika zeichnet und Eli baut.“'
  }),
  task('sentences-question', 3, 'sentences', {
    title: 'Eine Frage schreiben', prompt: 'Ergänze das passende Zeichen. Was steht am Ende der Frage?',
    context: 'Kommt Nuri heute', labels: ['.', '?', '!'],
    validation: { strategy: 'rule', rule: 'question-mark' },
    hint: 'Jemand möchte etwas wissen. Welches Zeichen zeigt eine Frage?',
    example: 'Die Frage „Wer kommt mit?“ endet mit einem Fragezeichen.'
  }),
  task('instruction-colors', 2, 'instructions', {
    title: 'Würfel in die Schachtel',
    context: 'Lege zuerst drei blaue Würfel in die Schachtel und füge danach zwei gelbe Würfel hinzu.',
    prompt: 'Lege die Arbeitsschritte in die richtige Reihenfolge. Achte auf Zahl, Farbe und Schachtel.',
    labels: ['Zwei gelbe Würfel in dieselbe Schachtel legen', 'Drei gelbe Würfel in die Schachtel legen',
      'Drei blaue Würfel in die Schachtel legen'],
    validation: exact('Drei blaue Würfel in die Schachtel legen', 'Zwei gelbe Würfel in dieselbe Schachtel legen'),
    hint: 'Zuerst kommen drei blaue Würfel in die Schachtel.',
    example: 'Danach kommen zwei gelbe Würfel in dieselbe Schachtel. Beide Farben bleiben wichtig.'
  }),
  task('instruction-marbles', 2, 'instructions', {
    title: 'Murmeln und Handlungsschritte',
    context: 'Mia hat 17 Murmeln. Sie verschenkt sieben davon. Wie viele Murmeln bleiben ihr?',
    prompt: 'Lege die Handlungsschritte in die richtige Reihenfolge.',
    labels: ['Übrige Murmeln zählen', '7 Murmeln wegnehmen', '7 Murmeln dazulegen', '17 Murmeln bereitlegen'],
    validation: exact('17 Murmeln bereitlegen', '7 Murmeln wegnehmen', 'Übrige Murmeln zählen'),
    hint: '„Verschenkt“ bedeutet hier, dass Mia Murmeln hergibt.',
    example: 'Bei einer ähnlichen Aufgabe: Wenn Sam zwei Steine hergibt, kommen zwei Steine weg.'
  }),
  task('instruction-plant', 4, 'instructions', {
    title: 'Eine Pflanze versorgen',
    context: 'Stelle den Topf zuerst auf den Untersetzer. Gieße danach ein wenig Wasser auf die Erde. Räume zuletzt die Kanne weg.',
    prompt: 'Lege die drei Schritte in der beschriebenen Reihenfolge.', transfer: true,
    labels: ['Kanne wegräumen', 'Wenig Wasser auf die Erde gießen', 'Topf auf den Untersetzer stellen'],
    validation: exact('Topf auf den Untersetzer stellen', 'Wenig Wasser auf die Erde gießen', 'Kanne wegräumen'),
    hint: 'Achte auf die Wörter zuerst, danach und zuletzt.',
    example: '„Zuletzt“ zeigt dir, welcher Schritt den Auftrag abschließt.'
  }),
  task('reading-window', 3, 'reading', {
    title: 'Ein offenes Fenster',
    context: 'Draußen beginnt es zu regnen. Alex hat das Fenster offen gelassen. Ein Tropfen landet auf dem Sessel.',
    prompt: 'Warum schließt Alex wahrscheinlich das Fenster?',
    labels: ['Damit der Sessel trocken bleibt', 'Damit es draußen heller wird', 'Damit es drinnen lauter wird'],
    validation: exact('Damit der Sessel trocken bleibt'),
    hint: 'Wo ist der Tropfen gelandet?',
    example: 'Wenn ein Tropfen auf einem Buch landet und das Fenster offen ist, schützt Schließen das Buch vor weiteren Tropfen.'
  }),
  task('reading-lantern', 3, 'reading', {
    title: 'Die Papierlaterne',
    context: 'Elli hat eine Laterne aus Papier gebastelt. Vor der Tür regnet es. Elli trägt die Laterne unter das Dach.',
    prompt: 'Warum stellt sich Elli wahrscheinlich unter das Dach?',
    labels: ['Damit die Papierlaterne trocken bleibt', 'Damit der Weg länger wird', 'Damit es zu regnen beginnt'],
    validation: exact('Damit die Papierlaterne trocken bleibt'),
    hint: 'Überlege, was bei Regen mit Papier passieren kann.',
    example: 'Ein Blatt bleibt unter einem Dach trocken, wenn draußen Regen darauf fallen würde.'
  }),
  task('spelling-street', 3, 'spelling', {
    title: 'Straße schreiben', prompt: 'Welcher Baustein vervollständigt das Wort „Stra_e“ richtig?',
    labels: ['ss', 'ß', 's'], validation: exact('ß'), sources: [curriculumSource, sharpS],
    hint: 'In Straße hörst du ein langes a und danach ein stimmloses s. Welche Schreibung passt dazu?',
    example: 'Auch in „groß“ steht nach dem langen Vokal ein ß.'
  }),
  task('spelling-effort', 4, 'spelling', {
    title: 'Zwei Schreibweisen entdecken', prompt: 'Das Bastelprojekt war sehr ____. Wähle eine zulässige Schreibweise.',
    labels: ['aufwändig', 'aufwäntig', 'aufwendig'], sources: [curriculumSource, spellingSource],
    validation: alternatives(['aufwändig'], ['aufwendig']),
    hint: 'Das Wort passt zu Aufwand und zu aufwenden.',
    example: 'Bei manchen Wörtern lässt das amtliche Regelwerk zwei Schreibweisen zu.'
  }),
  task('grammar-wind', 4, 'grammar', {
    title: 'Eine Tätigkeit finden', context: 'Heute biegt der Wind die Äste.',
    prompt: 'Welches Wort sagt hier, was der Wind tut?',
    labels: ['Äste', 'Wind', 'biegt'], validation: exact('biegt'),
    hint: 'Frag dich: Was tut der Wind?',
    example: 'In „Der Hund schläft“ sagt schläft, was der Hund tut.'
  }),
  task('stories-note', 4, 'stories', {
    title: 'Einen Zettel finden', prompt: 'Ordne die drei Sätze zu einer kurzen Geschichte.',
    labels: ['Dort findet Kim den Ball.', 'Kim liest die Nachricht und läuft zur Bank.', 'Kim bemerkt einen Zettel mit einer Nachricht.'],
    validation: exact('Kim bemerkt einen Zettel mit einer Nachricht.', 'Kim liest die Nachricht und läuft zur Bank.', 'Dort findet Kim den Ball.'),
    hint: 'Welcher Satz erzählt, woher die Nachricht kommt?',
    example: '„Dort“ verweist auf einen Ort, der schon genannt wurde.'
  })
];

const labels = {
  [ids.letters]: 'Schriftliche Buchstabenbausteine erkennen',
  [ids.syllables]: 'Wörter in Silben zerlegen',
  [ids.words]: 'Wörter aus Bausteinen zusammensetzen',
  [ids.vocabulary]: 'Wortbedeutungen zuordnen',
  [ids.sentences]: 'Sätze und Satzzeichen untersuchen',
  [ids.instructions]: 'Schritte eines Arbeitsauftrags ordnen',
  [ids.reading]: 'Zusammenhänge in kurzen Texten erfassen',
  [ids.spelling]: 'Rechtschreibmuster anwenden',
  [ids.grammar]: 'Tätigkeitswörter im Satz erkennen',
  [ids.stories]: 'Handlungsschritte einer Geschichte ordnen'
};

const competencies = [
  [ids.letters, 'spelling-and-language-reflection', [1], 'compose'],
  [ids.syllables, 'spelling-and-language-reflection', [1, 2], 'segment'],
  [ids.words, 'spelling-and-language-reflection', [1, 2], 'compose'],
  [ids.vocabulary, 'reading', [2, 3], 'match'],
  [ids.sentences, 'spelling-and-language-reflection', [2, 3], 'sequence'],
  [ids.instructions, 'cross-curricular', [1, 2, 3, 4], 'sequence'],
  [ids.reading, 'reading', [3, 4], 'match'],
  [ids.spelling, 'spelling-and-language-reflection', [3, 4], 'match'],
  [ids.grammar, 'spelling-and-language-reflection', [3, 4], 'classify'],
  [ids.stories, 'text-composition', [3, 4], 'sequence']
].map(([id, area, grades, mechanic]) => ({
  id, area, grades, mechanic, objective: id, label: labels[id], subject: 'german', countries: [country],
  curriculum: 'at-primary-2023', curriculumReference: 'Anlage A, Neunter Teil A, Deutsch',
  representations, methods: ['guided-discovery', 'scaffolding', 'universal-design-for-learning'],
  sources: languageSourceReferences.filter(source => source.competencies.includes(id)).map(source => source.id),
  version, review, evaluation: 'not-evaluated'
}));

const relations = [
  { from: ids.words, to: ids.letters, type: 'prerequisite' },
  { from: ids.words, to: ids.syllables, type: 'prerequisite' },
  { from: ids.sentences, to: ids.words, type: 'prerequisite' },
  { from: ids.reading, to: ids.vocabulary, type: 'prerequisite' },
  { from: ids.reading, to: ids.sentences, type: 'prerequisite' },
  { from: ids.instructions, to: ids.sentences, type: 'prerequisite' },
  { from: ids.stories, to: ids.sentences, type: 'prerequisite' }
];

export const languageWorkshop = Object.freeze({
  id: 'language-workshop', subject: 'german', country, locale, version, review,
  grades: [1, 2, 3, 4], representations, competencies, relations, tasks
});
