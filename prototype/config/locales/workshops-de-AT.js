export const workshopText = Object.freeze({
  title: 'Zahlenwerkstatt',
  intro: 'Baue Zahlen aus Einern, Zehnern und Hundertern.',
  back: 'Zum Start',
  optionGroup: 'Werkstatt einstellen',
  mode: 'Lernmodus',
  modes: { exploration: 'Ausprobieren', guided: 'Entdecken', practice: 'Üben', assessment: 'Können zeigen' },
  descriptions: {
    exploration: 'Probiere aus. Deine Antworten werden hier nicht bewertet.',
    guided: 'Geh Schritt für Schritt vor. Du kannst einen Tipp öffnen.',
    practice: 'Bearbeite die Aufgaben in deinem Tempo.',
    assessment: 'Zeig, wie du die Aufgaben löst. Tipps sind auch hier verfügbar.'
  },
  range: 'Zahlenraum',
  rangeOption: max => `Bis ${max.toLocaleString('de-AT')}`,
  representation: 'Darstellung',
  representations: { boxes: 'Schachteln', field: 'Punktefeld', 'number-line': 'Zahlenstrahl', 'place-table': 'Stellenwerttafel', symbolic: 'Zahl und Summe' },
  bundling: 'Bündelung',
  bundlingModes: { manual: 'Mit Knopf bündeln', automatic: 'Beim Dazugeben automatisch bündeln' },
  total: 'Gesamtwert',
  level: ['Einer', 'Zehner', 'Hunderter', 'Tausender'],
  materialNames: ['Einerwürfel', 'Zehnerschachteln', 'Hunderterschachteln', 'Tausenderschachteln'],
  add: 'Einen Einer dazugeben',
  remove: 'Einen Einer wegnehmen',
  undo: 'Rückgängig',
  bundle: ['10 Einer bündeln', '10 Zehner bündeln', '10 Hunderter bündeln'],
  unbundle: ['', '1 Zehner öffnen', '1 Hunderter öffnen', '1 Tausender öffnen'],
  groupRule: 'Immer 10 gleich große Teile ergeben ein Bündel. Der Gesamtwert bleibt gleich.',
  boardNotice: {
    add: 'Ein Einer ist dazugekommen.',
    remove: 'Ein Einer wurde weggenommen.',
    bundle: 'Das Bündel ist gepackt. Der Gesamtwert bleibt gleich.',
    unbundle: 'Das Bündel ist offen. Der Gesamtwert bleibt gleich.',
    undo: 'Der letzte Schritt wurde rückgängig gemacht.',
    automatic: 'Automatisch gebündelt. Die Schachteln zeigen das neue Bündel.'
  },
  boxCount: (name, count) => `${count} ${name}`,
  fieldTitle: capacity => `${capacity}er-Feld`,
  fullFields: count => `Volle Hunderterfelder: ${count}`,
  fieldRow: (row, cells) => `Reihe ${row}: ${cells}`,
  fieldDot: 'Punkt',
  fieldGap: 'frei',
  linePosition: value => `Position am Zahlenstrahl: ${value}`,
  tableTitle: 'Stellenwerte und ihre Werte',
  columnPlace: 'Stelle',
  columnDigit: 'Ziffer',
  columnValue: 'Wert',
  equation: (value, expanded) => `${value} = ${expanded}`,
  exerciseTitle: 'Deine Aufgabe',
  exercisePosition: (position, total) => `Aufgabe ${position} von ${total}`,
  exercise: {
    quantity: () => 'Zähle die Punkte.',
    decomposition: task => `Die ganze Zahl ist ${task.value}. Ein Teil ist ${task.part}. Wie groß ist der andere Teil?`,
    bundle: task => `Bündle 10 ${workshopText.level[task.part]} genau einmal. Lass den Gesamtwert gleich.`,
    unbundle: task => `Öffne eine Schachtel mit 1 ${workshopText.level[task.part]}. Lass den Gesamtwert gleich.`,
    place: task => `Welche Ziffer steht bei ${task.value} an der Stelle für ${workshopText.level[task.part]}?`,
    build: task => `Baue die Zahl ${task.value}.`
  },
  answer: 'Deine Antwort',
  check: 'Prüfen',
  correct: 'Das passt!',
  incorrect: 'Schau noch einmal. Du kannst einen Tipp öffnen.',
  invalidAnswer: max => `Gib eine ganze Zahl zwischen 0 und ${max} ein.`,
  strategies: {
    quantity: {
      prompt: 'Schau zuerst auf die vollen Reihen. Zähle danach die einzelnen Punkte.',
      example: 'Ein Beispiel: Zwei volle Fünferreihen sind 10. Mit 2 weiteren Punkten sind es 12.'
    },
    decomposition: {
      prompt: 'Starte beim bekannten Teil. Wie viel fehlt bis zur ganzen Zahl?',
      example: 'Bei 9 ist ein Teil 4. Von 4 bis 9 sind es 5 Schritte. Also ist der andere Teil 5.'
    },
    bundle: {
      prompt: 'Wähle die Schachteln. Suche 10 gleiche Teile. Bündle sie mit dem Knopf.',
      example: '10 Einer passen in eine Zehnerschachtel. Aus zehn kleinen Teilen wird eine volle Schachtel.'
    },
    unbundle: {
      prompt: 'Wähle die Schachteln. Öffne eine volle Schachtel und schau auf die Teile darin.',
      example: 'Öffnest du eine Zehnerschachtel, bekommst du 10 Einer. Der Wert bleibt 10.'
    },
    place: {
      prompt: 'Lies von rechts: Einer, Zehner, Hunderter. Suche die gefragte Stelle.',
      example: 'Bei 63 steht die 6 für sechs Zehner und die 3 für drei Einer.'
    },
    build: {
      prompt: 'Gib Einer dazu. Vergleiche den Gesamtwert mit der gesuchten Zahl.',
      example: 'Für 4 gibst du vier Einer dazu. Die Schachteln und das Punktefeld zeigen dieselbe Menge.'
    }
  },
  showHint: 'Tipp öffnen',
  hideHint: 'Tipp schließen',
  showExample: 'Beispiel zeigen',
  next: 'Nächste Aufgabe',
  skip: 'Aufgabe überspringen',
  done: 'Du bist bei der letzten Aufgabe angekommen.',
  restart: 'Noch einmal üben',
  pause: 'Pause machen',
  pauseTitle: 'Zeit für eine Pause',
  pauseCopy: 'Du kannst an dieser Stelle weiterlernen, wenn du bereit bist.',
  resume: 'Weiter in der Werkstatt',
  foundation: 'Eine Grundlage ausprobieren',
  foundationReason: objective => `Du hast diese Aufgabe mehrmals probiert. Du kannst eine verwandte Aufgabe zu „${objective}“ ausprobieren.`,
  revisit: 'Zur vorherigen Aufgabe',
  motivation: 'Du hast in der Werkstatt etwas ausprobiert.',
  adjustedBundling: 'In dieser Aufgabe bündelst du mit dem Knopf.',
  reportTitle: 'Lernbeobachtungen in der Zahlenwerkstatt',
  reportIntro: 'Die Einschätzungen beruhen auf Aufgaben in diesem Profil. Die Regeln sind vorläufig und fachlich noch zu prüfen.',
  observations: (attempts, tasks, correct, independent, supported) =>
    `${attempts} Versuche in ${tasks} Aufgaben. ${correct} passend, davon ${independent} selbstständig und ${supported} mit Lernhilfe.`,
  followUp: 'Für eine verlässlichere Einschätzung helfen weitere Aufgaben.',
  variations: (forms, days) => `Beim Üben und Könnenzeigen in ${forms} Darstellungen an ${days} Tagen selbstständig beobachtet.`,
  skipped: count => `Übersprungene Aufgaben: ${count}.`,
  paused: count => `Unterbrechungen bei offenen Aufgaben: ${count}.`,
  supportUsed: list => `Verwendete Lernhilfen: ${list}.`,
  supportKinds: { prompt: 'Tipp', example: 'Beispiel', representation: 'Darstellung mit Lösungshinweis' },
  objectives: {
    quantity: 'Mengen erkennen',
    decomposition: 'Zahlen zerlegen',
    bundling: 'Teile bündeln',
    unbundling: 'Bündel öffnen',
    'place-value': 'Stellenwerte lesen und darstellen'
  },
  statuses: {
    notAssessed: 'Noch keine Antwort beobachtet',
    exploring: 'In der Werkstatt ausprobiert',
    emerging: 'Erste Antworten beobachtet',
    developing: 'Erste selbstständige Lösung beobachtet',
    demonstratedWithSupport: 'Mit Lernhilfe beobachtet',
    demonstratedIndependently: 'Selbstständig in mehreren Aufgaben beobachtet',
    consolidated: 'Wiederholt an unterschiedlichen Tagen und in mehreren Darstellungen beobachtet',
    transferDemonstrated: 'Selbstständig in einer neuen Aufgabe angewendet'
  },
  olderGradeNotice: grade => `Für die ${grade}. Schulstufe kannst du Grundlagen in der Zahlenwerkstatt üben.`,
  opensWorkshop: 'Zahlenwerkstatt öffnen',
  scope: 'Die Zahlenwerkstatt bietet für alle vier Schulstufen Übungen zu ausgewählten mathematischen Grundlagen. Für die erste und zweite Schulstufe gibt es zusätzlich jeweils vier Mathe-Runden mit je fünf Aufgaben.',
  brandTitle: brand => `${brand} – Prototyp`
});
