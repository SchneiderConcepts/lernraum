/** @typedef {{ type: 'add' | 'remove' } | { type: 'bundle' | 'unbundle', level: number }} BoardAction */
/** @typedef {{ max: number, automatic?: boolean }} BoardOptions */

const BASE = 10;
const MAX_LEVEL = 3;
export const weights = Object.freeze(Array.from({ length: MAX_LEVEL + 1 }, (_, level) => BASE ** level));

/** @param {readonly number[]} counts */
export const totalOf = counts => counts.reduce((total, count, level) => total + count * weights[level], 0);
/** @param {number} total */
export const placeValuesOf = total => weights.map(weight => Math.floor(total / weight) % BASE);

/**
 * @param {unknown} counts
 * @param {number} max
 * @returns {counts is number[]}
 */
export function isBoard(counts, max) {
  return Array.isArray(counts) && counts.length === weights.length &&
    weights.every((_, level) => Number.isSafeInteger(counts[level]) && counts[level] >= 0) && totalOf(counts) <= max;
}

/**
 * @param {readonly number[]} counts
 * @param {BoardAction} action
 * @param {BoardOptions} [options]
 * @returns {number[] | null}
 */
export function moveUnits(counts, action, options) {
  if (!options) return null;
  const { max, automatic = false } = options;
  const total = totalOf(counts);
  const next = counts.slice();
  switch (action.type) {
    case 'add':
      if (total >= max) return null;
      next[0]++;
      if (automatic) {
        for (let index = 0; index < MAX_LEVEL; index++) {
          const grouped = Math.floor(next[index] / BASE);
          next[index] -= grouped * BASE;
          next[index + 1] += grouped;
        }
      }
      break;
    case 'remove':
      if (!next[0]) return null;
      next[0]--;
      break;
    case 'bundle': {
      const { level } = action;
      if (!Number.isInteger(level) || level < 0 || level >= MAX_LEVEL || next[level] < BASE) return null;
      next[level] -= BASE;
      next[level + 1]++;
      break;
    }
    case 'unbundle': {
      const { level } = action;
      if (!Number.isInteger(level) || level < 1 || level > MAX_LEVEL || !next[level]) return null;
      next[level]--;
      next[level - 1] += BASE;
      break;
    }
    default:
      return null;
  }
  return isBoard(next, max) ? next : null;
}

/**
 * @param {readonly number[]} counts
 * @param {number} max
 * @param {number} maxFieldCapacity
 */
export function boardProjection(counts, max, maxFieldCapacity) {
  const total = totalOf(counts);
  const places = placeValuesOf(total);
  const capacity = Math.min(max, maxFieldCapacity);
  const fullFields = total > capacity ? Math.floor(total / capacity) : 0;
  return {
    total, places, counts,
    field: { capacity, fullFields, visible: total - (capacity * fullFields) },
    position: (total / max) * 100,
    expanded: places.map((digit, level) => digit * weights[level]).filter(Boolean).reverse()
  };
}
