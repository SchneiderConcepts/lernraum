import { learningModes } from '../../config/workshops.js';

const evidenceRank = Object.freeze({
  notAssessed: 0, exploring: 0, emerging: 1, developing: 2, demonstratedWithSupport: 3,
  demonstratedIndependently: 4, consolidated: 5, transferDemonstrated: 6
});

export function learningProgress(events, competency, rules) {
  const attempts = events.filter(event => event.competency === competency && event.rules === rules.version &&
    ['correct', 'incorrect'].includes(event.outcome));
  const correct = attempts.filter(event => event.outcome === 'correct');
  const independent = correct.filter(event => !event.support.length);
  const supported = correct.length - independent.length;
  const evidence = independent.filter(event => learningModes[event.mode]?.qualifying);
  const independentTasks = new Set(evidence.map(event => event.task));
  const representations = new Set(evidence.map(event => event.representation));
  const days = new Set(evidence.map(event => event.day));
  const distinctObserved = new Set(attempts.map(event => event.task)).size;
  const paused = events.filter(event => event.competency === competency && event.outcome === 'paused').length;
  const supportKinds = [...new Set(attempts.flatMap(event => event.support))];
  const skipped = events.filter(event => event.competency === competency && event.outcome === 'skipped').length;
  const recent = attempts.filter(event => learningModes[event.mode]?.qualifying).slice(-rules.consolidatedTasks);
  const stable = recent.length >= rules.consolidatedTasks && recent.every(event => event.outcome === 'correct' && !event.support.length);

  let status = events.some(event => event.outcome === 'explored' && event.competency === competency) ? 'exploring' : 'notAssessed';
  if (attempts.length) status = 'emerging';
  if (independent.length) status = 'developing';
  if (supported && independentTasks.size < rules.independentTasks) status = 'demonstratedWithSupport';
  if (independentTasks.size >= rules.independentTasks) status = 'demonstratedIndependently';
  if (independentTasks.size >= rules.consolidatedTasks && days.size >= rules.consolidationDays &&
      representations.size >= rules.consolidatedRepresentations && stable) status = 'consolidated';
  if (independentTasks.size >= rules.independentTasks && evidence.some(event => event.transfer)) status = 'transferDemonstrated';
  return {
    status, correct: correct.length, attempts: attempts.length, distinctObserved, independent: independent.length,
    supported, supportKinds, paused, skipped, representations: [...representations], days: days.size, stable
  };
}

export function chooseFoundation({ events, task, currentRange, workshop, graph, rules }) {
  const candidates = graph.relations.filter(edge => edge.from === task.competency && edge.type === 'prerequisite');
  const ranked = candidates.map(({ to }) => ({ competency: to, progress: learningProgress(events, to, rules) }));
  ranked.sort((first, second) => evidenceRank[first.progress.status] - evidenceRank[second.progress.status]);
  for (const { competency, progress } of ranked) {
    if (evidenceRank[progress.status] >= evidenceRank.demonstratedIndependently) continue;
    const ranges = workshop.ranges.filter(range => range.max <= currentRange);
    for (const range of ranges) {
      const exercise = range.tasks.find(item => item.competency === competency && !item.transfer);
      if (exercise) return { competency, range: range.max, taskId: exercise.id };
    }
  }
  return null;
}
