import { workshopText as text } from '../../config/locales/workshops-de-AT.js';
import { escapeHtml as esc } from './html.js';

export function renderCompetencyReport(report, { id, title, intro, objective }) {
  return `<section class="workshop-report" id="${esc(id)}" aria-labelledby="${esc(id)}-heading">
    <h2 id="${esc(id)}-heading">${esc(title)}</h2><p>${esc(intro)}</p>
    <ul>${report.map(({ competency, progress }) => `<li data-competency="${esc(competency.id)}">
      <h3>${esc(objective(competency))}</h3>
      <strong>${esc(text.statuses[progress.status])}</strong>
      ${progress.attempts ? `<p>${esc(text.observations(progress.attempts, progress.distinctObserved, progress.correct,
        progress.independent, progress.supported))}</p>` : ''}
      ${progress.days ? `<p>${esc(text.variations(progress.representations.length, progress.days))}</p>` : ''}
      ${progress.paused ? `<p>${esc(text.paused(progress.paused))}</p>` : ''}
      ${progress.skipped ? `<p>${esc(text.skipped(progress.skipped))}</p>` : ''}
      ${progress.supportKinds.length ? `<p>${esc(text.supportUsed(progress.supportKinds.map(kind => text.supportKinds[kind]).join(', ')))}</p>` : ''}
      ${progress.attempts && progress.distinctObserved < 2 ? `<p>${esc(text.followUp)}</p>` : ''}
    </li>`).join('')}</ul>
  </section>`;
}
