import assert from 'node:assert/strict';
import test from 'node:test';
import { content } from '../config/content.js';
import { loadState, saveState } from '../src/infrastructure/browser-state.js';
import { initialState, withoutProfile } from '../src/model/state.js';
import {
  answerLanguageTask, changeLanguageTokens, chooseLanguageTask, endLanguageBridge,
  freshLanguageWorkspace, languageFoundationOffer, languageReport, languageRevisitTask, languageTask,
  openLanguageFoundation, restoreLanguageWorkspace, revisitLanguageFoundation, setLanguagePaused,
  setLanguageReadable, startLanguageBridge, useLanguageGuidance
} from '../src/services/language-workshop.js';
import {
  answerWorkshop, newWorkspace, nextWorkshopTask, returnToNumberTask, selectMode, workshopTask
} from '../src/services/number-workshop.js';
import { createBridge, resolveBridge } from '../src/services/workshop-links.js';

function fill(language, ...labels) {
  return labels.reduce((workspace, label) => {
    const tile = languageTask(workspace).tiles.find(tile => tile.label === label);
    assert.ok(tile, label);
    return changeLanguageTokens(workspace, { type: 'add', token: tile.id });
  }, language);
}

test('Written tiles support sorting, removal, clear and undo with no exploratory assessment', () => {
  let language = freshLanguageWorkspace(1);
  assert.equal(languageTask(language).id, 'letters-rose');
  language = fill(language, 'o', 'R', 's', 'e');
  language = changeLanguageTokens(language, { type: 'earlier', token: 'tile-3' });
  assert.equal(language.tokens[0], 'tile-3');
  language = changeLanguageTokens(language, { type: 'remove', token: 'tile-4' });
  assert.equal(language.tokens.length, 3);
  const previous = language.tokens;
  language = changeLanguageTokens(language, { type: 'clear' });
  assert.deepEqual(language.tokens, []);
  language = changeLanguageTokens(language, { type: 'undo' });
  assert.deepEqual(language.tokens, previous);
  assert.deepEqual(language.events.map(event => event.outcome), ['explored']);
  assert.equal(answerLanguageTask(language).correct, null);
});

test('Readable presentation and voluntary pauses do not change independent evidence', () => {
  let workspace = chooseLanguageTask(freshLanguageWorkspace(1), { mode: 'practice' });
  workspace = setLanguageReadable(workspace, true);
  workspace = setLanguagePaused(workspace, true);
  workspace = setLanguagePaused(workspace, false);
  assert.equal(answerLanguageTask(workspace).correct, null);
  workspace = answerLanguageTask(fill(workspace, 'R', 'o', 's', 'e')).workspace;
  assert.equal(workspace.events.at(-1).outcome, 'correct');
  assert.deepEqual(workspace.events.at(-1).support, []);
  assert.equal(restoreLanguageWorkspace(workspace, 1).readable, true);

  const corrupt = { ...workspace, tokens: ['not-a-token'] };
  const recovered = restoreLanguageWorkspace(corrupt, 1);
  assert.deepEqual(recovered.tokens, []);
  assert.deepEqual(recovered.events, workspace.events);
});

test('Guidance for a failed language activity offers a foundation and a comparable retry', () => {
  let workspace = chooseLanguageTask(freshLanguageWorkspace(3), { mode: 'practice', id: 'reading-window' });
  const unrelated = languageTask(workspace).tiles.find(tile => tile.label !== languageTask(workspace).validation.sequence[0]);
  workspace = changeLanguageTokens(workspace, { type: 'add', token: unrelated.id });
  workspace = answerLanguageTask(workspace).workspace;
  workspace = answerLanguageTask(workspace).workspace;
  assert.ok(languageFoundationOffer(workspace));
  workspace = openLanguageFoundation(workspace);
  assert.equal(workspace.session.mode, 'guided');
  assert.notEqual(languageTask(workspace).id, 'reading-window');
  workspace = useLanguageGuidance(workspace, 'prompt');
  workspace = restoreLanguageWorkspace(workspace, 3);
  assert.equal(workspace.returnTo.taskId, 'reading-window');
  const comparable = languageRevisitTask(workspace);
  assert.equal(comparable.competency, 'language.reading.comprehension');
  workspace = revisitLanguageFoundation(workspace);
  assert.equal(workspace.session.mode, 'practice');
  assert.equal(languageTask(workspace).id, comparable.id);
  assert.equal(workspace.session.attempts, 0);
});

test('The bridge keeps mathematical evidence separate and restores a suspended language task', () => {
  let math = selectMode(newWorkspace(1), 'practice');
  math = nextWorkshopTask(math);
  math = answerWorkshop(math, '9').workspace;
  assert.equal(workshopTask(math).id, 'split-17');
  const bridge = createBridge(math);
  const link = resolveBridge(bridge);
  assert.equal(link.language.taskId, 'instruction-marbles');

  const pending = fill(freshLanguageWorkspace(1), 'R', 'o');
  let workspace = startLanguageBridge(pending, bridge);
  assert.equal(languageTask(workspace).id, 'instruction-marbles');
  workspace = fill(workspace, '17 Murmeln bereitlegen', '7 Murmeln wegnehmen', 'Übrige Murmeln zählen');
  workspace = useLanguageGuidance(workspace, 'example');
  workspace = answerLanguageTask(workspace).workspace;
  workspace = restoreLanguageWorkspace(workspace, 1);
  assert.equal(workspace.events.at(-1).competency, 'language.instruction.sequencing');
  assert.deepEqual(workspace.events.at(-1).support, ['example']);
  const continued = endLanguageBridge(workspace);
  assert.equal(languageTask(continued).id, 'letters-rose');
  assert.deepEqual(continued.tokens, pending.tokens);
  assert.deepEqual(continued.undo, pending.undo);
  assert.equal(continued.bridge, null);
  assert.equal(languageReport(continued, 1).find(item => item.competency.id === 'language.instruction.sequencing').progress.correct, 1);
  assert.equal(math.events.length, 2);
  assert.equal(math.events.at(-1).outcome, 'incorrect');
  const returned = returnToNumberTask(math, { ...link.number, mode: bridge.mode });
  assert.equal(returned, math);
  assert.equal(answerWorkshop(returned, '10').correct, true);
});

test('Language workspaces save and delete independently across profiles', () => {
  const profiles = [{ id: 'one', grade: 1 }, { id: 'two', grade: 4 }];
  const first = fill(freshLanguageWorkspace(1), 'R');
  const second = freshLanguageWorkspace(4);
  const state = { ...initialState(), profiles, languageWorkshops: { one: first, two: second, orphan: first } };
  const storage = new Map();
  const adapter = { getItem: key => storage.get(key) ?? null, setItem: (key, value) => storage.set(key, value) };
  assert.ok(saveState(state, adapter));
  const saved = loadState(adapter);
  assert.deepEqual(saved.languageWorkshops.one, first);
  assert.deepEqual(saved.languageWorkshops.two, second);
  assert.equal(saved.languageWorkshops.orphan, undefined);
  assert.deepEqual(Object.keys(withoutProfile(saved, 'one').languageWorkshops), ['two']);
  assert.ok(storage.has(content.storageKey));
});
