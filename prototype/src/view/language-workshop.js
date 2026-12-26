import { curriculum, learningModes } from '../../config/workshops.js';
import { languageText as text } from '../../config/locales/language-de-AT.js';
import { workshopText as shared } from '../../config/locales/workshops-de-AT.js';
import { renderCompetencyReport } from './competency-report.js';
import { escapeHtml as esc } from './html.js';

function button(label, action, { primary, disabled, tile, extra = '' } = {}) {
  const tileAttribute = tile ? `data-tile="${esc(tile)}"` : '';
  return `<button type="button" class="button ${primary ? 'primary' : 'secondary'}"
    data-action="language-${action}" ${tileAttribute} ${disabled ? 'aria-disabled="true"' : ''} ${extra}>${esc(label)}</button>`;
}

function select(id, label, options, value) {
  return `<label class="workshop-option" for="${id}">${esc(label)}
    <select id="${id}">${options.map(([key, name]) =>
      `<option value="${esc(key)}"${key === value ? ' selected' : ''}>${esc(name)}</option>`).join('')}</select>
  </label>`;
}

export function renderLanguageSubject() {
  return `<section class="narrow" id="language-subject">
    <h1>${esc(text.subject)}</h1><p class="lead">${esc(text.intro)}</p>
    ${button(text.open, 'open', { primary: true })}
  </section>`;
}

function controls(workspace, tasks) {
  const { session } = workspace;
  return `<section class="workshop-panel" aria-label="${esc(shared.optionGroup)}">
    <div class="workshop-preferences">
      ${select('language-mode', shared.mode, Object.keys(learningModes).map(mode => [mode, shared.modes[mode]]), session.mode)}
      ${select('language-grade', text.grade, curriculum.grades.map(grade => [grade, text.gradeOption(grade)]), session.range)}
      ${select('language-task', text.task, tasks.map(task => [task.id, `${text.kinds[task.kind]} · ${task.title}`]), session.taskId)}
    </div>
    <label class="language-readable" for="language-readable"><input type="checkbox" id="language-readable"${workspace.readable ? ' checked' : ''}>
      <span>${esc(text.readable)}</span></label>
  </section>`;
}

function availableTiles(task, workspace) {
  const { tokens, session } = workspace;
  if (session.solved) return '';
  return `<div class="language-available" aria-labelledby="language-choices">
    <h3 id="language-choices">${esc(text.choiceLabel)}</h3>
    <ul class="language-tiles">${task.tiles.map(tile => `<li>${button(tile.label, 'tile', {
      tile: tile.id, disabled: tokens.includes(tile.id),
      extra: `aria-label="${esc(text.add(tile.label))}"`
    })}</li>`).join('')}</ul>
  </div>`;
}

function answerTiles(task, workspace, slots) {
  const { tokens, session } = workspace;
  const labels = new Map(task.tiles.map(tile => [tile.id, tile.label]));
  const instructions = task.kind === 'instructions';
  const unitActions = (token, label, index) => session.solved ? '' : `<div class="language-order-actions">
    ${button('↑', 'earlier', { tile: token, disabled: index === 0, extra: `aria-label="${esc(text.earlier(label))}"` })}
    ${button('↓', 'later', { tile: token, disabled: index === tokens.length - 1, extra: `aria-label="${esc(text.later(label))}"` })}
    ${button('×', 'remove', { tile: token, extra: `aria-label="${esc(text.remove(label))}"` })}
  </div>`;
  return `<div class="language-current" aria-labelledby="language-current-title">
    <h3 id="language-current-title">${esc(text.orderLabel)}</h3>
    ${tokens.length ? '' : `<p>${esc(text.emptyOrder)}</p>`}
    <ol id="language-answer" class="language-order">${tokens.map((token, index) => {
      const label = labels.get(token);
      return `<li data-tile="${esc(token)}"><span>${esc(label)}</span>${unitActions(token, label, index)}</li>`;
    }).join('')}</ol>
    ${instructions && !session.solved ? `<p>${esc(tokens.length >= slots ? text.orderComplete :
      text.nextInstructionStep(tokens.length + 1))}</p>` : ''}
    ${session.solved ? '' : `<div class="workshop-actions">
      ${button(shared.undo, 'undo', { disabled: !workspace.undo.length })}
      ${button(text.clear, 'reset', { disabled: !tokens.length })}
    </div>`}
  </div>`;
}

function guidance(task, active) {
  const control = button(active ? shared.hideHint : shared.showHint, 'hint', {
    extra: `aria-expanded="${Boolean(active)}" aria-controls="language-guidance"`
  });
  const illustration = active === 'example' ? task.example : task.hint;
  return `<section class="workshop-help">
    ${control}
    <div id="language-guidance"${active ? '' : ' hidden'}>${active ? `
      <p>${esc(illustration)}</p>
      ${active === 'prompt' && task.example ? button(shared.showExample, 'example') : ''}
    ` : ''}</div>
  </section>`;
}

function exercise(view, ui) {
  const { task, workspace, tasks, slots, offer, comparableTask } = view;
  const { session } = workspace;
  const index = tasks.findIndex(item => item.id === task.id);
  const canScore = session.mode !== 'exploration';
  const showNext = index < tasks.length - 1;
  return `<section class="workshop-panel language-exercise${workspace.readable ? ' language-readable-text' : ''}"
      aria-labelledby="language-task-title">
    <h2 id="language-task-title" tabindex="-1">${esc(task.title)}</h2>
    ${task.context ? `<p class="language-context">${esc(task.context)}</p>` : ''}
    <p id="language-question" class="workshop-question">${esc(task.prompt)}</p>
    ${availableTiles(task, workspace)}
    ${answerTiles(task, workspace, slots)}
    <p id="language-board-feedback" role="status">${esc(ui.boardFeedback ?? '')}</p>
    ${session.solved ? '' : guidance(task, ui.guidance)}
    ${canScore && !session.solved ? `<form id="language-answer-form" aria-labelledby="language-question">
      <button type="submit" class="button primary">${esc(shared.check)}</button></form>` : ''}
    <p id="language-feedback" role="status" tabindex="-1">${esc(session.solved ? shared.correct : ui.feedback ?? '')}</p>
    ${offer ? `<div class="workshop-offer">
      <p>${esc(shared.foundationReason(languageObjective({ id: offer.competency })))}</p>
      ${button(shared.foundation, 'foundation')}
    </div>` : ''}
    <div class="workshop-actions">
      ${workspace.returnTo ? button(comparableTask ? text.similarTask : shared.revisit, 'revisit-language', { primary: session.solved }) : ''}
      ${!workspace.returnTo && showNext ? button(canScore && !session.solved ? shared.skip : shared.next, 'next') : ''}
      ${session.solved ? button(text.restart, 'retry') : ''}
    </div>
  </section>`;
}

export function renderLanguageWorkshop(view, ui) {
  const { workspace } = view;
  if (workspace.session.paused) return `<section class="narrow workshop-pause" id="language-workshop">
    <h1>${esc(shared.pauseTitle)}</h1><p>${esc(shared.pauseCopy)}</p>${button(shared.resume, 'resume', { primary: true })}
    ${workspace.bridge ? button(text.bridgeReturn, 'revisit') : ''}
  </section>`;
  return `<section id="language-workshop" class="workshop-wrap">
    <div class="workshop-navigation">
      ${button(text.backToSubject, 'subject')}${button(shared.pause, 'pause')}
    </div>
    <h1>${esc(text.title)}</h1>
    <p class="workshop-intro">${esc(shared.descriptions[workspace.session.mode])}</p>
    ${workspace.bridge ? `<div class="workshop-panel language-bridge">
      <p>${esc(text.bridgeIntro)}</p>${button(text.bridgeReturn, 'revisit', { primary: workspace.session.solved })}
    </div>` : ''}
    ${controls(workspace, view.tasks)}
    ${exercise(view, ui)}
  </section>`;
}

function languageObjective(competency) {
  return text.objectives[competency.id] ?? competency.label ?? competency.objective ?? competency.id;
}

export function renderLanguageReport(report) {
  return renderCompetencyReport(report, {
    id: 'language-report', title: text.reportTitle, intro: text.reportIntro, objective: languageObjective
  });
}
