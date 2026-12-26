import { languageResources } from '../../config/language-content.js';

const openStrategies = new Set(['open', 'review']);
const autoStrategies = new Set(['exact', 'normalized', 'alternatives', 'dictionary', 'rule', 'structure']);

const equal = (first, second) =>
  first.length === second.length && first.every((value, index) => value === second[index]);

const rules = Object.freeze({
  'question-mark': tokens => equal(tokens, ['?']),
});

export function startingLanguageAnswer() {
  return [];
}

function answerTokens(task, answer) {
  if (task.response === 'text') {
    return typeof answer === 'string' && answer.trim() ? [answer] : null;
  }
  if (!Array.isArray(answer) || !answer.length || new Set(answer).size !== answer.length) return null;
  const labels = new Map(task.tiles.map(tile => [tile.id, tile.label]));
  if (answer.some(id => !labels.has(id))) return null;
  return answer.map(id => labels.get(id));
}

function normalize(value, { foldCase = false, collapseSpace = false } = {}, locale = 'de-AT') {
  const composed = value.normalize('NFC');
  const spaced = collapseSpace ? composed.trim().replace(/\s+/gu, ' ') : composed;
  return foldCase ? spaced.toLocaleLowerCase(locale) : spaced;
}

function structuralMatch(tokens, { blocks, connector, terminator }) {
  if (tokens.at(-1) !== terminator) return false;
  const clauses = [[]];
  for (const token of tokens.slice(0, -1)) {
    if (token === connector) clauses.push([]);
    else clauses.at(-1).push(token);
  }
  if (clauses.length !== blocks.length) return false;
  const remaining = blocks.slice();
  for (const clause of clauses) {
    const index = remaining.findIndex(block => equal(clause, block));
    if (index < 0) return false;
    remaining.splice(index, 1);
  }
  return true;
}

function matches(task, tokens) {
  const { strategy, sequence, sequences, entries, rule, normalization } = task.validation;
  switch (strategy) {
    case 'exact':
      return equal(tokens, sequence);
    case 'normalized': {
      const normalized = values => values.map(value => normalize(value, normalization, task.locale));
      return equal(normalized(tokens), normalized(sequence));
    }
    case 'alternatives':
      return sequences.some(option => equal(tokens, option));
    case 'dictionary':
      return tokens.length === 1 && entries.some(id => languageResources[id].acceptedVariants.includes(tokens[0]));
    case 'rule':
      return rules[rule](tokens);
    case 'structure':
      return structuralMatch(tokens, task.validation);
    default:
      return false;
  }
}

export function minimumLanguageSlots(task) {
  if (task.response === 'text' || openStrategies.has(task.validation.strategy)) return 1;
  return Math.min(...candidateSolutions(task.validation).map(solution => solution.length));
}

export function evaluateLanguageAnswer(task, answer) {
  const strategy = task.validation.strategy;
  if (openStrategies.has(strategy)) {
    return typeof answer === 'string' && answer.trim() ? strategy : 'incomplete';
  }
  const tokens = answerTokens(task, answer);
  if (!tokens || tokens.length < minimumLanguageSlots(task)) return 'incomplete';
  return matches(task, tokens) ? 'correct' : 'incorrect';
}

export function validateLanguageAnswer(task, answer) {
  const result = evaluateLanguageAnswer(task, answer);
  return result === 'correct' ? true : result === 'incorrect' ? false : null;
}

function tokenSequence(sequence) {
  return Array.isArray(sequence) && sequence.length > 0 &&
    sequence.every(token => typeof token === 'string' && token.trim());
}

function candidateSolutions({ strategy, sequence, sequences, entries, rule, blocks, connector, terminator }) {
  if ((strategy === 'exact' || strategy === 'normalized') && tokenSequence(sequence)) return [sequence];
  if (strategy === 'alternatives' && Array.isArray(sequences) && sequences.length > 1 &&
      sequences.every(tokenSequence)) return sequences;
  if (strategy === 'dictionary' && Array.isArray(entries) && entries.length &&
      entries.every(id => Object.hasOwn(languageResources, id))) {
    return entries.flatMap(id => languageResources[id].acceptedVariants.map(value => [value]));
  }
  if (strategy === 'rule' && rule === 'question-mark') return [['?']];
  if (strategy === 'structure' && Array.isArray(blocks) && blocks.length > 1 && blocks.every(tokenSequence) &&
      tokenSequence([connector, terminator]) && connector !== terminator &&
      blocks.every(block => !block.includes(connector) && !block.includes(terminator))) {
    return [[...blocks.flatMap((block, index) => index ? [connector, ...block] : block), terminator]];
  }
  throw new Error('Invalid language validation rule');
}

function reachable(sequence, labels) {
  const pool = labels.slice();
  return sequence.every(token => {
    const index = pool.indexOf(token);
    if (index < 0) return false;
    pool.splice(index, 1);
    return true;
  });
}

export function validateLanguageTasks(workshop) {
  const taskIds = new Set();
  const competencies = new Set(workshop.competencies.map(item => item.id));
  for (const task of workshop.tasks) {
    const { id, grade, competency, tiles, validation, response } = task;
    if (typeof id !== 'string' || !id || taskIds.has(id) || !workshop.grades.includes(grade) ||
        !competencies.has(competency) || !validation ||
        (response !== undefined && response !== 'text')) {
      throw new Error('Invalid language task');
    }
    taskIds.add(id);

    if (openStrategies.has(validation.strategy)) {
      if (response !== 'text') throw new Error('Open language work requires a text response');
      continue;
    }
    if (!autoStrategies.has(validation.strategy)) throw new Error('Unknown language validation strategy');
    const solutions = candidateSolutions(validation);
    if (response === 'text') {
      if (solutions.some(solution => solution.length !== 1)) throw new Error('Invalid text answer key');
      continue;
    }
    if (!Array.isArray(tiles) || !tiles.length || tiles.some(tile => !tokenSequence([tile.id, tile.label])) ||
        new Set(tiles.map(tile => tile.id)).size !== tiles.length) throw new Error('Invalid language tiles');
    const labels = tiles.map(tile => tile.label);
    if (solutions.some(solution => !reachable(solution, labels))) throw new Error('Unreachable language solution');
  }
}
