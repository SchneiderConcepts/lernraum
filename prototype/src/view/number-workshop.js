import { learningModes, numberRange, numberWorkshop } from '../../config/workshops.js';
import { workshopText as text } from '../../config/locales/workshops-de-AT.js';
import { languageText } from '../../config/locales/language-de-AT.js';
import { renderCompetencyReport } from './competency-report.js';
import { boardProjection, weights } from '../model/number-board.js';
import { usesBoard } from '../model/number-tasks.js';
import { escapeHtml as esc } from './html.js';

const format = new Intl.NumberFormat('de-AT');
const number = value => format.format(value);

function button(label, action, { primary = false, disabled = false, level, extra = '' } = {}) {
  const levelAttribute = Number.isInteger(level) ? `data-level="${level}"` : '';
  return `<button type="button" class="button ${primary ? 'primary' : 'secondary'}"
    data-action="workshop-${action}" ${levelAttribute} ${disabled ? 'aria-disabled="true"' : ''} ${extra}>${esc(label)}</button>`;
}

function options(id, label, entries, value) {
  return `<label class="workshop-option" for="${id}">${esc(label)}
    <select id="${id}">${entries.map(([key, name]) =>
      `<option value="${esc(key)}"${key === value ? ' selected' : ''}>${esc(name)}</option>`).join('')}</select>
  </label>`;
}

function controls(workspace, board, canMove) {
  if (!canMove) return '';
  return `<div class="workshop-actions">
    ${button(text.add, 'add', { disabled: board.total >= workspace.session.range })}
    ${button(text.remove, 'remove', { disabled: board.counts[0] === 0 })}
    ${button(text.undo, 'undo', { disabled: workspace.undo.length === 0 })}
  </div>`;
}

function boxes(board, max, canMove) {
  const groups = board.counts.map((count, level) => {
    if (weights[level] > max) return '';
    const packed = level < board.counts.length - 1 && weights[level + 1] <= max;
    const visible = Math.min(count, 20);
    const pictures = Array.from({ length: visible }, () => `<span class="workshop-unit unit-${level}"></span>`).join('');
    return `<li class="workshop-box">
      <h3>${esc(text.materialNames[level])}</h3>
      <p class="workshop-unit-count" data-count="${level}">${number(count)}</p>
      <div class="workshop-units" aria-hidden="true">${pictures}${visible < count ? '…' : ''}</div>
      ${canMove && packed ? button(text.bundle[level], 'bundle', { level, disabled: count < 10 }) : ''}
      ${canMove && level > 0 ? button(text.unbundle[level], 'unbundle', { level, disabled: count === 0 }) : ''}
    </li>`;
  }).join('');
  return `<ul class="workshop-boxes" id="workshop-boxes">${groups}</ul>${canMove ? `<p>${esc(text.groupRule)}</p>` : ''}`;
}

function field({ field: { capacity, fullFields, visible } }) {
  const rowSize = capacity >= 100 ? 10 : 5;
  const rows = Array.from({ length: Math.ceil(capacity / rowSize) }, (_, row) => {
    const rowStart = row * rowSize;
    const cells = Array.from({ length: Math.min(rowSize, capacity - rowStart) },
      (_, column) => rowStart + column < visible);
    const description = text.fieldRow(row + 1, cells.map(occupied => occupied ? text.fieldDot : text.fieldGap).join(', '));
    return `<li><span class="workshop-visually-hidden">${esc(description)}</span>
      <span class="workshop-field-row" aria-hidden="true">${cells.map(occupied =>
        `<i class="${occupied ? 'occupied' : ''}"></i>`).join('')}</span>
    </li>`;
  }).join('');
  return `<figure class="workshop-field" id="workshop-field">
    <figcaption>${esc(text.fieldTitle(capacity))}</figcaption>
    ${fullFields ? `<p>${esc(text.fullFields(fullFields))}</p>` : ''}
    <ol class="workshop-field-grid">${rows}</ol>
  </figure>`;
}

function line(board, range) {
  const markers = Array.from({ length: range.ticks + 1 }, (_, index) =>
    `<li>${number((range.max / range.ticks) * index)}</li>`).join('');
  return `<div id="workshop-line" class="workshop-line">
    <div aria-hidden="true" class="workshop-meter"><progress tabindex="-1" value="${board.total}" max="${range.max}"></progress></div>
    <ol aria-hidden="true">${markers}</ol>
    <p>${esc(text.linePosition(number(board.total)))}</p>
  </div>`;
}

function placeTable(board, max) {
  const rows = board.places.map((digit, level) => weights[level] > max ? '' :
    `<tr><th scope="row">${esc(text.level[level])}</th><td>${digit}</td><td>${number(digit * weights[level])}</td></tr>`).reverse().join('');
  return `<table class="workshop-place-table" id="workshop-place-table"><caption>${esc(text.tableTitle)}</caption>
    <thead><tr><th scope="col">${esc(text.columnPlace)}</th><th scope="col">${esc(text.columnDigit)}</th>
    <th scope="col">${esc(text.columnValue)}</th></tr></thead><tbody>${rows}</tbody></table>`;
}

function symbolic(board) {
  const terms = board.expanded.length ? board.expanded.map(number).join(' + ') : '0';
  return `<p id="workshop-symbolic" class="workshop-equation">${esc(text.equation(number(board.total), terms))}</p>`;
}

function representation(workspace, board, range, canMove) {
  switch (workspace.representation) {
    case 'field': return field(board);
    case 'number-line': return line(board, range);
    case 'place-table': return placeTable(board, range.max);
    case 'symbolic': return symbolic(board);
    default: return boxes(board, range.max, canMove);
  }
}

function guidance(ui, task) {
  return `<div class="workshop-help">
    ${button(ui.guidance ? text.hideHint : text.showHint, 'hint', {
      extra: `aria-expanded="${Boolean(ui.guidance)}" aria-controls="workshop-guidance"`
    })}
    <div id="workshop-guidance"${ui.guidance ? '' : ' hidden'}>${ui.guidance ? `
      <p>${esc(text.strategies[task.kind][ui.guidance])}</p>
      ${ui.guidance === 'prompt' ? button(text.showExample, 'example') : ''}
    ` : ''}</div>
  </div>`;
}

function exercise(view, ui) {
  const { task, session, offer, position, returning, languageLink } = view;
  if (!task) return '';
  const last = position.index === position.length - 1;
  return `<section class="workshop-exercise" aria-labelledby="workshop-question">
    ${session.solved ? '' : guidance(ui, task)}
    <form id="workshop-answer-form" aria-labelledby="workshop-question" novalidate>
      ${session.solved ? '' : `${usesBoard(task) ? '' : `<label for="workshop-answer">${esc(text.answer)}</label>
      <input id="workshop-answer" name="answer" type="text" inputmode="numeric" maxlength="4"
        autocomplete="off" value="${esc(ui.draft)}" aria-describedby="workshop-feedback">`}
      <button class="button primary" type="submit">${esc(text.check)}</button>`}
    </form>
    <p id="workshop-feedback" role="status" tabindex="-1">${esc(session.solved ? text.correct : ui.feedback ?? '')}</p>
    ${offer ? `<div class="workshop-offer"><p>${esc(text.foundationReason(text.objectives[offer.competency]))}</p>
      ${button(text.foundation, 'foundation')}</div>` : ''}
    ${languageLink ? `<div class="workshop-offer number-language-offer">
      <p>${esc(languageText.bridgeOffer)}</p>${button(languageText.bridgeOpen, 'language-foundation')}
    </div>` : ''}
    <div class="workshop-actions">
      ${returning ? button(text.revisit, 'revisit', { primary: session.solved }) : ''}
      ${!returning && !last ? button(session.solved ? text.next : text.skip, 'next', { primary: session.solved }) : ''}
      ${!returning && last && session.solved ? `<p>${esc(text.done)}</p>${button(text.restart, 'restart')}` : ''}
    </div>
  </section>`;
}

export function renderNumberWorkshop(view, ui) {
  const { workspace, task, session, canMove, motivated, manualOnly, position } = view;
  if (session.paused) return `<section class="narrow workshop-pause" id="number-workshop">
    <h1>${esc(text.pauseTitle)}</h1><p>${esc(text.pauseCopy)}</p>${button(text.resume, 'resume', { primary: true })}
  </section>`;
  const range = numberRange(session.range);
  const board = boardProjection(workspace.counts, range.max, numberWorkshop.maxFieldCapacity);
  const hideTotal = task?.kind === 'quantity' && workspace.representation === 'field' && !session.solved;
  return `<section id="number-workshop" class="workshop-wrap">
    <div class="workshop-navigation">
      ${button(text.back, 'home')}${button(text.pause, 'pause')}
    </div>
    <h1>${esc(text.title)}</h1>
    <p class="workshop-intro">${esc(text.descriptions[session.mode])}</p>
    <section class="workshop-panel" aria-label="${esc(text.optionGroup)}">
      <div class="workshop-preferences">
        ${options('workshop-mode', text.mode, Object.keys(learningModes).map(mode => [mode, text.modes[mode]]), session.mode)}
        ${options('workshop-range', text.range, numberWorkshop.ranges.map(({ max }) => [max, text.rangeOption(max)]), session.range)}
        ${options('workshop-representation', text.representation, numberWorkshop.representations.map(item =>
          [item, text.representations[item]]), workspace.representation)}
        ${canMove && !manualOnly ? options('workshop-bundling', text.bundling, numberWorkshop.bundling.map(item =>
          [item, text.bundlingModes[item]]), workspace.bundling) : ''}
      </div>
    </section>
    ${task ? `<section class="workshop-task-header" aria-labelledby="workshop-exercise-title">
      <div><h2 id="workshop-exercise-title" tabindex="-1">${esc(text.exerciseTitle)}</h2>
      <p>${esc(text.exercisePosition(position.index + 1, position.length))}</p></div>
      <p id="workshop-question" class="workshop-question">${esc(text.exercise[task.kind](task))}</p>
      ${manualOnly ? `<p>${esc(text.adjustedBundling)}</p>` : ''}
    </section>` : ''}
    <section class="workshop-panel workshop-board" aria-labelledby="workshop-representation-label">
      <div class="workshop-board-title">
        <h2 id="workshop-representation-label" tabindex="-1">${esc(text.representations[workspace.representation])}</h2>
        ${hideTotal ? '' : `<div class="workshop-total"><span id="workshop-total-label">${esc(text.total)}</span>
          <output id="workshop-total" aria-labelledby="workshop-total-label">${number(board.total)}</output></div>`}
      </div>
      ${controls(workspace, board, canMove)}
      ${representation(workspace, board, range, canMove)}
      <p class="workshop-board-status" id="workshop-board-status" role="status">${esc(ui.boardNotice ?? '')}</p>
    </section>
    ${exercise(view, ui)}
    ${motivated && !task ? `<p class="workshop-motivation">${esc(text.motivation)}</p>` : ''}
  </section>`;
}

export function renderWorkshopReport(report) {
  return renderCompetencyReport(report, {
    id: 'workshop-report', title: text.reportTitle, intro: text.reportIntro,
    objective: competency => text.objectives[competency.objective]
  });
}
