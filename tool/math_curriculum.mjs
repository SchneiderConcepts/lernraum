import { readFile, mkdir, writeFile } from 'node:fs/promises';
import { dirname } from 'node:path';

const [source = 'tool/math_curriculum.txt', target = 'assets/curriculum/math.json'] = process.argv.slice(2);
const groups = {
  numbers: 'Zahlen und Daten',
  operations: 'Operationen',
  measures: 'Größen',
  geometry: 'Ebene und Raum',
};

function area(grade, index) {
  if (index <= (grade === 4 ? 3 : 2)) return groups.numbers;
  if (index <= 5) return groups.operations;
  if (index <= 7) return groups.measures;
  return groups.geometry;
}

function readTask(row, choiceIndex) {
  const [kind, prompt, response, hint, explanation, visual, context] = row.split('|').map(value => value.trim());
  if (!prompt || !response || !hint || !explanation) throw new Error('Unvollständige Aufgabe');
  const common = { prompt, hint, explanation, ...(visual && { visual }), ...(context && { context }) };
  const labels = response.split('~').map(value => value.trim());
  if (labels.some(label => !label) || new Set(labels).size !== labels.length) throw new Error('Ungültige Antworten');
  switch (kind) {
    case 'c': {
      if (labels.length < 2) throw new Error('Auswahlaufgabe benötigt mindestens zwei Optionen');
      const shift = choiceIndex % labels.length;
      const options = [...labels.slice(shift), ...labels.slice(0, shift)];
      return { kind: 'choice', ...common, options, answer: labels[0] };
    }
    case 'n':
      if (!/^-?\d{1,12}$/.test(response)) throw new Error('Zahlenantwort ist keine ganze Zahl');
      return { kind: 'number', ...common, answer: response };
    case 'o':
      if (labels.length < 2) throw new Error('Reihenfolge benötigt mindestens zwei Schritte');
      return { kind: 'order', ...common, sequence: labels };
    case 'w':
      return { kind: 'work', ...common, steps: labels };
    default:
      throw new Error(`Unbekannter Aufgabentyp: ${kind}`);
  }
}

const goals = [];
let choiceIndex = 0;
const input = await readFile(source, 'utf8');
for (const [index, raw] of input.split(/\r?\n/).entries()) {
  const row = raw.trim();
  if (!row) continue;
  try {
    if (row.startsWith('#')) {
      const match = row.match(/^#(M([1-4])\.(0[1-9]|10))\|(.+)$/);
      if (!match) throw new Error('Ungültige Zielüberschrift');
      const [, id, grade, number, title] = match;
      goals.push({ id, area: area(Number(grade), Number(number)), title: title.trim(), tasks: [] });
    } else {
      const goal = goals.at(-1);
      if (!goal) throw new Error('Aufgabe steht vor dem ersten Ziel');
      goal.tasks.push(readTask(row, choiceIndex));
      if (row.startsWith('c|')) choiceIndex++;
    }
  } catch (error) {
    throw new Error(`${source}:${index + 1}: ${error.message}`, { cause: error });
  }
}
if (goals.length !== 40 || new Set(goals.map(({ id }) => id)).size !== 40 || goals.some(({ tasks }) => !tasks.length)) {
  throw new Error('Erwartet werden vier vollständige Stufen mit je zehn eindeutigen Zielen');
}
await mkdir(dirname(target), { recursive: true });
await writeFile(target, JSON.stringify(goals, null, 2) + '\n');
