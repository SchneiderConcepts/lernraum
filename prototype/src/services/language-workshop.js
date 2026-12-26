import { languageWorkshop } from '../../config/language-content.js';
import { curriculum, learningModes, observationRules as rules } from '../../config/workshops.js';
import { startingLanguageAnswer, validateLanguageAnswer, validateLanguageTasks } from '../model/language-validation.js';
import { chooseFoundation, learningProgress } from '../model/learning-progress.js';
import { changeTokenOrder, isTokenOrder } from '../model/ordered-tokens.js';
import { appendObservation, isWorkshopSession, recordSupport, sessionFor, validEvents } from '../model/workshop-session.js';
import { resolveBridge } from './workshop-links.js';

validateLanguageTasks(languageWorkshop);

const schema = 1;
const hasGrade = grade => curriculum.grades.includes(grade);
const representation = 'tiles';

const gradeRanges = curriculum.grades.map(max => ({
  max, tasks: languageWorkshop.tasks.filter(task => task.grade === max)
}));

const scope = { ...languageWorkshop, ranges: gradeRanges };
const graph = { competencies: languageWorkshop.competencies, relations: languageWorkshop.relations };

function tasksAt(grade, mode) {
  return languageWorkshop.tasks.filter(task => task.grade === grade && (learningModes[mode].transfer || !task.transfer));
}

export function findLanguageTask(id, grade) {
  return languageWorkshop.tasks.find(task => task.id === id && task.grade === grade);
}

export function languageTask(workspace) {
  return findLanguageTask(workspace.session.taskId, workspace.session.range);
}

function changeTask(workspace, mode, grade, id) {
  const tasks = tasksAt(grade, mode);
  const task = tasks.find(candidate => candidate.id === id) ?? tasks[0];
  return { ...workspace, session: sessionFor(mode, grade, task), tokens: startingLanguageAnswer(task), undo: [] };
}

export function freshLanguageWorkspace(grade) {
  return changeTask({ schema, events: [], bridge: null, returnTo: null, readable: false }, 'exploration', hasGrade(grade) ? grade : 1);
}

const validSession = session => isWorkshopSession(session, hasGrade, tasksAt, true);

const slotsFor = task => new Set(task.tiles.map(tile => tile.id));

function validDrafts(stored) {
  if (!validSession(stored?.session)) return null;
  const task = findLanguageTask(stored.session.taskId, stored.session.range);
  const available = slotsFor(task);
  if (!isTokenOrder(stored.tokens, available)) return null;
  return {
    session: stored.session, tokens: stored.tokens,
    undo: Array.isArray(stored.undo) ? stored.undo.slice(-rules.maxUndo).filter(order => isTokenOrder(order, available)) : [],
    returnTo: validSession(stored.returnTo) && stored.returnTo.taskId ? stored.returnTo : null
  };
}

export function restoreLanguageWorkspace(stored, grade) {
  if (stored?.schema !== schema) return freshLanguageWorkspace(grade);
  const events = validEvents(stored.events, scope, graph, rules, findLanguageTask, hasGrade);
  const readable = stored.readable === true;
  const drafts = validDrafts(stored);
  if (!drafts) return { ...freshLanguageWorkspace(grade), events, readable };
  return {
    schema, ...drafts, events, readable,
    bridge: resolveBridge(stored.bridge)
      ? { id: stored.bridge.id, mode: stored.bridge.mode, previous: validDrafts(stored.bridge.previous) } : null
  };
}

export function setLanguageReadable(workspace, readable) {
  return readable === workspace.readable ? workspace : { ...workspace, readable };
}

function observe(workspace, outcome) {
  const task = languageTask(workspace);
  const events = appendObservation(workspace.events, {
    session: workspace.session, task: outcome === 'explored' ? null : task, workshop: scope,
    rules, representation, outcome, exploratoryCompetency: outcome === 'explored' ? task.competency : null
  }, rules.maxEvents);
  return { ...workspace, events };
}

export function chooseLanguageTask(workspace, { mode = workspace.session.mode, grade = workspace.session.range, id } = {}) {
  if (!Object.hasOwn(learningModes, mode) || !hasGrade(grade)) return workspace;
  if (id && !tasksAt(grade, mode).some(task => task.id === id)) return workspace;
  const { session } = workspace;
  const sameGrade = grade === session.range;
  const target = id ?? (sameGrade && tasksAt(grade, mode).some(task => task.id === session.taskId) ? session.taskId : null);
  if (sameGrade && mode === session.mode && (!target || target === session.taskId)) return workspace;
  const previous = session.mode !== 'exploration' && !session.solved ? observe(workspace, 'skipped') : workspace;
  return changeTask({ ...previous, returnTo: null }, mode, grade, target);
}

export function changeLanguageTokens(workspace, action) {
  if (workspace.session.solved || workspace.session.paused) return workspace;
  if (action.type === 'undo') {
    const tokens = workspace.undo.at(-1);
    return tokens ? { ...workspace, tokens, undo: workspace.undo.slice(0, -1) } : workspace;
  }
  const task = languageTask(workspace);
  const tokens = changeTokenOrder(workspace.tokens, action, slotsFor(task));
  if (tokens === workspace.tokens) return workspace;
  const next = { ...workspace, tokens, undo: [...workspace.undo, workspace.tokens].slice(-rules.maxUndo) };
  return workspace.session.mode === 'exploration' ? observe(next, 'explored') : next;
}

export function setLanguagePaused(workspace, paused) {
  if (workspace.session.paused === paused) return workspace;
  const next = { ...workspace, session: { ...workspace.session, paused } };
  return paused && !next.session.solved ? observe(next, 'paused') : next;
}

export function useLanguageGuidance(workspace, step) {
  if (workspace.session.paused || workspace.session.solved || workspace.session.mode === 'exploration') return workspace;
  return { ...workspace, session: recordSupport(workspace.session, step) };
}

export function answerLanguageTask(workspace) {
  const { session, tokens } = workspace;
  if (session.paused || session.solved || session.mode === 'exploration') return { workspace, correct: null };
  const correct = validateLanguageAnswer(languageTask(workspace), tokens);
  if (correct === null) return { workspace, correct };
  const next = { ...workspace, session: { ...session, attempts: session.attempts + 1, solved: correct } };
  return { workspace: observe(next, correct ? 'correct' : 'incorrect'), correct };
}

export function languageTaskOptions(workspace) {
  return tasksAt(workspace.session.range, workspace.session.mode);
}

export function nextLanguageTask(workspace) {
  const options = languageTaskOptions(workspace);
  const index = options.findIndex(item => item.id === workspace.session.taskId);
  const next = options[index + 1];
  return next ? chooseLanguageTask(workspace, { id: next.id }) : workspace;
}

export function retryLanguageTask(workspace) {
  const { mode, range, taskId } = workspace.session;
  return changeTask(workspace, mode, range, taskId);
}

export function startLanguageBridge(workspace, bridge) {
  const link = resolveBridge(bridge);
  if (!link) return workspace;
  const task = languageWorkshop.tasks.find(item => item.id === link.language.taskId);
  if (workspace.bridge?.id === bridge.id && workspace.bridge.mode === bridge.mode &&
      workspace.session.taskId === task.id && workspace.session.mode === 'guided') return workspace;
  const previous = workspace.bridge?.previous ?? validDrafts(workspace);
  return changeTask({ ...workspace, bridge: { ...bridge, previous }, returnTo: null }, 'guided', task.grade, task.id);
}

export function endLanguageBridge(workspace) {
  return { ...workspace, ...workspace.bridge?.previous, bridge: null };
}

export function languageFoundationOffer(workspace) {
  const { session } = workspace;
  if (session.attempts < rules.difficultiesBeforeOffer || session.solved || workspace.bridge || workspace.returnTo) return null;
  return chooseFoundation({
    events: workspace.events, task: languageTask(workspace), currentRange: session.range, workshop: scope, graph, rules
  });
}

export function openLanguageFoundation(workspace) {
  const offer = languageFoundationOffer(workspace);
  return offer ? changeTask({ ...workspace, returnTo: workspace.session }, 'guided', offer.range, offer.taskId) : workspace;
}

export function languageRevisitTask(workspace) {
  const previous = workspace.returnTo;
  if (!previous) return null;
  const original = findLanguageTask(previous.taskId, previous.range);
  return tasksAt(previous.range, previous.mode).find(candidate =>
    candidate.id !== original.id && candidate.competency === original.competency && candidate.kind === original.kind)
    ?? original;
}

export function revisitLanguageFoundation(workspace) {
  const previous = workspace.returnTo;
  const task = languageRevisitTask(workspace);
  return task ? changeTask({ ...workspace, returnTo: null }, previous.mode, previous.range, task.id) : workspace;
}

export function languageReport(stored, grade) {
  const { events } = restoreLanguageWorkspace(stored, grade);
  return graph.competencies.map(competency => ({ competency, progress: learningProgress(events, competency.id, rules) }));
}
