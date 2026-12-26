/** @typedef {'exploration'|'guided'|'practice'|'assessment'} LearningMode */
/** @typedef {'boxes'|'field'|'number-line'|'place-table'|'symbolic'} Representation */
/** @typedef {'quantity'|'decomposition'|'bundle'|'unbundle'|'place'|'build'} TaskKind */
/** @typedef {'prerequisite'|'related'|'supports'|'applies'|'transfersTo'} Relationship */

export const learningModes = Object.freeze({
  exploration: { observe: false, qualifying: false, transfer: false },
  guided: { observe: true, qualifying: false, transfer: false },
  practice: { observe: true, qualifying: true, transfer: false },
  assessment: { observe: true, qualifying: true, transfer: true }
});

export const curriculum = Object.freeze({
  id: 'at-primary-2023',
  version: '2025-178',
  country: 'AT',
  grades: [1, 2, 3, 4],
  subject: 'mathematics',
  source: 'at-primary-mathematics'
});

export const sourceReferences = Object.freeze([
  {
    id: 'at-primary-mathematics', title: 'Lehrplan der Volksschule, Anlage A, Mathematik',
    institution: 'Republik Österreich', type: 'regulation',
    url: 'https://ris.bka.gv.at/NormDokument.wxe?Abfrage=Bundesnormen&Anlage=1&Artikel=&Gesetzesnummer=10009275&Paragraf=&Uebergangsrecht=',
    publicationDate: '2023-01-02', version: 'BGBl. II Nr. 178/2025', retrieved: '2026-12-13',
    country: 'AT', competencies: ['quantity', 'decomposition', 'bundling', 'unbundling', 'place-value'],
    evidence: 'binding-curriculum', review: 'source-checked', usage: 'reference-and-original-summary'
  },
  {
    id: 'cast-udl-3', title: 'Universal Design for Learning Guidelines',
    institution: 'CAST', type: 'educational-framework', url: 'https://udlguidelines.cast.org/',
    publicationDate: '2024-07-30', version: '3.0', retrieved: '2026-12-13', country: null,
    competencies: ['quantity', 'decomposition', 'bundling', 'unbundling', 'place-value'],
    evidence: 'design-framework', review: 'source-checked', usage: 'link-and-original-summary'
  },
  {
    id: 'alfieri-discovery', title: 'Does Discovery-Based Instruction Enhance Learning?',
    institution: 'Alfieri et al.', type: 'meta-analysis', url: 'https://doi.org/10.1037/a0021017',
    publicationDate: '2011', version: '103(1)', retrieved: '2026-12-13', country: null,
    competencies: ['quantity', 'decomposition', 'bundling', 'unbundling', 'place-value'],
    evidence: 'research', review: 'source-checked', usage: 'link-and-original-summary'
  }
]);

const rangeDefaults = Object.freeze({ 1: 20, 2: 100, 3: 1000, 4: 1000 });
export const defaultRangeFor = grade => rangeDefaults[grade] ?? rangeDefaults[1];

const representations = /** @type {Representation[]} */ (['boxes', 'field', 'number-line', 'place-table', 'symbolic']);
const prerequisites = [
  ['decomposition', 'quantity'],
  ['bundling', 'decomposition'],
  ['unbundling', 'bundling'],
  ['place-value', 'bundling'],
  ['place-value', 'unbundling']
];

export const competencyGraph = Object.freeze({
  competencies: [
    ['quantity', 'match', [1, 2]],
    ['decomposition', 'split', [1, 2, 3]],
    ['bundling', 'group', [1, 2, 3]],
    ['unbundling', 'ungroup', [1, 2, 3]],
    ['place-value', 'represent', [1, 2, 3]]
  ].map(([id, mechanic, grades]) => ({
    id, objective: id, mechanic, grades, representations, subject: curriculum.subject,
    area: 'numbers-and-data', countries: [curriculum.country], curriculum: curriculum.id,
    curriculumReference: 'Anlage A, neunter Teil A, Mathematik, Zahlen und Daten',
    methods: ['enactive-iconic-symbolic', 'guided-discovery', 'scaffolding', 'universal-design-for-learning'],
    sources: sourceReferences.map(source => source.id), version: '1',
    review: 'provisional', evaluation: 'not-evaluated'
  })),
  relations: [
    ...prerequisites.map(([from, to]) => ({ from, to, type: 'prerequisite' })),
    { from: 'bundling', to: 'unbundling', type: 'related' },
    { from: 'unbundling', to: 'bundling', type: 'related' },
    { from: 'decomposition', to: 'place-value', type: 'supports' },
    { from: 'place-value', to: 'quantity', type: 'applies' },
    { from: 'bundling', to: 'place-value', type: 'transfersTo' }
  ]
});

export const observationRules = Object.freeze({
  version: '1', difficultiesBeforeOffer: 2, independentTasks: 2, consolidatedTasks: 3,
  consolidatedRepresentations: 2, consolidationDays: 2, maxEvents: 240,
  maxUndo: 40
});

const task = (id, competency, kind, value, part, transfer = false) => ({ id, competency, kind, value, part, transfer });
const range10 = [
  task('quantity-7', 'quantity', 'quantity', 7),
  task('split-8', 'decomposition', 'decomposition', 8, 3),
  task('bundle-10', 'bundling', 'bundle', 10, 0),
  task('unbundle-10', 'unbundling', 'unbundle', 10, 1),
  task('represent-6', 'place-value', 'build', 6, undefined, true)
];
const range20 = [
  task('quantity-13', 'quantity', 'quantity', 13),
  task('split-17', 'decomposition', 'decomposition', 17, 7),
  task('bundle-20', 'bundling', 'bundle', 20, 0),
  task('unbundle-20', 'unbundling', 'unbundle', 20, 1),
  task('represent-19', 'place-value', 'place', 19, 0),
  task('bundle-10-transfer', 'bundling', 'bundle', 10, 0, true)
];
const range100 = [
  task('quantity-44', 'quantity', 'quantity', 44),
  task('split-47', 'decomposition', 'decomposition', 47, 40),
  task('bundle-90', 'bundling', 'bundle', 90, 0),
  task('unbundle-60', 'unbundling', 'unbundle', 60, 1),
  task('represent-72', 'place-value', 'place', 72, 1),
  task('bundle-100-transfer', 'bundling', 'bundle', 100, 1, true)
];
const range1000 = [
  task('quantity-81', 'quantity', 'quantity', 81),
  task('split-310', 'decomposition', 'decomposition', 310, 300),
  task('bundle-200', 'bundling', 'bundle', 200, 1),
  task('unbundle-300', 'unbundling', 'unbundle', 300, 2),
  task('represent-342', 'place-value', 'place', 342, 2),
  task('represent-102-transfer', 'place-value', 'place', 102, 0, true)
];

export const numberWorkshop = Object.freeze({
  id: 'number-workshop', version: '1', subject: curriculum.subject,
  representations, defaultRepresentation: 'boxes', defaultBundling: 'manual',
  bundling: ['manual', 'automatic'], defaultMode: 'exploration',
  ranges: [
    { max: 10, grades: [1], ticks: 2, tasks: range10 },
    { max: 20, grades: [1], ticks: 4, tasks: range20 },
    { max: 100, grades: [1, 2], ticks: 4, tasks: range100 },
    { max: 1000, grades: [2, 3], ticks: 4, tasks: range1000 }
  ],
  exploratoryActions: { add: 'quantity', remove: 'quantity', bundle: 'bundling', unbundle: 'unbundling' },
  motivation: { enabled: true },
  companion: { provider: 'local', externalEnabled: false },
  maxFieldCapacity: 100
});

export function numberRange(max) {
  return numberWorkshop.ranges.find(range => range.max === max);
}
