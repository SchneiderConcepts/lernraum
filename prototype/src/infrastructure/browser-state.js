import { content } from '../../config/content.js';
import { initialState } from '../model/state.js';

const snapshots = new WeakMap();

function profileWorkspaces(profiles, workspaces) {
  return Object.fromEntries(profiles.filter(profile => typeof profile?.id === 'string')
    .map(profile => [profile.id, workspaces?.[profile.id]])
    .filter(([, workspace]) => workspace && typeof workspace === 'object'));
}

function restoreRounds(saved) {
  const rounds = saved && typeof saved === 'object' ? saved : {};
  for (const round of Object.values(rounds)) {
    if (round && !round.solved) round.answer = '';
  }
  return rounds;
}

export function loadState(storage) {
  try {
    const store = storage ?? globalThis.localStorage;
    const raw = store.getItem(content.storageKey);
    snapshots.set(store, raw);
    const stored = JSON.parse(raw);
    if (!stored || !Array.isArray(stored.profiles) || !Array.isArray(stored.attempts)) return initialState();
    const rounds = restoreRounds(stored.rounds);
    const readingRounds = restoreRounds(stored.readingRounds);
    const workshops = profileWorkspaces(stored.profiles, stored.workshops);
    const languageWorkshops = profileWorkspaces(stored.profiles, stored.languageWorkshops);
    return { ...stored, rounds, readingRounds, helpUsage: stored.helpUsage ?? {}, workshops, languageWorkshops };
  } catch {
    return initialState();
  }
}

export function saveState(state, storage) {
  try {
    const store = storage ?? globalThis.localStorage;
    // Refuse to overwrite changes made by another tab before its storage event arrives.
    if (snapshots.has(store) && store.getItem(content.storageKey) !== snapshots.get(store)) return false;
    const raw = JSON.stringify(state);
    store.setItem(content.storageKey, raw);
    snapshots.set(store, raw);
    return true;
  } catch {
    return false;
  }
}
