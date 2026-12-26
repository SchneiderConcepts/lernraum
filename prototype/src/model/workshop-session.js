import { learningModes } from '../../config/workshops.js';

export const EVENT_VERSION = 1;
export const supportKinds = Object.freeze(['prompt', 'example', 'representation']);

export function sessionFor(mode, range, task) {
  return { mode, range, taskId: task?.id ?? null, attempts: 0, solved: false, supports: [], paused: false };
}

export function isWorkshopSession(session, hasScope, tasksForMode, hasExplorationTask = false) {
  if (!session || !hasScope(session.range) || !Object.hasOwn(learningModes, session.mode)) return false;
  const hasTask = session.mode === 'exploration' && !hasExplorationTask
    ? session.taskId === null
    : tasksForMode(session.range, session.mode).some(task => task.id === session.taskId);
  return hasTask && Number.isSafeInteger(session.attempts) && session.attempts >= 0 &&
    typeof session.solved === 'boolean' && typeof session.paused === 'boolean' && Array.isArray(session.supports) &&
    session.supports.every(kind => supportKinds.includes(kind));
}

export function recordSupport(session, kind) {
  if (!supportKinds.includes(kind) || session.supports.includes(kind)) return session;
  return { ...session, supports: [...session.supports, kind] };
}

export function localDay() {
  const today = new Date();
  const year = today.getFullYear();
  const month = String(today.getMonth() + 1).padStart(2, '0');
  return `${year}-${month}-${String(today.getDate()).padStart(2, '0')}`;
}

export function appendObservation(events, context, limit) {
  const { session, task, workshop, rules, representation, outcome, exploratoryCompetency = null, day = localDay() } = context;
  if (!learningModes[session.mode].observe && outcome !== 'explored') return events;
  if (outcome === 'explored' && events.some(event => event.outcome === 'explored' && event.competency === exploratoryCompetency)) return events;
  const novel = task ? !events.some(event => event.task === task.id && ['correct', 'incorrect'].includes(event.outcome)) : false;
  const entry = {
    version: EVENT_VERSION, workshop: workshop.id, workshopVersion: workshop.version, rules: rules.version,
    mode: session.mode, range: session.range, day, competency: task?.competency ?? exploratoryCompetency, task: task?.id ?? null,
    representation, support: [...session.supports], outcome,
    transfer: Boolean(task?.transfer && novel && learningModes[session.mode].transfer && outcome === 'correct')
  };
  return [...events.slice(-(limit - 1)), entry].slice(-limit);
}

export function validEvents(events, workshop, graph, rules, findTask, hasScope = range => workshop.ranges.some(item => item.max === range)) {
  if (!Array.isArray(events)) return [];
  const competencies = new Set(graph.competencies.map(item => item.id));
  return events.slice(-rules.maxEvents).filter(event => {
    if (!event || event.version !== EVENT_VERSION || event.workshop !== workshop.id ||
        typeof event.workshopVersion !== 'string' || typeof event.rules !== 'string' ||
        !workshop.representations.includes(event.representation) || !Object.hasOwn(learningModes, event.mode) ||
        typeof event.day !== 'string' || !/^\d{4}-\d{2}-\d{2}$/.test(event.day) ||
        !hasScope(event.range) ||
        !['correct', 'incorrect', 'paused', 'skipped', 'explored'].includes(event.outcome) || !Array.isArray(event.support) ||
        event.support.some(kind => !supportKinds.includes(kind)) || typeof event.transfer !== 'boolean') return false;
    if (event.mode === 'exploration') {
      return event.outcome === 'explored' && event.task === null && (event.competency === null || competencies.has(event.competency)) && !event.transfer;
    }
    const task = findTask(event.task, event.range);
    return task?.competency === event.competency && event.outcome !== 'explored' &&
      (!event.transfer || (task.transfer && learningModes[event.mode].transfer && event.outcome === 'correct'));
  });
}
