import { content } from '../../config/content.js';

export const initialState = () => ({ profiles: [], activeId: null, attempts: [], rounds: {}, readingRounds: {}, helpUsage: {}, workshops: {}, languageWorkshops: {} });

export function currentProfile(state) {
  return state.profiles.find(profile => profile.id === state.activeId);
}
function taskList(grade, subject) {
  return subject === 'reading' ? content.readingTasks[grade] : content.tasks[grade];
}
export function taskFor(grade, index, subject = 'math') {
  return taskList(grade, subject)?.[index];
}
export function instructionFor(task, interest, index) {
  if (!interest?.stories?.length) return task.instruction;
  const story = interest.stories[index % interest.stories.length];
  const action = task.op === '+' ? story.add : story.subtract;
  return `${story.start.replace('{a}', task.a)} ${action.replace('{b}', task.b)} Wie viele sind es jetzt?`;
}
export function answerFor(task) {
  return task.op === '+' ? task.a + task.b : task.a - task.b;
}
function freshRound(index) {
  return { index, solved: false, complete: false, answer: '', hint: false };
}
function roundsForSubject(state, subject) {
  return subject === 'reading' ? state.readingRounds : state.rounds;
}
export function roundFor(state, profile, subject = 'math') {
  return roundsForSubject(state, subject)[profile.id] ||= freshRound(0);
}
export function taskNumberInRound(index, size = content.roundSize) {
  return index % size + 1;
}
export function roundSizeFor(subject) {
  return subject === 'reading' ? content.readingRoundSize : content.roundSize;
}
export function startNextRound(state, profile, subject = 'math') {
  const { index } = roundFor(state, profile, subject);
  const nextIndex = (index + 1) % taskList(profile.grade, subject).length;
  roundsForSubject(state, subject)[profile.id] = freshRound(nextIndex);
}
export function recordHelpOpening(state, profile, kind, subject = 'math') {
  const round = roundFor(state, profile, subject);
  const task = taskFor(profile.grade, round.index, subject);
  const profileUsage = state.helpUsage[profile.id] ??= {};
  const taskUsage = profileUsage[task.id] ??= {};
  taskUsage[kind] ??= { attemptAfter: false };

  const openedHelp = round.openedHelp ??= [];
  if (!openedHelp.includes(kind)) openedHelp.push(kind);
  round.hint = true;
}
export function recordAttempt(state, profile, task, input, subject = 'math') {
  const round = roundFor(state, profile, subject);
  const reading = subject === 'reading';
  const result = reading ? task.answerIndex : answerFor(task);
  const correct = Number(input) === result;
  const digits = String(result);
  const reversedDigits = !reading && !correct && digits.length === 2 && input === digits[1] + digits[0];
  state.attempts.push({ profileId: profile.id, taskId: task.id, correct, hint: round.hint, reversedDigits });

  const taskUsage = state.helpUsage[profile.id]?.[task.id];
  for (const kind of round.openedHelp ?? []) {
    taskUsage[kind].attemptAfter = true;
  }
  return correct;
}
export function withoutProfile(state, id) {
  const rounds = { ...state.rounds };
  const readingRounds = { ...state.readingRounds };
  const helpUsage = { ...state.helpUsage };
  delete rounds[id];
  delete readingRounds[id];
  delete helpUsage[id];
  const workshops = { ...state.workshops };
  delete workshops[id];
  const languageWorkshops = { ...state.languageWorkshops };
  delete languageWorkshops[id];
  return {
    ...state,
    rounds,
    readingRounds,
    helpUsage,
    workshops,
    languageWorkshops,
    profiles: state.profiles.filter(profile => profile.id !== id),
    attempts: state.attempts.filter(attempt => attempt.profileId !== id),
    activeId: state.activeId === id ? null : state.activeId
  };
}
