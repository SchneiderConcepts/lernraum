import { addWorkshops } from './more_workshops.mjs';
import { extendNumberRelations } from './number_relations.mjs';
import { extendCatalog } from './native_content.mjs';
import { writeFile } from 'node:fs/promises';
import { resolve } from 'node:path';
import { pathToFileURL } from 'node:url';

const [prototype, target = 'assets/workshops.json'] = process.argv.slice(2);
if (!prototype) throw new Error('Provide the checked-out prototype repository path');
const load = name => import(pathToFileURL(resolve(prototype, 'config', name)));
const { numberWorkshop, competencyGraph, observationRules } = await load('workshops.js');
const { languageWorkshop, languageResources } = await load('language-content.js');
const { workshopLinks } = await load('workshop-links.js');

const output = {
  version: 1,
  number: numberWorkshop.ranges.flatMap(({ max, tasks }) => tasks.map(task => ({ ...task, range: max }))),
  language: languageWorkshop.tasks.map(task => {
    if (task.validation.strategy !== 'dictionary') return task;
    return {
      ...task,
      validation: {
        ...task.validation,
        acceptedVariants: task.validation.entries.flatMap(key => languageResources[key].acceptedVariants),
      },
    };
  }),
  languageResources,
  graph: {
    competencies: [...competencyGraph.competencies, ...languageWorkshop.competencies],
    relations: [
      ...competencyGraph.relations, ...languageWorkshop.relations,
      ...workshopLinks.map(link => ({
        from: link.language.competency, to: link.number.competency, type: link.type,
      })),
    ],
  },
  rules: {
    ...observationRules,
    difficultyTasks: 2,
    recentTasks: 6,
    consolidationRevisits: 1,
    revisitAfterDays: 1,
    recallAfterDays: 3,
    consolidationRate: 0.8,
  },
  workshopLinks: [...workshopLinks],
};
extendCatalog(output);
extendNumberRelations(output);
addWorkshops(output);
await writeFile(target, JSON.stringify(output, null, 2) + '\n');
