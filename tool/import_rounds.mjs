import { writeFile } from 'node:fs/promises';
import { resolve } from 'node:path';
import { pathToFileURL } from 'node:url';
import { readingVariety } from './reading_variety.mjs';
import { additionalMath, additionalReading } from './round_extensions.mjs';
import { focusedArithmetic } from './focused_arithmetic.mjs';
import { themedArithmetic } from './round_interest_stories.mjs';
import { mathTopicLabels, mathTopicTasks } from './math_topic_rounds.mjs';

const [prototype, target = 'assets/rounds.json'] = process.argv.slice(2);
if (!prototype) throw new Error('Provide the checked-out local prototype path');
const { content } = await import(pathToFileURL(resolve(prototype, 'config/content.js')));
if (!content.readingTasks) throw new Error('The local prototype does not contain its reading rounds');

const themeLabels = {
  nature: 'Natur & Pflanzen',
  pets: 'Tiere & Tierpflege',
  horses: 'Pferde & Reiten',
  unicorns: 'Einhörner & Fabelwesen',
  fantasy: 'Märchen & Magie',
  music: 'Musik & Tanz',
  baking: 'Kochen & Backen',
  fashion: 'Mode & Gestaltung',
  art: 'Kunst & Basteln',
  space: 'Weltraum',
  dinosaurs: 'Dinosaurier',
  vehicles: 'Technik & Erfindungen',
};
const labels = {
  'round.math.addition': 'Addieren',
  'round.math.subtraction': 'Subtrahieren',
  'round.math.multiplication': 'Multiplizieren',
  'round.math.division': 'Dividieren',
  ...mathTopicLabels,
  'round.reading.detail': 'Eine Information im Text finden',
  'round.reading.sequence': 'Eine Abfolge aus dem Text erkennen',
  'round.reading.inference': 'Aus dem Text etwas erschließen',
  'round.reading.purpose': 'Einen Zweck oder eine Absicht im Text erkennen',
};

const mathObjectives = {'+': 'addition', '−': 'subtraction', '×': 'multiplication', '÷': 'division'};
const readingObjectives = {
  'lesen-1-07': 'inference', 'lesen-2-01': 'sequence', 'lesen-2-03': 'purpose',
  'lesen-2-08': 'inference', 'lesen-2-11': 'inference', 'lesen-2-12': 'inference',
};

const flatten = source => Object.entries(source).flatMap(([grade, tasks]) =>
  tasks.map((task, index) => ({ ...task, grade: Number(grade), sourceIndex: index }))
);
function arithmetic({sourceIndex, ...task}) {
  const operation = mathObjectives[task.op];
  const contexts = Object.fromEntries(content.interests
    .filter(interest => interest.stories?.length)
    .map(interest => {
      if (sourceIndex == null || !['addition', 'subtraction'].includes(operation)) {
        return [interest.id, themedArithmetic(interest.id, task)];
      }
      const story = interest.stories[sourceIndex % interest.stories.length];
      const operationText = operation === 'addition' ? story.add : story.subtract;
      return [interest.id, `${story.start.replace('{a}', task.a)} ${operationText.replace('{b}', task.b)} Wie viele sind es jetzt?`];
    }));
  for (const id of Object.keys(themeLabels)) contexts[id] ??= themedArithmetic(id, task);
  return {...task, competency: `round.math.${operation}`, contexts};
}
const math = [...flatten(content.tasks), ...additionalMath].map(arithmetic);
const reading = [...flatten(content.readingTasks), ...additionalReading,...readingVariety]
  .map(({sourceIndex: _index, ...task}) => ({
    ...task, competency: task.competency ?? `round.reading.${readingObjectives[task.id] ?? 'detail'}`,
  }));

const output = {
  version: 1, mathRoundSize: content.roundSize, readingRoundSize: content.readingRoundSize, labels,
  themes: themeLabels,
  foundations: {
    'round.math.addition':['split-8','split-36','split-420','split-420'],
    'round.math.subtraction':['split-17','split-36','split-420','split-420'],
    'round.math.multiplication':['bundle-10','bundle-20','bundle-90','bundle-200'],
    'round.math.division':['unbundle-10','unbundle-20','unbundle-60','unbundle-300'],
    'round.reading.detail':['words-rabbit','instruction-colors','reading-window','reading-lantern'],
    'round.reading.sequence':['syllables-flower','instruction-colors','instruction-cards','stories-note'],
    'round.reading.inference':['words-rabbit','sentences-actions','reading-lantern','reading-window'],
    'round.reading.purpose':['letters-rose','sentences-actions','reading-window','reading-lantern'],
  },
  math: [...math, ...mathTopicTasks], mathPractice: focusedArithmetic.map(arithmetic), reading,
};
await writeFile(target, JSON.stringify(output, null, 2) + '\n');
