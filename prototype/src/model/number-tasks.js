import { moveUnits, placeValuesOf, totalOf } from './number-board.js';

export function startingBoard(task, max) {
  const board = placeValuesOf(task.kind === 'build' ? 0 : task.value);
  if (task.kind === 'bundle') return moveUnits(board, { type: 'unbundle', level: task.part + 1 }, { max });
  return board;
}

export function usesBoard(task) {
  return ['bundle', 'unbundle', 'build'].includes(task.kind);
}

export function checkAnswer(task, answer, counts, max) {
  if (task.kind === 'build') return totalOf(counts) === task.value;
  if (task.kind === 'bundle' || task.kind === 'unbundle') {
    const expected = moveUnits(startingBoard(task, max), { type: task.kind, level: task.part }, { max });
    const initial = startingBoard(task, max);
    return totalOf(counts) === task.value && counts[task.part] === expected[task.part] &&
      counts[task.kind === 'bundle' ? task.part + 1 : task.part - 1] ===
        expected[task.kind === 'bundle' ? task.part + 1 : task.part - 1] &&
      counts.every((count, level) => level === task.part ||
        level === (task.kind === 'bundle' ? task.part + 1 : task.part - 1) || count === initial[level]);
  }
  if (typeof answer !== 'string' || !/^\d{1,4}$/.test(answer.trim())) return null;
  if (task.kind === 'decomposition') return Number(answer) === task.value - task.part;
  if (task.kind === 'place') return Number(answer) === placeValuesOf(task.value)[task.part];
  return Number(answer) === task.value;
}
