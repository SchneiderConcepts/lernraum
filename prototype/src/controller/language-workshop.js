import { languageText as text } from '../../config/locales/language-de-AT.js';
import { workshopText as shared } from '../../config/locales/workshops-de-AT.js';
import { minimumLanguageSlots } from '../model/language-validation.js';
import { currentProfile } from '../model/state.js';
import {
  answerLanguageTask, changeLanguageTokens, chooseLanguageTask, endLanguageBridge, languageFoundationOffer,
  languageRevisitTask, languageTask, languageTaskOptions, nextLanguageTask, openLanguageFoundation, restoreLanguageWorkspace,
  retryLanguageTask, revisitLanguageFoundation, setLanguagePaused, setLanguageReadable,
  startLanguageBridge, useLanguageGuidance
} from '../services/language-workshop.js';
import { companionGuidance } from '../services/workshop-companion.js';
import { resolveBridge } from '../services/workshop-links.js';

const tokenActions = Object.freeze({ tile: 'add', reset: 'clear', remove: 'remove', earlier: 'earlier', later: 'later', undo: 'undo' });
const taskActions = Object.freeze({
  next: nextLanguageTask, retry: retryLanguageTask, foundation: openLanguageFoundation, 'revisit-language': revisitLanguageFoundation
});

const options = Object.freeze({
  'language-mode': (workspace, target) => chooseLanguageTask(workspace, { mode: target.value }),
  'language-grade': (workspace, target) => chooseLanguageTask(workspace, { grade: Number(target.value) }),
  'language-task': (workspace, target) => chooseLanguageTask(workspace, { id: target.value }),
  'language-readable': (workspace, target) => setLanguageReadable(workspace, target.checked)
});

function moveNotice(action, label) {
  switch (action) {
    case 'tile': return text.selected(label);
    case 'remove': return text.removed(label);
    case 'earlier': return text.earlierStatus(label);
    case 'later': return text.laterStatus(label);
    case 'reset': return text.cleared;
    default: return shared.boardNotice.undo;
  }
}

export function createLanguageController({ root, state, ui, persist, show, onNumberBridge }) {
  const feedback = { feedback: null, guidance: null, boardFeedback: null };
  ui.languageFeedback = feedback;
  let pendingSetup = false;

  function reset() {
    Object.assign(feedback, { feedback: null, guidance: null, boardFeedback: null });
  }

  function store(profile, workspace) {
    state.languageWorkshops[profile.id] = workspace;
    persist();
  }

  function stored(profile) {
    return restoreLanguageWorkspace(state.languageWorkshops[profile.id], profile.grade);
  }

  function redraw(workspace, focus = '#main') {
    const task = languageTask(workspace);
    ui.language = {
      workspace, task, tasks: languageTaskOptions(workspace), slots: minimumLanguageSlots(task),
      offer: languageFoundationOffer(workspace),
      comparableTask: Boolean(workspace.returnTo && languageRevisitTask(workspace)?.id !== workspace.returnTo.taskId)
    };
    show('language', false);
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
    redraw(stored(profile));
  }

  function afterSetup(profile) {
    if (!pendingSetup) return false;
    open(profile);
    return true;
  }

  function openFromBridge(profile, bridge) {
    const current = stored(profile);
    const next = startLanguageBridge(current, bridge);
    if (next !== current) store(profile, next);
    reset();
    redraw(next);
  }

  function change(target) {
    const profile = currentProfile(state);
    if (ui.page !== 'language' || !profile || !Object.hasOwn(options, target.id)) return;
    const { workspace } = ui.language;
    const next = options[target.id](workspace, target);
    if (next === workspace) return;
    if (workspace.session !== next.session) reset();
    store(profile, next);
    redraw(next, `#${target.id}`);
  }

  function answer(form) {
    const profile = currentProfile(state);
    if (ui.page !== 'language' || !profile || form.id !== 'language-answer-form') return false;
    const { workspace } = ui.language;
    const result = answerLanguageTask(workspace);
    feedback.boardFeedback = null;
    if (result.correct === null) {
      feedback.feedback = text.invalid;
    } else {
      feedback.feedback = result.correct ? shared.correct : shared.incorrect;
      store(profile, result.workspace);
    }
    redraw(result.workspace, '#language-feedback');
    return true;
  }

  function click(target) {
    const name = target.dataset.action;
    if (!name?.startsWith('language-')) {
      if (['home', 'setup', 'learn', 'grownups', 'about', 'select-profile', 'workshop-open'].includes(name)) pendingSetup = false;
      return false;
    }
    const action = name.slice('language-'.length);
    if (action === 'subject') {
      pendingSetup = false;
      show('language-subject');
      return true;
    }
    if (action === 'open') {
      open();
      return true;
    }
    const profile = currentProfile(state);
    if (ui.page !== 'language' || !profile || target.getAttribute('aria-disabled') === 'true') return true;
    const { workspace, task } = ui.language;
    const token = target.dataset.tile;
    let next = workspace;
    let focus = `[data-action="${CSS.escape(name)}"]`;
    if (token) focus += `[data-tile="${CSS.escape(token)}"]`;

    if (action === 'revisit') {
      const link = resolveBridge(workspace.bridge);
      if (!link) return true;
      store(profile, endLanguageBridge(workspace));
      return onNumberBridge(profile, { ...link.number, mode: workspace.bridge.mode });
    }
    if (Object.hasOwn(tokenActions, action)) {
      next = changeLanguageTokens(workspace, { type: tokenActions[action], token });
      if (next === workspace) return true;
      feedback.feedback = null;
      feedback.boardFeedback = moveNotice(action, task.tiles.find(tile => tile.id === token)?.label);
      if (action === 'remove') focus = `[data-action="language-tile"][data-tile="${CSS.escape(token)}"]`;
    } else if (action === 'pause' || action === 'resume') {
      next = setLanguagePaused(workspace, action === 'pause');
      focus = '#main';
    } else if (action === 'hint' || action === 'example') {
      if (action === 'hint' && feedback.guidance) {
        feedback.guidance = null;
      } else {
        const { step } = companionGuidance({ kind: task.kind, step: action === 'hint' ? 'prompt' : 'example' });
        feedback.guidance = step;
        next = useLanguageGuidance(workspace, step);
      }
      if (action === 'example') focus = '[data-action="language-hint"]';
    } else if (Object.hasOwn(taskActions, action)) {
      next = taskActions[action](workspace);
      if (next === workspace) return true;
      reset();
      focus = '#language-task-title';
    }
    if (next !== workspace) store(profile, next);
    redraw(next, focus);
    return true;
  }

  return { afterSetup, answer, change, click, openFromBridge, refresh: open };
}
