import {
  competencyGraph, curriculum, defaultRangeFor, learningModes, numberRange, numberWorkshop, observationRules as rules
} from '../../config/workshops.js';
import { isBoard, moveUnits, placeValuesOf, totalOf } from '../model/number-board.js';
import { checkAnswer, startingBoard } from '../model/number-tasks.js';
import { chooseFoundation, learningProgress } from '../model/learning-progress.js';
import { appendObservation, isWorkshopSession, recordSupport, sessionFor, validEvents } from '../model/workshop-session.js';
import { validateNumberWorkshop } from '../model/workshop-config.js';

validateNumberWorkshop(numberWorkshop, curriculum, competencyGraph, rules);

const schemaVersion = 1;
const revealingQuantity = new Set(['boxes', 'number-line', 'place-table', 'symbolic']);
const revealingPlace = new Set(['boxes', 'place-table']);

export function taskForWorkshop(id, range) {
  return numberRange(range)?.tasks.find(task => task.id === id);
}

const displayFor = task => task?.kind === 'quantity' ? 'field' : task?.kind === 'place' || task?.kind === 'decomposition'
  ? 'symbolic' : numberWorkshop.defaultRepresentation;

function tasksForMode(range, mode) {
  if (mode === 'exploration') return [];
  return numberRange(range).tasks.filter(task => learningModes[mode].transfer || !task.transfer);
}

function changeTask(workspace, mode, range, id) {
  const tasks = tasksForMode(range, mode);
  const task = tasks.find(candidate => candidate.id === id) ?? tasks[0];
  return {
    ...workspace, session: sessionFor(mode, range, task), representation: displayFor(task),
    counts: task ? startingBoard(task, range) : workspace.session.range === range &&
      workspace.session.mode === 'exploration' ? workspace.counts : placeValuesOf(0),
    undo: []
  };
}

export function newWorkspace(grade) {
  const range = defaultRangeFor(grade);
  return {
    schema: schemaVersion, bundling: numberWorkshop.defaultBundling, representation: numberWorkshop.defaultRepresentation,
    session: sessionFor(numberWorkshop.defaultMode, range), counts: placeValuesOf(0), undo: [], events: [],
    returnTo: null, exploration: { range, counts: placeValuesOf(0) }
  };
}

const validSession = session => isWorkshopSession(session, numberRange, tasksForMode);

export function restoreWorkspace(stored, grade) {
  if (!stored || stored.schema !== schemaVersion || !validSession(stored.session)) return newWorkspace(grade);
  const { session, representation, bundling, undo, counts, exploration } = stored;
  if (!isBoard(counts, session.range) || !numberWorkshop.representations.includes(representation) ||
      !numberWorkshop.bundling.includes(bundling)) return newWorkspace(grade);
  return {
    schema: schemaVersion, counts, session, bundling, representation,
    events: validEvents(stored.events, numberWorkshop, competencyGraph, rules, taskForWorkshop),
    undo: Array.isArray(undo) ? undo.slice(-rules.maxUndo).filter(item => isBoard(item, session.range)) : [],
    returnTo: validSession(stored.returnTo) && stored.returnTo.taskId ? stored.returnTo : null,
    exploration: exploration && numberRange(exploration.range) && isBoard(exploration.counts, exploration.range)
      ? exploration : { range: defaultRangeFor(grade), counts: placeValuesOf(0) }
  };
}

export function workshopTask(workspace) {
  return taskForWorkshop(workspace.session.taskId, workspace.session.range);
}

function observed(workspace, outcome, exploratoryCompetency) {
  const events = appendObservation(workspace.events, {
    session: workspace.session, task: workshopTask(workspace), workshop: numberWorkshop,
    rules, representation: workspace.representation, outcome, exploratoryCompetency
  }, rules.maxEvents);
  return { ...workspace, events };
}

function retainExploration(workspace) {
  return workspace.session.mode === 'exploration'
    ? { ...workspace, exploration: { range: workspace.session.range, counts: workspace.counts } }
    : workspace;
}

export function selectMode(workspace, mode, range = workspace.session.range) {
  if (!Object.hasOwn(learningModes, mode) || !numberRange(range)) return workspace;
  if (mode === workspace.session.mode && range === workspace.session.range) return workspace;
  const saved = retainExploration(workspace);
  const next = changeTask({ ...saved, returnTo: null }, mode, range);
  if (mode === 'exploration' && saved.exploration.range === range) {
    return { ...next, counts: saved.exploration.counts };
  }
  return next;
}

export function selectRepresentation(workspace, representation) {
  if (!numberWorkshop.representations.includes(representation)) return workspace;
  const task = workshopTask(workspace);
  const showsAnswer = task?.kind === 'quantity' && revealingQuantity.has(representation) ||
    task?.kind === 'place' && revealingPlace.has(representation);
  const session = showsAnswer && !workspace.session.solved
    ? recordSupport(workspace.session, 'representation') : workspace.session;
  return { ...workspace, representation, session };
}

export function selectBundling(workspace, bundling) {
  if (!numberWorkshop.bundling.includes(bundling)) return workspace;
  return { ...workspace, bundling };
}

export function canMoveBoard(workspace) {
  const task = workshopTask(workspace);
  return !workspace.session.paused && !workspace.session.solved &&
    (!task || ['bundle', 'unbundle', 'build'].includes(task.kind));
}

export function usesManualBundling(task) {
  return task?.kind === 'bundle' || task?.kind === 'unbundle';
}

export function editBoard(workspace, action) {
  if (!canMoveBoard(workspace)) return workspace;
  if (action.type === 'undo') {
    const previous = workspace.undo.at(-1);
    return previous ? retainExploration({ ...workspace, counts: previous, undo: workspace.undo.slice(0, -1) }) : workspace;
  }
  const counts = moveUnits(workspace.counts, action, {
    max: workspace.session.range, automatic: workspace.bundling === 'automatic' && !usesManualBundling(workshopTask(workspace))
  });
  if (!counts) return workspace;
  const next = retainExploration({
    ...workspace, counts, undo: [...workspace.undo, workspace.counts].slice(-rules.maxUndo)
  });
  if (workspace.session.mode !== 'exploration') return next;
  return observed(next, 'explored', numberWorkshop.exploratoryActions[action.type]);
}

export function pauseWorkshop(workspace, paused) {
  if (workspace.session.paused === paused) return workspace;
  const next = { ...workspace, session: { ...workspace.session, paused } };
  return paused && !next.session.solved && workshopTask(next) ? observed(next, 'paused') : next;
}

export function useGuidance(workspace, step) {
  if (!workshopTask(workspace) || workspace.session.solved || workspace.session.paused) return workspace;
  return { ...workspace, session: recordSupport(workspace.session, step) };
}

export function answerWorkshop(workspace, answer) {
  const task = workshopTask(workspace);
  const { session } = workspace;
  if (!task || session.solved || session.paused) return { workspace, correct: null };
  const correct = checkAnswer(task, answer, workspace.counts, session.range);
  if (correct === null) return { workspace, correct };
  const next = { ...workspace, session: { ...session, attempts: session.attempts + 1, solved: correct } };
  return { workspace: observed(next, correct ? 'correct' : 'incorrect'), correct };
}

export function nextWorkshopTask(workspace) {
  const { session } = workspace;
  if (!session.taskId || session.paused || workspace.returnTo) return workspace;
  const tasks = tasksForMode(session.range, session.mode);
  const index = tasks.findIndex(task => task.id === session.taskId);
  if (index >= tasks.length - 1) return workspace;
  const next = session.solved ? workspace : observed(workspace, 'skipped');
  return changeTask(next, session.mode, session.range, tasks[index + 1].id);
}

export function restartWorkshop(workspace) {
  const { session } = workspace;
  return workspace.returnTo || !session.taskId ? workspace : changeTask(workspace, session.mode, session.range);
}

export function foundationOffer(workspace) {
  const task = workshopTask(workspace);
  const { session } = workspace;
  if (!task || workspace.returnTo || session.solved || session.attempts < rules.difficultiesBeforeOffer) return null;
  return chooseFoundation({
    events: workspace.events, task, currentRange: session.range, workshop: numberWorkshop, graph: competencyGraph, rules
  });
}

export function openFoundation(workspace) {
  const offer = foundationOffer(workspace);
  if (!offer) return workspace;
  return changeTask({ ...workspace, returnTo: workspace.session }, 'guided', offer.range, offer.taskId);
}

export function revisitOriginal(workspace) {
  const original = workspace.returnTo;
  if (!original) return workspace;
  return changeTask({ ...workspace, returnTo: null }, original.mode, original.range, original.taskId);
}

export function workshopPosition(workspace) {
  const { session } = workspace;
  const tasks = tasksForMode(session.range, session.mode);
  const index = tasks.findIndex(task => task.id === session.taskId);
  return { index, length: tasks.length };
}

export function workshopReport(stored, grade) {
  const { events } = restoreWorkspace(stored, grade);
  return competencyGraph.competencies.map(competency => ({
    competency, progress: learningProgress(events, competency.id, rules)
  }));
}

export function exploredOrTried(workspace) {
  return totalOf(workspace.counts) > 0 || workspace.events.some(event => ['correct', 'explored'].includes(event.outcome));
}

export function returnToNumberTask(workspace, { mode, range, taskId }) {
  const { session } = workspace;
  if (session.mode === mode && session.range === range && session.taskId === taskId) return workspace;
  if (!Object.hasOwn(learningModes, mode) || !numberRange(range) ||
      !tasksForMode(range, mode).some(task => task.id === taskId)) return workspace;
  return changeTask({ ...workspace, returnTo: null }, mode, range, taskId);
}
