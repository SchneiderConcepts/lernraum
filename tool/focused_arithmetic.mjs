const crossing = {
  1: [[11, 4], [14, 6], [15, 6]],
  2: [[24, 8], [35, 17], [42, 16], [61, 27], [83, 25]],
  3: [[243, 57], [435, 168], [726, 238]],
  4: [[3412, 185], [24035, 179], [83064, 697], [153007, 269], [420035, 28]],
};
const multiplication = {
  3: [[3, 8], [4, 7], [8, 9], [9, 9]],
  4: [[24, 7], [43, 6], [208, 4], [1234, 5]],
};
const division = {
  3: [[32, 4], [45, 5], [56, 8], [81, 9]],
  4: [[168, 7], [258, 6], [432, 4], [6170, 5]],
};

function build(rows, operation, instruction, hint) {
  return Object.entries(rows).flatMap(([grade, pairs]) =>
    pairs.map(([a, b], index) => ({
      id: `focus-${operation.id}-${grade}-${index + 1}`,
      grade: Number(grade), a, b, op: operation.symbol, instruction, hint,
    })),
  );
}

export const focusedArithmetic = [
  ...build(crossing, {id: 'crossing', symbol: '−'}, 'Rechne zurück.',
    'Zerlege die Zahl, die du wegnimmst. Rechne in Schritten und gehe für den letzten Teil zurück über den Zehner.'),
  ...build(multiplication, {id: 'multiply', symbol: '×'}, 'Bilde gleich große Gruppen.',
    'Zerlege eine Zahl in zwei Teile. Rechne beide Malaufgaben und zähle die Ergebnisse zusammen.'),
  ...build(division, {id: 'divide', symbol: '÷'}, 'Teile gleichmäßig auf.',
    'Suche eine passende Malaufgabe. Größere Zahlen kannst du in passende Teile zerlegen.'),
];
