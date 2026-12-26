import { languageWorkshop } from '../../config/language-content.js';
import { workshopLinks } from '../../config/workshop-links.js';
import { competencyGraph, learningModes, numberRange } from '../../config/workshops.js';
import { validateGraph } from '../model/workshop-config.js';

const combined = {
  competencies: [...competencyGraph.competencies, ...languageWorkshop.competencies],
  relations: [
    ...competencyGraph.relations, ...languageWorkshop.relations,
    ...workshopLinks.map(link => ({ from: link.language.competency, to: link.number.competency, type: link.type }))
  ]
};
validateGraph(combined);

for (const link of workshopLinks) {
  const numberTask = numberRange(link.number.range)?.tasks.find(task => task.id === link.number.taskId);
  const languageTask = languageWorkshop.tasks.find(task => task.id === link.language.taskId);
  if (numberTask?.competency !== link.number.competency || languageTask?.competency !== link.language.competency) {
    throw new Error('Invalid cross-workshop link');
  }
}

export function availableLanguageLink(workspace) {
  const { taskId, range, solved, paused } = workspace.session;
  if (!taskId || solved || paused) return null;
  return workshopLinks.find(link => link.number.taskId === taskId && link.number.range === range) ?? null;
}

export function createBridge(numberWorkspace) {
  const link = availableLanguageLink(numberWorkspace);
  return link ? { id: link.id, mode: numberWorkspace.session.mode } : null;
}

export function resolveBridge(bridge) {
  if (!bridge || !Object.hasOwn(learningModes, bridge.mode) || bridge.mode === 'exploration') return null;
  return workshopLinks.find(link => link.id === bridge.id) ?? null;
}
