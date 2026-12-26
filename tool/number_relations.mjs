const grades = {
  20: [
    ['predecessor', 10], ['successor', 9], ['compare', 12, 17],
    ['sequence', 3, 2], ['nextTen', 13],
  ],
  100: [
    ['predecessor', 80], ['successor', 69], ['compare', 49, 51],
    ['sequence', 91, -3], ['nextTen', 73], ['nextHundred', 87],
  ],
  1000: [
    ['predecessor', 300], ['successor', 699], ['compare', 609, 690],
    ['sequence', 390, 40], ['nextTen', 897], ['nextHundred', 632],
  ],
  1000000: [
    ['predecessor', 700000], ['successor', 999999], ['compare', 589201, 598201],
    ['sequence', 810000, -40000], ['nextTen', 547829], ['nextHundred', 999941],
  ],
};

const labels = {
  'number.neighbors': 'Vorgänger und Nachfolger finden',
  'number.compare': 'Zahlen vergleichen',
  'number.sequence': 'Zahlenfolgen fortsetzen',
  'number.round-boundary': 'Volle Zehner und Hunderter finden',
};

const competencies = {
  predecessor: 'number.neighbors',
  successor: 'number.neighbors',
  compare: 'number.compare',
  sequence: 'number.sequence',
  nextTen: 'number.round-boundary',
  nextHundred: 'number.round-boundary',
  place: 'place-value',
  bundle: 'bundling',
  unbundle: 'unbundling',
  decomposition: 'decomposition',
};

export function extendNumberRelations(output) {
  const ranges = Object.entries(grades);
  for (const [rangeText, rows] of ranges) {
    const range = Number(rangeText);
    for (const [kind, value, part] of rows) {
      output.number.push({id: `number-${kind}-${range}`, range, kind,
        competency: competencies[kind], value, ...(part == null ? {} : {part})});
    }
  }
  for (const [id, kind, value, part] of [
    ['place-507206', 'place', 507206, 5],
    ['place-840029', 'place', 840029, 4],
    ['place-1000000', 'place', 1000000, 6],
    ['bundle-10-thousands', 'bundle', 120000, 3],
    ['unbundle-1-hundred-thousand', 'unbundle', 650210, 5],
    ['split-420050', 'decomposition', 420050, 400000],
  ]) {
    output.number.push({id, range: 1000000, kind, value, part, competency: competencies[kind]});
  }
  for (const id of ['place-value', 'bundling', 'unbundling', 'decomposition']) {
    const node = output.graph.competencies.find(item => item.id === id);
    node.grades = [...new Set([...node.grades, 4])];
  }
  const model = output.graph.competencies.find(item => item.id === 'place-value');
  for (const [id, label] of Object.entries(labels)) {
    output.graph.competencies.push({...model, id, label, grades: [1, 2, 3, 4], objective: id, mechanic: 'numeric'});
    output.graph.relations.push({from: id, to: 'place-value', type: 'related'});
  }
}
