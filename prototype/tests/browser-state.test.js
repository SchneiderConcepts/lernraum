import assert from 'node:assert/strict';
import test from 'node:test';
import { content } from '../config/content.js';
import { loadState, saveState } from '../src/infrastructure/browser-state.js';
import { initialState } from '../src/model/state.js';

test('loading and saving recover when the browser denies storage access', () => {
  const descriptor = Object.getOwnPropertyDescriptor(globalThis, 'localStorage');
  Object.defineProperty(globalThis, 'localStorage', {
    configurable: true,
    get() {
      throw new DOMException('Storage access denied', 'SecurityError');
    },
  });
  try {
    assert.deepEqual(loadState(), initialState());
    assert.equal(saveState(initialState()), false);
  } finally {
    if (descriptor) Object.defineProperty(globalThis, 'localStorage', descriptor);
    else delete globalThis.localStorage;
  }
});

test('loads legacy saves and discards orphaned workshop records', () => {
  const legacy = {
    profiles: [{ id: 'existing', grade: 1 }],
    activeId: 'existing',
    attempts: [],
    rounds: { existing: { index: 0, solved: false, answer: '7' } },
  };
  let saved = JSON.stringify(legacy);
  const storage = {
    getItem(key) {
      assert.equal(key, content.storageKey);
      return saved;
    },
  };
  const migrated = loadState(storage);
  assert.deepEqual(migrated.profiles, legacy.profiles);
  assert.equal(migrated.rounds.existing.answer, '');
  assert.deepEqual(migrated.workshops, {});

  saved = JSON.stringify({ ...legacy, workshops: { removed: { schema: 1 } } });
  assert.deepEqual(loadState(storage).workshops, {});
});

test('rejects a stale save after another tab deletes a profile', () => {
  const withProfile = {
    ...initialState(),
    profiles: [{ id: 'existing', grade: 1 }],
    activeId: 'existing',
  };
  let saved = JSON.stringify(withProfile);
  const storage = {
    getItem: () => saved,
    setItem: (_key, value) => { saved = value; },
  };
  const stale = loadState(storage);
  saved = JSON.stringify(initialState());
  assert.equal(saveState(stale, storage), false);
  assert.deepEqual(loadState(storage).profiles, []);
  assert.equal(saveState(initialState(), storage), true);
});
