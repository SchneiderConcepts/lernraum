import { numberWorkshop } from '../../config/workshops.js';
import { workshopText as text } from '../../config/locales/workshops-de-AT.js';
import { currentProfile } from '../model/state.js';
import {
  answerWorkshop, canMoveBoard, editBoard, exploredOrTried, foundationOffer, nextWorkshopTask,
  openFoundation, pauseWorkshop, restartWorkshop, restoreWorkspace, returnToNumberTask, revisitOriginal, selectBundling,
  selectMode, selectRepresentation, useGuidance, usesManualBundling, workshopPosition, workshopTask
} from '../services/number-workshop.js';
import { companionGuidance } from '../services/workshop-companion.js';
import { availableLanguageLink, createBridge } from '../services/workshop-links.js';

const boardActions = new Set(['add', 'remove', 'bundle', 'unbundle', 'undo']);
const taskActions = {
  next: nextWorkshopTask, restart: restartWorkshop, foundation: openFoundation, revisit: revisitOriginal
};
const modeOptions = {
  'workshop-range': (workspace, value) => selectMode(workspace, workspace.session.mode, Number(value)),
  'workshop-mode': selectMode,
  'workshop-representation': selectRepresentation,
  'workshop-bundling': selectBundling
};

export function createWorkshopController({ root, state, ui, persist, show, onLanguageBridge }) {
  const hints = { draft: '', guidance: null, feedback: null, boardNotice: null };
  let pendingSetup = false;
  ui.workshopHints = hints;

  function reset() {
    Object.assign(hints, { draft: '', guidance: null, feedback: null, boardNotice: null });
  }

  function store(profile, workspace) {
    state.workshops[profile.id] = workspace;
    persist();
  }

  function redraw(workspace, focus) {
    const task = workshopTask(workspace);
    ui.workshop = {
      workspace, task, session: workspace.session, position: workshopPosition(workspace),
      offer: foundationOffer(workspace), returning: Boolean(workspace.returnTo),
      canMove: canMoveBoard(workspace), manualOnly: usesManualBundling(task),
      languageLink: availableLanguageLink(workspace),
      motivated: numberWorkshop.motivation.enabled && exploredOrTried(workspace)
    };
    show('workshop', false);
    (root.querySelector(focus) ?? root.querySelector('#main')).focus();
  }

  function open(profile = currentProfile(state)) {
    if (!profile) {
      pendingSetup = true;
      show('setup');
      return;
    }
    pendingSetup = false;
    reset();
    redraw(restoreWorkspace(state.workshops[profile.id], profile.grade), '#main');
  }

  function returnFromBridge(profile, target) {
    const current = restoreWorkspace(state.workshops[profile.id], profile.grade);
    const next = returnToNumberTask(current, target);
    if (next !== current) {
      reset();
      store(profile, next);
    }
    redraw(next, '#workshop-exercise-title');
    return true;
  }

  function afterSetup(profile, useWorkshop) {
    if (!pendingSetup && !useWorkshop) return false;
    open(profile);
    return true;
  }

  function click(target) {
    const name = target.dataset.action;
    if (!name?.startsWith('workshop-')) {
      if (['home', 'setup', 'learn', 'grownups', 'about', 'select-profile'].includes(name)) pendingSetup = false;
      return false;
    }
    const action = name.slice('workshop-'.length);
    if (action === 'open') {
      open();
      return true;
    }
    if (action === 'home') {
      show('home');
      return true;
    }
    const profile = currentProfile(state);
    if (ui.page !== 'workshop' || !profile || target.getAttribute('aria-disabled') === 'true') return true;
    const { workspace } = ui.workshop;
    let next = workspace;
    let focus = `[data-action="${CSS.escape(name)}"]`;
    if (action === 'language-foundation') {
      const bridge = createBridge(workspace);
      if (bridge) onLanguageBridge(profile, bridge);
      return true;
    }
    if (boardActions.has(action)) {
      const level = Number(target.dataset.level);
      next = editBoard(workspace, { type: action, level });
      if (next === workspace) return true;
      const automaticallyGrouped = action === 'add' && next.counts[0] < workspace.counts[0];
      hints.boardNotice = text.boardNotice[automaticallyGrouped ? 'automatic' : action];
      if (Number.isInteger(level)) focus += `[data-level="${level}"]`;
    } else if (action === 'hint' || action === 'example') {
      const kind = ui.workshop.task.kind;
      if (action === 'hint' && hints.guidance) {
        hints.guidance = null;
      } else {
        const { step } = companionGuidance({ kind, step: action === 'hint' ? 'prompt' : 'example' });
        hints.guidance = step;
        next = useGuidance(workspace, step);
      }
      if (action === 'example') focus = '[data-action="workshop-hint"]';
    } else if (action === 'pause' || action === 'resume') {
      next = pauseWorkshop(workspace, action === 'pause');
      focus = '#main';
    } else if (Object.hasOwn(taskActions, action)) {
      next = taskActions[action](workspace);
      if (next === workspace) return true;
      reset();
      focus = '#workshop-exercise-title';
    }
    if (next !== workspace) store(profile, next);
    redraw(next, focus);
    return true;
  }

  function change(target) {
    if (ui.page !== 'workshop' || !Object.hasOwn(modeOptions, target.id)) return;
    const profile = currentProfile(state);
    if (!profile) return;
    const { workspace } = ui.workshop;
    const next = modeOptions[target.id](workspace, target.value);
    if (next === workspace) return;
    if (next.session.taskId !== workspace.session.taskId || next.session.mode !== workspace.session.mode ||
        next.session.range !== workspace.session.range) reset();
    hints.boardNotice = null;
    store(profile, next);
    redraw(next, `#${target.id}`);
  }

  function answer(form) {
    const profile = currentProfile(state);
    if (!profile || ui.page !== 'workshop' || form.id !== 'workshop-answer-form') return false;
    const workspace = ui.workshop.workspace;
    const input = new FormData(form).get('answer');
    const max = workspace.session.range;
    if (input !== null && (!/^\d{1,4}$/.test(input.trim()) || Number(input) > max)) {
      hints.feedback = text.invalidAnswer(max);
      redraw(workspace, '#workshop-answer');
      return true;
    }
    const result = answerWorkshop(workspace, input);
    if (result.correct === null) return true;
    hints.feedback = result.correct ? text.correct : text.incorrect;
    hints.boardNotice = null;
    if (result.correct) hints.draft = '';
    store(profile, result.workspace);
    redraw(result.workspace, '#workshop-feedback');
    return true;
  }

  function input(target) {
    if (ui.page === 'workshop' && target.id === 'workshop-answer') hints.draft = target.value;
  }

  return { click, change, answer, input, afterSetup, returnFromBridge, refresh: open };
}
