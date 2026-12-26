import assert from 'node:assert/strict';
import test from 'node:test';
import { content } from '../config/content.js';
import { competencyGraph, curriculum, numberWorkshop, observationRules } from '../config/workshops.js';
import { loadState, saveState } from '../src/infrastructure/browser-state.js';
import { boardProjection, isBoard, moveUnits, placeValuesOf, totalOf } from '../src/model/number-board.js';
import { checkAnswer, startingBoard } from '../src/model/number-tasks.js';
import { learningProgress } from '../src/model/learning-progress.js';
import { validateGraph, validateNumberWorkshop } from '../src/model/workshop-config.js';
import { appendObservation, sessionFor } from '../src/model/workshop-session.js';
import { initialState, withoutProfile } from '../src/model/state.js';
import { companionGuidance } from '../src/services/workshop-companion.js';
import {
  answerWorkshop, editBoard, foundationOffer, newWorkspace, nextWorkshopTask, openFoundation,
  pauseWorkshop, restoreWorkspace, revisitOriginal, selectBundling, selectMode, selectRepresentation,
  useGuidance, workshopReport, workshopTask
} from '../src/services/number-workshop.js';

const requiredAmounts = [
  [0, [0, 0, 0, 0]], [9, [9, 0, 0, 0]], [10, [0, 1, 0, 0]], [19, [9, 1, 0, 0]],
  [20, [0, 2, 0, 0]], [99, [9, 9, 0, 0]], [100, [0, 0, 1, 0]], [101, [1, 0, 1, 0]],
  [999, [9, 9, 9, 0]], [1000, [0, 0, 0, 1]]
];

for (const [amount, expected] of requiredAmounts) {
  test(`Base-ten decomposition and automatic bundling preserve ${amount}`, () => {
    assert.deepEqual(placeValuesOf(amount), expected);
    assert.equal(totalOf(expected), amount);
    let counts = placeValuesOf(0);
    for (let index = 0; index < amount; index++) {
      counts = moveUnits(counts, { type: 'add' }, { max: 1000, automatic: true });
    }
    assert.deepEqual(counts, expected);
  });
}

test('Exhaustive place-value round trips and valid bundles conserve value', () => {
  for (let value = 0; value <= 1000; value++) {
    const counts = placeValuesOf(value);
    assert.ok(isBoard(counts, 1000));
    assert.equal(totalOf(counts), value);
    for (let level = 1; level < counts.length; level++) {
      let board = moveUnits(counts, { type: 'unbundle', level }, { max: 1000 });
      if (counts[level] === 0) {
        assert.equal(board, null);
        continue;
      }
      for (let cycles = 0; cycles < 8; cycles++) {
        assert.equal(totalOf(board), value);
        const regroup = moveUnits(board, { type: 'bundle', level: level - 1 }, { max: 1000 });
        assert.deepEqual(regroup, counts);
        board = moveUnits(regroup, { type: 'unbundle', level }, { max: 1000 });
      }
    }
  }
});

test('Board changes preserve undo, linked projections and invalid moves leave state intact', () => {
  let workspace = selectMode(newWorkspace(2), 'exploration', 100);
  const empty = workspace;
  assert.equal(editBoard(empty, { type: 'remove' }), empty);
  assert.equal(editBoard(empty, { type: 'bundle', level: -1 }), empty);
  assert.equal(editBoard(empty, { type: 'bundle', level: 0 }), empty);
  for (let index = 0; index < 47; index++) workspace = editBoard(workspace, { type: 'add' });
  assert.equal(editBoard(workspace, { type: 'bundle', level: 9 }), workspace);
  assert.equal(editBoard(workspace, { type: 'unbundle', level: 1 }), workspace);
  assert.equal(workspace.undo.length, observationRules.maxUndo);
  workspace = editBoard(workspace, { type: 'bundle', level: 0 });
  for (const representation of numberWorkshop.representations) {
    workspace = selectRepresentation(workspace, representation);
    const projection = boardProjection(workspace.counts, 100, 100);
    assert.equal(projection.total, 47);
    assert.equal(projection.field.visible, 47);
    assert.equal(projection.position, 47);
    assert.deepEqual(projection.places, [7, 4, 0, 0]);
    assert.deepEqual(projection.expanded, [40, 7]);
    assert.deepEqual(projection.counts, [37, 1, 0, 0]);
  }
  workspace = editBoard(workspace, { type: 'undo' });
  assert.deepEqual(workspace.counts, [47, 0, 0, 0]);
  assert.equal(moveUnits([0, 0, 0, 1], { type: 'add' }, { max: 1000 }), null);
  assert.throws(() => validateGraph({
    competencies: [{ id: 'a' }, { id: 'b' }],
    relations: [{ from: 'a', to: 'b', type: 'prerequisite' }, { from: 'b', to: 'a', type: 'prerequisite' }]
  }), /Cyclic/);
  assert.doesNotThrow(() => validateNumberWorkshop(numberWorkshop, curriculum, competencyGraph, observationRules));
});

test('All configured tasks have a deterministic valid answer and grouping tasks preserve quantity', () => {
  for (const { max, tasks } of numberWorkshop.ranges) {
    for (const task of tasks) {
      let board = startingBoard(task, max);
      if (['bundle', 'unbundle'].includes(task.kind)) {
        assert.equal(checkAnswer(task, '', board, max), false);
        assert.equal(totalOf(board), task.value);
        board = moveUnits(board, { type: task.kind, level: task.part }, { max });
        assert.equal(checkAnswer(task, '', board, max), true);
        assert.equal(totalOf(board), task.value);
      } else {
        const answer = { quantity: task.value, decomposition: task.value - task.part,
          place: placeValuesOf(task.value)[task.part] }[task.kind];
        if (task.kind === 'build') assert.equal(checkAnswer(task, '', placeValuesOf(task.value), max), true);
        else assert.equal(checkAnswer(task, String(answer), board, max), true);
      }
    }
  }
});

test('A placement task can show an answer-bearing representation as support', () => {
  let workspace = selectMode(newWorkspace(1), 'assessment');
  assert.equal(workshopTask(workspace).kind, 'quantity');
  workspace = selectRepresentation(workspace, 'symbolic');
  workspace = answerWorkshop(workspace, '13').workspace;
  assert.deepEqual(workspace.events.at(-1).support, ['representation']);
  assert.equal(workshopReport(workspace, 1).find(row => row.competency.id === 'quantity').progress.supported, 1);

  let independently = selectMode(newWorkspace(1), 'assessment');
  independently = pauseWorkshop(independently, true);
  independently = pauseWorkshop(independently, false);
  independently = answerWorkshop(independently, '13').workspace;
  assert.deepEqual(independently.events.at(-1).support, []);
  assert.equal(independently.events.at(-1).outcome, 'correct');
});

test('Exploration stays out of performance and pauses and skips are separate from submitted attempts', () => {
  let workspace = newWorkspace(1);
  workspace = editBoard(workspace, { type: 'add' });
  workspace = editBoard(workspace, { type: 'undo' });
  assert.equal(workspace.events.length, 1);
  assert.equal(workspace.events[0].outcome, 'explored');
  assert.equal(workspace.events[0].competency, 'quantity');
  workspace = selectMode(workspace, 'guided');
  workspace = pauseWorkshop(workspace, true);
  workspace = pauseWorkshop(workspace, false);
  workspace = nextWorkshopTask(workspace);
  assert.deepEqual(workspace.events.map(event => event.outcome), ['explored', 'paused', 'skipped']);
  const report = workshopReport(workspace, 1);
  const quantity = report.find(row => row.competency.id === 'quantity').progress;
  assert.equal(quantity.status, 'exploring');
  assert.equal(quantity.attempts, 0);
  assert.equal(quantity.paused, 1);
  assert.equal(quantity.skipped, 1);
  assert.equal(report.find(row => row.competency.id === 'decomposition').progress.status, 'notAssessed');
});

test('An optional foundation returns to the original task for a new observation', () => {
  let workspace = selectMode(newWorkspace(1), 'practice');
  workspace = answerWorkshop(workspace, '13').workspace;
  workspace = nextWorkshopTask(workspace);
  assert.equal(workshopTask(workspace).id, 'split-17');
  workspace = answerWorkshop(workspace, '9').workspace;
  assert.equal(foundationOffer(workspace), null);
  workspace = answerWorkshop(workspace, '11').workspace;
  assert.equal(foundationOffer(workspace).competency, 'quantity');
  workspace = openFoundation(workspace);
  assert.equal(workspace.session.mode, 'guided');
  assert.equal(workshopTask(workspace).id, 'quantity-7');
  assert.equal(workspace.session.range, 10);
  workspace = useGuidance(workspace, 'prompt');
  workspace = useGuidance(workspace, 'example');
  workspace = answerWorkshop(workspace, '7').workspace;
  assert.deepEqual(workspace.events.at(-1).support, ['prompt', 'example']);
  workspace = revisitOriginal(workspace);
  assert.equal(workspace.session.mode, 'practice');
  assert.equal(workshopTask(workspace).id, 'split-17');
  assert.equal(workspace.session.attempts, 0);
  assert.equal(workspace.session.range, 20);
  assert.equal(workspace.returnTo, null);
  assert.equal(answerWorkshop(workspace, '10').correct, true);
});

test('Automatic grouping preference cannot replace a manual grouping task', () => {
  let workspace = selectBundling(newWorkspace(1), 'automatic');
  workspace = selectMode(workspace, 'assessment');
  workspace = nextWorkshopTask(nextWorkshopTask(workspace));
  assert.equal(workshopTask(workspace).kind, 'bundle');
  assert.deepEqual(workspace.counts, [10, 1, 0, 0]);
  workspace = editBoard(workspace, { type: 'remove' });
  workspace = editBoard(workspace, { type: 'add' });
  assert.deepEqual(workspace.counts, [10, 1, 0, 0]);
  assert.equal(answerWorkshop(workspace, null).correct, false);
  workspace = editBoard(workspace, { type: 'bundle', level: 0 });
  assert.equal(answerWorkshop(workspace, null).correct, true);
});

test('Pausing a transfer task preserves novelty for the first independent attempt', () => {
  let workspace = selectMode(newWorkspace(3), 'assessment');
  for (let index = 0; index < 5; index++) workspace = nextWorkshopTask(workspace);
  assert.equal(workshopTask(workspace).id, 'represent-102-transfer');
  workspace = pauseWorkshop(workspace, true);
  workspace = pauseWorkshop(workspace, false);
  workspace = answerWorkshop(workspace, '2').workspace;
  assert.equal(workspace.events.at(-1).transfer, true);
});

test('Qualifying evidence requires different tasks and shows dated stability across representations', () => {
  const ranges = [10, 20, 100];
  const tasks = ['quantity-7', 'quantity-13', 'quantity-44'];
  const events = ranges.reduce((events, range, index) => appendObservation(events, {
    session: sessionFor('practice', range, { id: tasks[index] }),
    task: { id: tasks[index], competency: 'quantity' },
    workshop: numberWorkshop, rules: observationRules, day: `2026-12-1${index + 2}`,
    representation: index % 2 ? 'field' : 'boxes', outcome: 'correct'
  }, observationRules.maxEvents), []);
  assert.equal(learningProgress(events.slice(0, 1), 'quantity', observationRules).status, 'developing');
  assert.equal(learningProgress(events.slice(0, 2), 'quantity', observationRules).status, 'demonstratedIndependently');
  assert.equal(learningProgress(events, 'quantity', observationRules).status, 'consolidated');
  const guided = events.map(event => ({ ...event, mode: 'guided' }));
  assert.equal(learningProgress(guided, 'quantity', observationRules).status, 'developing');
});

test('Existing local snapshots load and profile workspace, undo history and deletion round-trip', () => {
  const values = new Map([[content.storageKey, JSON.stringify({
    profiles: [{ id: 'first', grade: 1 }, { id: 'second', grade: 4 }], attempts: [], rounds: { first: { solved: true, answer: '7' } }
  })]]);
  const storage = { getItem: key => values.get(key), setItem: (key, value) => values.set(key, value) };
  const existing = loadState(storage);
  assert.deepEqual(existing.workshops, {});
  assert.equal(existing.rounds.first.answer, '7');
  let first = editBoard(newWorkspace(1), { type: 'add' });
  first = editBoard(first, { type: 'add' });
  const second = editBoard(newWorkspace(4), { type: 'add' });
  existing.workshops = { first, second };
  assert.ok(saveState(existing, storage));
  const next = loadState(storage);
  const firstRestored = restoreWorkspace(next.workshops.first, 1);
  assert.deepEqual(firstRestored.counts, [2, 0, 0, 0]);
  assert.deepEqual(editBoard(firstRestored, { type: 'undo' }).counts, [1, 0, 0, 0]);
  assert.equal(restoreWorkspace(next.workshops.second, 4).session.range, 1000);
  assert.ok(saveState(withoutProfile(next, 'first'), storage));
  assert.deepEqual(Object.keys(loadState(storage).workshops), ['second']);
  assert.deepEqual(restoreWorkspace({ ...second, counts: [1001, 0, 0, 0] }, 4), newWorkspace(4));
  const unavailable = { getItem() { throw new Error('Storage unavailable'); } };
  assert.deepEqual(loadState(unavailable), initialState());
  assert.equal(saveState(existing, unavailable), false);
});

test('Untrusted or unavailable guidance providers cannot inject content or see learner data', () => {
  const context = { kind: 'place', step: 'example', name: 'Private profile', answer: '7' };
  const expected = { kind: 'place', step: 'example' };
  assert.deepEqual(companionGuidance(context), expected);
  assert.deepEqual(companionGuidance(context, { request(input) {
    assert.deepEqual(input, expected);
    assert.ok(Object.isFrozen(input));
    return { ...input, payload: '<img src=x>' };
  } }), expected);
  assert.deepEqual(companionGuidance(context, { request() { throw new Error('Offline'); } }), expected);
});
