import { content } from '../../config/content.js';
import { curriculum } from '../../config/workshops.js';
import { workshopText } from '../../config/locales/workshops-de-AT.js';
import { loadState, saveState } from '../infrastructure/browser-state.js';
import { enableOffline } from '../infrastructure/offline.js';
import { workshopReport } from '../services/number-workshop.js';
import { createWorkshopController } from './number-workshop.js';
import { createLanguageController } from './language-workshop.js';
import { languageReport } from '../services/language-workshop.js';
import {
  currentProfile, taskFor, roundFor,
  taskNumberInRound, roundSizeFor, startNextRound, recordHelpOpening, recordAttempt, withoutProfile
} from '../model/state.js';
import { render } from '../view/render.js';

const root = document.querySelector('#app');
const state = loadState();
if (!['light', 'dark'].includes(state.theme)) {
  state.theme = window.matchMedia('(prefers-color-scheme: dark)').matches ? 'dark' : 'light';
}
document.documentElement.dataset.theme = state.theme;
const ui = {
  page: 'home', subject: 'math', deleteId: null, visualOpen: false, helpOpen: false,
  feedback: null, drafts: { math: {}, reading: {} }
};

function newProfileId() {
  const bytes = crypto.getRandomValues(new Uint8Array(16));
  const hex = Array.from(bytes, byte => byte.toString(16).padStart(2, '0')).join('');
  return `profile-${hex}`;
}

function persist() {
  if (!saveState(state)) {
    window.alert('Deine Änderungen konnten nicht gespeichert werden. Sie bleiben nur während dieser Sitzung erhalten.');
  }
}
function resetView() {
  ui.visualOpen = false;
  ui.helpOpen = false;
  ui.feedback = null;
}
function show(page, focus = true) {
  ui.page = page;
  if (page === 'grownups') {
    const profile = currentProfile(state);
    ui.workshopReport = profile ? workshopReport(state.workshops[profile.id], profile.grade) : [];
    ui.languageReport = profile ? languageReport(state.languageWorkshops[profile.id], profile.grade) : [];
  }
  render(root, state, ui);
  if (focus) {
    const first = root.querySelector('#answer:not(:disabled), #name, #reading-title');
    (first ?? root.querySelector('#main')).focus();
  }
}

const workshop = createWorkshopController({
  root, state, ui, persist, show,
  onLanguageBridge: (profile, bridge) => language.openFromBridge(profile, bridge)
});
const language = createLanguageController({
  root, state, ui, persist, show,
  onNumberBridge: (profile, task) => workshop.returnFromBridge(profile, task)
});
document.title = workshopText.brandTitle(content.brand);
enableOffline();

root.addEventListener('click', event => {
  const target = event.target.closest('[data-action]');
  if (!target || language.click(target) || workshop.click(target)) return;
  const action = target.dataset.action;
  const profile = currentProfile(state);

  if (action === 'toggle-theme') {
    state.theme = state.theme === 'dark' ? 'light' : 'dark';
    document.documentElement.dataset.theme = state.theme;
    persist();
    show(ui.page, false);
    root.querySelector('[data-action="toggle-theme"]').focus();
  } else if (action === 'select-profile') {
    state.activeId = target.dataset.id;
    resetView();
    persist();
    show('home');
  } else if (action === 'ask-delete') {
    ui.deleteId = target.dataset.id;
    show('confirm-delete');
  } else if (action === 'cancel-delete') {
    ui.deleteId = null;
    show('home');
  } else if (action === 'confirm-delete') {
    const next = withoutProfile(state, ui.deleteId);
    if (!saveState(next)) {
      window.alert('Das Profil konnte nicht gelöscht werden. Bitte versuche es erneut.');
      return;
    }
    Object.assign(state, next);
    delete ui.drafts.math[ui.deleteId];
    delete ui.drafts.reading[ui.deleteId];
    ui.deleteId = null;
    resetView();
    show('home');
  } else if (action === 'go-to-help') {
    root.querySelector('#companion').focus();
  } else if (action === 'toggle-visual' || action === 'toggle-help') {
    const key = action === 'toggle-visual' ? 'visualOpen' : 'helpOpen';
    ui[key] = !ui[key];
    if (ui[key] && profile) {
      recordHelpOpening(state, profile, action === 'toggle-visual' ? 'visual' : 'tip', ui.subject);
      persist();
    }
    show('learn', false);
    root.querySelector(`[data-action="${action}"]`).focus();
  } else if (action === 'next' && profile) {
    const round = roundFor(state, profile, ui.subject);
    const size = roundSizeFor(ui.subject);
    if (!round.solved) return;
    if (taskNumberInRound(round.index, size) === size) {
      round.complete = true;
    } else {
      round.index++;
      round.solved = false;
      round.answer = '';
      round.hint = false;
      delete round.openedHelp;
      delete ui.drafts[ui.subject][profile.id];
    }
    resetView();
    persist();
    show('learn');
  } else if (action === 'new-round' && profile) {
    delete ui.drafts[ui.subject][profile.id];
    startNextRound(state, profile, ui.subject);
    resetView();
    persist();
    show('learn');
  } else if (action === 'pause') {
    show('pause');
  } else if (action === 'resume') {
    show('learn');
  } else if (['learn', 'read', 'setup'].includes(action)) {
    ui.subject = action === 'read' ? 'reading' : 'math';
    resetView();
    show(action === 'setup' || !profile ? 'setup' : 'learn');
  } else if (['home', 'grownups', 'about'].includes(action)) {
    show(action);
  }
});

root.addEventListener('submit', event => {
  event.preventDefault();
  if (workshop.answer(event.target) || language.answer(event.target)) return;
  if (event.target.id === 'profile-form') {
    const data = new FormData(event.target);
    const name = String(data.get('name')).trim();
    const grade = Number(data.get('grade'));
    if (!name) {
      const input = root.querySelector('#name');
      input.setCustomValidity('Bitte gib einen Fantasienamen ein.');
      input.reportValidity();
      return;
    }
    if (!curriculum.grades.includes(grade)) return;
    const profile = { id: newProfileId(), name, grade, interest: String(data.get('interest') || '') };
    state.profiles.push(profile);
    state.activeId = profile.id;
    if (ui.subject === 'reading' ? content.readingTasks[grade] : content.tasks[grade]) roundFor(state, profile, ui.subject);
    resetView();
    persist();
    if (language.afterSetup(profile) || workshop.afterSetup(profile, false)) return;
    if (ui.subject === 'reading' && content.readingTasks[grade]) {
      show('learn');
    } else {
      ui.subject = 'math';
      if (!workshop.afterSetup(profile, !content.tasks[grade])) show('learn');
    }
  } else if (event.target.id === 'answer-form') {
    const profile = currentProfile(state);
    const reading = ui.subject === 'reading';
    const round = profile && roundFor(state, profile, ui.subject);
    const task = profile && taskFor(profile.grade, round.index, ui.subject);
    const input = event.target.querySelector(reading ? 'input:checked' : '#answer');
    if (!task || round.solved || !input) return;
    if (reading && !Object.hasOwn(task.choices, input.value)) return;
    if (!reading && !/^-?\d+$/.test(input.value)) {
      input.setCustomValidity('Bitte gib eine ganze Zahl ein, zum Beispiel 7.');
      input.reportValidity();
      return;
    }
    input.setCustomValidity('');
    const correct = recordAttempt(state, profile, task, input.value, ui.subject);
    round.solved = correct;
    if (correct) round.answer = input.value;
    ui.feedback = correct ? 'correct' : 'wrong';
    persist();
    show('learn', false);
    if (correct) {
      root.querySelector('.feedback').focus();
    } else {
      const answer = root.querySelector(reading ? '#answer-form input:checked' : '#answer');
      answer.focus();
      if (!reading) answer.select();
    }
  }
});

root.addEventListener('change', event => {
  workshop.change(event.target);
  language.change(event.target);
});
root.addEventListener('input', event => {
  workshop.input(event.target);
  const input = event.target;
  if (input.id === 'name') input.setCustomValidity('');
  if (input.form?.id === 'answer-form') {
    input.setCustomValidity('');
    const profile = currentProfile(state);
    if (profile) ui.drafts[ui.subject][profile.id] = input.value;
  }
});
window.addEventListener('storage', event => {
  if (event.storageArea !== localStorage || (event.key !== content.storageKey && event.key !== null)) return;
  const previous = state.activeId;
  const next = loadState();
  for (const drafts of Object.values(ui.drafts)) {
    for (const id of Object.keys(drafts)) {
      if (!next.profiles.some(profile => profile.id === id)) delete drafts[id];
    }
  }
  Object.assign(state, next);
  document.documentElement.dataset.theme = ['light', 'dark'].includes(state.theme) ? state.theme : 'light';
  if (ui.page === 'workshop' && previous === state.activeId && currentProfile(state)) {
    workshop.refresh();
  } else if (ui.page === 'language' && previous === state.activeId && currentProfile(state)) {
    language.refresh();
  } else {
    show('home', false);
  }
});
show('home', false);
