import { content } from '../../config/content.js';
import { currentProfile, taskFor, instructionFor, roundFor, roundSizeFor, taskNumberInRound } from '../model/state.js';

import { curriculum } from '../../config/workshops.js';
import { workshopText } from '../../config/locales/workshops-de-AT.js';
import { languageText } from '../../config/locales/language-de-AT.js';
import { escapeHtml as esc } from './html.js';
import { renderNumberWorkshop, renderWorkshopReport } from './number-workshop.js';
import { renderLanguageReport, renderLanguageSubject, renderLanguageWorkshop } from './language-workshop.js';

const button = (label, action, cls = 'button secondary', extra = '') => `<button type="button" class="${cls}" data-action="${action}" ${extra}>${label}</button>`;
const icon = value => `<span aria-hidden="true">${value}</span>`;
function shell(body, state, page) {
  const profile = currentProfile(state);
  return `<header class="topbar ${page === 'learn' ? 'learning-header' : ''}"><div class="top-inner"><button class="brand" data-action="home"><span class="brand-mark" aria-hidden="true">✳</span><span>${esc(content.brand)}<small>Ein Raum zum Wachsen</small></span></button><nav aria-label="Hauptnavigation">${button('Start', 'home', page === 'home' ? 'nav active' : 'nav')}${button('Für Begleitpersonen', 'grownups', page === 'grownups' ? 'nav active' : 'nav')}</nav><button type="button" class="theme-toggle" data-action="toggle-theme" >${state.theme === 'dark' ? `${icon('☀')} Hell` : `${icon('☾')} Dunkel`}</button>${profile ? `<span class="profile-chip">${icon('◉')} ${esc(profile.name)}</span>` : ''}</div></header><main id="main" tabindex="-1">${body}</main><footer><span>Ein klickbarer Prototyp · Beispiele statt echter Lernstandsdiagnose</span><span>Deine Angaben bleiben in diesem Browser.</span></footer>`;
}
function home(state) {
  const profile = currentProfile(state);
  return `<section class="hero"><div class="hero-copy"><span class="eyebrow">HALLO ${icon('✦')}</span><h1>Hallo, schön, dass<br><em>du da bist!</em></h1><p>Hier kannst du in deinem Tempo lernen. Ich bin an deiner Seite.</p><div class="actions">${button(esc(workshopText.title), 'workshop-open', 'button primary')}${button(esc(languageText.homeEntry), 'language-open')}${profile && !content.tasks[profile.grade] ? '' : button(profile ? 'Mathe weiterlernen <span aria-hidden="true">→</span>' : 'Mathe starten <span aria-hidden="true">→</span>', profile ? 'learn' : 'setup', 'button secondary')}${profile && !content.readingTasks[profile.grade] ? '' : button('Deutsch lesen', 'read')}${button('So funktioniert’s', 'about', 'button text-button')}</div>${profile && !content.tasks[profile.grade] ? `<div class="notice" role="status">${esc(workshopText.olderGradeNotice(profile.grade))}</div>` : `<div class="gentle-note">${icon('♡')} Du kannst jederzeit eine Pause machen.</div>`}</div><div class="hero-art" aria-hidden="true"><div class="orbit orbit-one"></div><div class="orbit orbit-two"></div><span class="art-star star-one">✦</span><span class="art-star star-two">✧</span><span class="art-dot"></span><div class="mascot"><span class="eye left"></span><span class="eye right"></span><span class="smile"></span><span class="cheek one"></span><span class="cheek two"></span></div><div class="art-label">Schön, dass du hier bist!</div></div></section><section class="home-bottom"><div class="section-heading"><div><span class="eyebrow">DEIN LERNRAUM</span><h2>Wir lernen Schritt für Schritt.</h2></div><p>Hier kannst du ausprobieren und üben.</p></div><div class="feature-grid"><article class="feature"><div class="feature-icon mint" aria-hidden="true">✳</div><h3>In deinem Tempo</h3><p>Du hast Zeit. Eine Pause ist immer okay.</p></article><article class="feature"><div class="feature-icon peach" aria-hidden="true">✦</div><h3>Was magst du?</h3><p>Wähle aus, was dir gefällt.</p></article><article class="feature"><div class="feature-icon lavender" aria-hidden="true">♡</div><h3>Hilfe, wenn du willst</h3><p>Ich helfe dir bei der Aufgabe.</p></article></div></section>${state.profiles.length ? `<section class="profiles"><h2>Wer möchte lernen?</h2><div class="profile-list">${state.profiles.map(p => `<div class="profile-row"><button class="profile-select" data-action="select-profile" data-id="${esc(p.id)}"><span class="profile-avatar">${icon('✳')}</span><span><strong>${esc(p.name)}</strong><small>${esc(p.grade)}. Schulstufe · ${esc(content.interests.find(i=>i.id===p.interest)?.label || '')}</small></span>${p.id === state.activeId ? '<span class="selected-label">Ausgewählt</span>' : '<span aria-hidden="true">→</span>'}</button><button type="button" class="profile-delete" data-action="ask-delete" data-id="${esc(p.id)}" aria-label="Profil ${esc(p.name)} löschen">Löschen</button></div>`).join('')}</div>${button('+ Noch jemanden hinzufügen', 'setup', 'button secondary')}</section>` : ''}`;
}
function confirmDelete(state, ui) {
 const profile = state.profiles.find(p => p.id === ui.deleteId);
 if (!profile) return home(state);
 return `<section class="narrow"><div class="back">${button('← Abbrechen', 'cancel-delete', 'link-button')}</div><span class="eyebrow">PROFIL LÖSCHEN</span><h1>Profil wirklich löschen?</h1><div class="panel delete-confirm"><p>Das Profil <strong>${esc(profile.name)}</strong> und seine gespeicherten Lernaktivitäten werden aus diesem Browser gelöscht.</p><p>Das lässt sich nicht rückgängig machen. Andere Profile bleiben erhalten.</p><div class="actions">${button('Abbrechen', 'cancel-delete', 'button secondary')}${button('Profil endgültig löschen', 'confirm-delete', 'button danger')}</div></div></section>`;
}
function setup() {
 return `<section class="narrow"><div class="back">${button('← Zurück', 'home', 'link-button')}</div><span class="eyebrow">DEIN LERNPROFIL</span><h1>Wie möchtest du lernen?</h1><p class="lead">Bitte verwende einen Fantasienamen. Deine Angaben bleiben auf diesem Gerät.</p><form id="profile-form" class="panel form-panel" autocomplete="off"><label for="name">Wie dürfen wir dich nennen?</label><input id="name" name="name" maxlength="30" required autocomplete="off" autocorrect="off" autocapitalize="off" spellcheck="false" placeholder="Dein Fantasiename"><label for="grade">Welche Schulstufe besuchst du?</label><select id="grade" name="grade">${curriculum.grades.map(n=>`<option value="${n}">${n}. Schulstufe</option>`).join('')}</select><fieldset><legend>Was interessiert dich?</legend><p class="field-hint">Du kannst eine Themenwelt auswählen.</p><div class="interest-grid">${content.interests.map(i=>`<label class="interest"><input type="radio" name="interest" value="${esc(i.id)}" ><span><b aria-hidden="true">${i.icon}</b>${esc(i.label)}</span></label>`).join('')}</div></fieldset><button class="button primary" type="submit">Lernraum öffnen <span aria-hidden="true">→</span></button></form></section>`;
}
function placeValuePicture(amount, removed = 0) {
  const tens = Math.floor(amount / 10);
  const ones = amount % 10;
  const removedTens = Math.floor(removed / 10);
  const removedOnes = removed % 10;
  const row = (count, crossedOut, label, block, cells) => {
    if (!count) return '';
    const pieces = Array.from({ length: count }, (_, index) => {
      const mark = index >= count - crossedOut ? ' removed' : '';
      return `<span class="${block}${mark}">${cells}</span>`;
    }).join('');
    return `<div class="place-row"><span>${count} ${label}</span><div class="place-blocks">${pieces}</div></div>`;
  };

  return `<div class="place-value" aria-hidden="true">
    ${row(tens, removedTens, 'Zehner', 'ten-block', '<span></span>'.repeat(10))}
    ${row(ones, removedOnes, 'Einer', 'one-block', '')}
  </div>`;
}

function describePlaceValue(amount) {
  const tens = Math.floor(amount / 10);
  const ones = amount % 10;
  if (!tens) return `${ones} Einer`;
  if (!ones) return `${amount} als ${tens} Zehner`;
  return `${amount} als ${tens} Zehner und ${ones} Einer`;
}

function visualGroups(task, grade) {
  const subtract = task.op === '−';
  const placeValue = grade === 2;
  const dots = (count, removed = 0) => {
    const pieces = Array.from({ length: count }, (_, index) => {
      return `<span class="visual-dot${index >= count - removed ? ' removed' : ''}"></span>`;
    }).join('');
    return `<div class="visual-dots" aria-hidden="true">${pieces}</div>`;
  };
  const make = placeValue ? placeValuePicture : dots;
  const first = placeValue ? describePlaceValue(task.a) : `${task.a} Punkte`;
  const second = placeValue ? describePlaceValue(task.b) : `${task.b} Punkte`;
  const description = subtract
    ? `Zuerst sind es ${first}. ${second} sind durchgestrichen. Zähle, was übrig bleibt.`
    : `Zuerst sind es ${first}. Dazu kommen ${second}. Zähle beide Gruppen zusammen.`;
  const legend = placeValue
    ? 'Ein ganzer Streifen zählt 10. Ein einzelnes Kästchen zählt 1.'
    : 'Jeder Punkt steht für eins.';
  const firstOnes = task.a % 10;
  const secondOnes = task.b % 10;
  const hasOnes = subtract ? firstOnes > secondOnes : firstOnes + secondOnes > 0;
  const countStrips = subtract
    ? 'Zeig auf jeden Streifen ohne Strich. Sag beim ersten 10. Zähle für jeden weiteren 10 dazu.'
    : 'Zeig auf die Streifen bei „Zuerst“ und bei „Dazu“. Sag beim ersten 10. Zähle für jeden weiteren 10 dazu.';
  const countOnes = subtract
    ? 'Zähle für jedes einzelne Kästchen ohne Strich 1 weiter.'
    : 'Zähle für jedes einzelne Kästchen aus beiden Gruppen 1 weiter.';
  const group = (label, amount, removed) =>
    `<div class="visual-group"><strong>${label} ${amount}</strong>${make(amount, removed)}</div>`;

  return `<div id="visual-help" class="visual-help">
    <p>${legend}</p>
    ${placeValue ? `<ol class="place-steps">
      ${subtract ? '<li>Überspringe alle Streifen und Kästchen mit einem Strich.</li>' : ''}
      <li>${countStrips}</li>
      ${hasOnes ? `<li>${countOnes}</li>` : ''}
    </ol>` : ''}
    <div role="img" aria-label="${esc(description)}">
      <div class="visual-groups">
        ${group('Zuerst', task.a, subtract ? task.b : 0)}
        ${subtract ? '' : `<span class="visual-plus" aria-hidden="true">+</span>${group('Dazu', task.b)}`}
      </div>
    </div>
    <p>${placeValue ? 'Die letzte Zahl ist deine Antwort.' : subtract ? 'Lass das Durchgestrichene weg. Zähle, was übrig bleibt.' : 'Zähle beide Gruppen zusammen.'}</p>
  </div>`;
}

function taskFeedback(round, ui) {
  if (round.solved) return '<div class="feedback success" role="status" tabindex="-1">✦ Richtig, gut gemacht! Du hast die Aufgabe gelöst.</div>';
  if (ui.feedback === 'wrong') return '<div id="answer-feedback" class="feedback support" role="status" tabindex="-1">Das war noch nicht ganz richtig. Du kannst es noch einmal versuchen oder dir Hilfe holen.</div>';
  return '';
}

function readingLesson(profile, round, ui) {
  const task = taskFor(profile.grade, round.index, 'reading');
  const size = roundSizeFor('reading');
  const textNumber = taskNumberInRound(round.index, size);
  const roundNumber = Math.floor(round.index / size) + 1;
  const totalRounds = content.readingTasks[profile.grade].length / size;
  const selection = round.solved ? round.answer : ui.drafts.reading[profile.id];
  const choices = task.choices.map((choice, index) => `<label class="reading-choice">
    <input type="radio" name="answer" value="${index}" required ${String(index) === selection ? 'checked' : ''}
      ${round.solved ? 'disabled' : ''} ${ui.feedback === 'wrong' ? 'aria-describedby="answer-feedback"' : ''}>
    <span>${esc(choice)}</span>
  </label>`).join('');

  return `<section class="learning-wrap reading-wrap">
    <div class="learning-top">
      ${button('← Zum Start', 'home', 'link-button')}
      <span class="lesson-tag">DEUTSCH · LESEN</span>
      ${button('Pause machen', 'pause', 'pause-button')}
    </div>
    <article class="task-card reading-card" aria-labelledby="reading-title">
      <div class="task-meta"><span>Text ${textNumber} von ${size}</span><span>Runde ${roundNumber} von ${totalRounds}</span></div>
      <h1 id="reading-title" tabindex="-1">${esc(task.title)}</h1>
      <div class="reading-passage">${task.paragraphs.map(paragraph => `<p>${esc(paragraph)}</p>`).join('')}</div>
      <form id="answer-form" autocomplete="off">
        <fieldset class="reading-question">
          <legend>${esc(task.question)}</legend>
          ${button(ui.helpOpen ? 'Tipp schließen' : 'Tipp anzeigen', 'toggle-help', 'button secondary', `aria-expanded="${ui.helpOpen}" aria-controls="hint"`)}
          ${ui.helpOpen ? `<div id="hint" class="hint reading-hint" role="status"><p>${esc(task.hint)}</p></div>` : '<div id="hint" hidden></div>'}
          <div class="reading-choices">${choices}</div>
        </fieldset>
        <button class="button primary" type="submit" ${round.solved ? 'disabled' : ''}>Prüfen →</button>
      </form>
      ${taskFeedback(round, ui)}
      ${round.solved ? button(textNumber === size ? 'Leserunde abschließen →' : 'Nächster Text →', 'next', 'button primary next-button') : ''}
    </article>
  </section>`;
}

function learn(state, ui) {
 const p=currentProfile(state); if (!p) return setup();
 const reading = ui.subject === 'reading';
 if (!taskFor(p.grade, 0, ui.subject)) return `<section class="narrow center-state"><h1>Noch keine Runde</h1><p class="lead">Für die ${esc(p.grade)}. Schulstufe gibt es in Alpha 0.1 noch keine Aufgabenrunde. Das Profil bleibt erhalten und kann auf der Startseite gelöscht werden.</p>${button('Zum Start','home','button primary')}</section>`;
 const round=roundFor(state,p,ui.subject);
 if (round.complete) {
   const hasMore = Boolean(taskFor(p.grade, round.index + 1, ui.subject));
   const nextSummary = reading ? 'In der nächsten Leserunde warten drei neue Geschichten.' : 'In der nächsten Runde warten neue Aufgaben auf dich.';
   const totalTasks = reading ? content.readingTasks[p.grade].length : content.tasks[p.grade].length;
   const totalRounds = totalTasks / roundSizeFor(ui.subject);
   const summary = hasMore ? nextSummary : `Du hast alle ${totalRounds} ${reading ? 'Leserunden' : 'Runden'} bearbeitet.`;
   return `<section class="narrow center-state">
     <div class="pause-art" aria-hidden="true">✦</div>
     <h1>${reading ? 'Deine Leserunde ist geschafft.' : 'Deine Runde ist geschafft.'}</h1>
     <p class="lead">${summary}</p>
     <div class="actions centered">
       ${button('Zum Start', 'home', 'button secondary')}
       ${button(hasMore ? 'Neue Runde' : 'Noch einmal üben', 'new-round', 'button primary')}
     </div>
   </section>`;
 }
 if (reading) return readingLesson(p, round, ui);
 const task=taskFor(p.grade,round.index), interest=content.interests.find(i=>i.id===p.interest);
 const taskNumber = taskNumberInRound(round.index);
 const feedback = taskFeedback(round, ui);
 return `<section class="learning-wrap"><div class="learning-top">${button('← Zum Start','home','link-button')}<span class="lesson-tag">MATHEMATIK · ALPHA 0.1</span>${button('Pause machen','pause','pause-button')}</div><div class="learning-grid"><div><div class="task-intro"><span class="eyebrow">DEINE AUFGABE ${icon('✦')}</span><h1>Probieren wir es zusammen.</h1><p class="lead">Lies in Ruhe. Du hast alle Zeit, die du brauchst.</p></div><h1 class="mobile-task-heading" id="task-heading">Deine Aufgabe</h1><article class="task-card"><div class="task-meta"><span>Aufgabe ${taskNumber} von ${content.roundSize}</span><span>${interest ? esc(interest.label) : 'Mathematik'}</span></div><p class="story">${esc(instructionFor(task, interest, round.index))}</p><div id="task-equation" class="equation" aria-label="${task.a} ${task.op === '+' ? 'plus' : 'minus'} ${task.b} gleich Fragezeichen">${task.a} <span>${task.op}</span> ${task.b} <span>=</span> <span class="question-mark">?</span></div>${button('Zum Tipp ↓','go-to-help','button secondary mobile-help-link', 'aria-controls="companion"')}${button('Zeig es mir','toggle-visual','button secondary visual-toggle',`aria-expanded="${ui.visualOpen}" aria-controls="visual-help"`)}${ui.visualOpen ? visualGroups(task,Number(p.grade)) : '<div id="visual-help" hidden></div>'}<form id="answer-form" autocomplete="off"><label for="answer">Deine Antwort</label><div class="answer-row"><input id="answer" name="answer" type="text" inputmode="numeric" autocomplete="off" autocorrect="off" autocapitalize="off" spellcheck="false" aria-describedby="task-equation${ui.feedback === 'wrong' ? ' answer-feedback' : ''}" required value="${esc(round.solved ? round.answer : (ui.drafts.math[p.id] ?? ''))}" ${round.solved?'disabled':''}><button class="button primary" type="submit" ${round.solved?'disabled':''}>Prüfen →</button></div></form>${feedback}${round.solved ? button(taskNumber === content.roundSize ? 'Runde abschließen →' : 'Nächste Aufgabe →','next','button primary next-button') : ''}</article></div><aside class="companion" id="companion" tabindex="-1"><div class="mini-mascot" aria-hidden="true">●‿●</div><span class="eyebrow">DEIN LERNBEGLEITER</span><h2>Ich bin für dich da.</h2><p>Du kannst dir einen Tipp ansehen.</p>${button('Wie fange ich an?','toggle-help','help-choice',`aria-expanded="${ui.helpOpen}" aria-controls="hint"`)}${ui.helpOpen ? `<div id="hint" class="hint" role="status"><strong>Mein Tipp für dich</strong><p>${esc(task.hint)}</p></div>` : '<div id="hint" hidden></div>'}</aside></div></section>`;
}
function pause() {return `<section class="narrow center-state"><div class="pause-art" aria-hidden="true">☁ <span>✦</span></div><span class="eyebrow">ZEIT FÜR DICH</span><h1>Eine Pause tut gut.</h1><p class="lead">Du kannst durchatmen und zurückkommen, wann du möchtest. Deine Aufgabe wartet auf dich.</p><div class="actions centered">${button('Zur Aufgabe zurück','resume','button primary')}${button('Zum Start','home','button secondary')}</div></section>`;}
function helpReport(profile, usage) {
  const tasks = [...(content.tasks[profile.grade] ?? []), ...(content.readingTasks[profile.grade] ?? [])]
    .filter(task => usage[task.id]);
  const summary = (kind, label) => {
    const openings = tasks.map(task => usage[task.id][kind]).filter(Boolean);
    const followed = openings.filter(opening => opening.attemptAfter).length;
    return `<li><strong>${label}</strong> · ${openings.length} geöffnet · ${followed} mit Antwortversuch danach</li>`;
  };
  const status = opening => {
    if (!opening) return 'Keine Nutzung erfasst';
    return opening.attemptAfter ? 'Hilfe geöffnet, danach geantwortet' : 'Hilfe geöffnet, danach noch keine Antwort';
  };
  const rows = tasks.map(task => {
    const help = usage[task.id];
    return `<tr>
      <th scope="row" class="${task.title ? 'reading-help-task' : 'math-help-task'}">${task.title ? `Deutsch · ${esc(task.title)}` : `${task.a} ${task.op} ${task.b}`}</th>
      <td>${status(help.visual)}</td>
      <td>${status(help.tip)}</td>
    </tr>`;
  }).join('');

  return `<section class="help-report">
    <h2>Bildhilfe und Tipp</h2>
    <p>Auch eine falsche Antwort zählt. Die Übersicht zeigt, ob das Kind nach der Hilfe weitergemacht hat, nicht ob die Antwort richtig war.</p>
    <ul class="help-totals">${summary('visual', 'Bildhilfe')}${summary('tip', 'Tipp')}</ul>
    ${rows ? `<table class="help-activity">
      <caption>Hilfe pro Aufgabe</caption>
      <thead><tr><th scope="col">Aufgabe</th><th scope="col">Bildhilfe</th><th scope="col">Tipp</th></tr></thead>
      <tbody>${rows}</tbody>
    </table>` : ''}
  </section>`;
}
function grownups(state, ui) {
  const profile = currentProfile(state);
  const attempts = state.attempts.filter(attempt => attempt.profileId === profile?.id);
  const stats = [
    [attempts.length, 'Antworten ausprobiert'],
    [attempts.filter(attempt => attempt.correct).length, 'Richtige Antworten'],
    [attempts.filter(attempt => attempt.hint).length, 'Antworten nach Hilfe'],
    [attempts.filter(attempt => attempt.reversedDigits).length, 'Vertauschte Ziffern']
  ];
  const interest = content.interests.find(item => item.id === profile?.interest);

  return `<section class="narrow wide">
    <span class="eyebrow">FÜR BEGLEITPERSONEN</span>
    <h1>Einblick in den Lernweg.</h1>
    <p class="lead">Hier stehen beobachtete Aktivitäten im ausgewählten Profil.</p>
    ${profile ? `<div class="report-heading">
      <div>
        <span class="eyebrow">AUSGEWÄHLTES PROFIL</span>
        <h2>${esc(profile.name)}</h2>
        <p>${esc(profile.grade)}. Schulstufe${interest ? ` · ${esc(interest.label)}` : ''}</p>
      </div>
      ${button('Profil wechseln', 'home', 'button secondary')}
    </div>
    <div class="stats">${stats.map(([count, label]) => `<article><strong>${count}</strong><span>${label}</span></article>`).join('')}</div>
    <p class="report-note">Die Antwortzahlen umfassen Mathematik und Deutsch. Beispiel für vertauschte Ziffern in Mathematik: Eingabe 25, Lösung 52.</p>
    ${helpReport(profile, state.helpUsage[profile.id] ?? {})}
    ${renderWorkshopReport(ui.workshopReport)}
    ${renderLanguageReport(ui.languageReport)}
    <p class="report-note">Die getrennte Erfassung der Hilfen und der vertauschten Ziffern beginnt mit dieser Version.</p>`
    : `<div class="panel empty">
      <h2>Noch kein Profil ausgewählt</h2>
      <p>Erstelle zuerst ein Lernprofil, um die Übersicht zu sehen.</p>
      ${button('Profil erstellen', 'setup', 'button primary')}
    </div>`}
    <div class="privacy">
      <h2>Ein bewusster Umgang mit Daten</h2>
      <p>Die Angaben dieses Prototyps werden lokal im Browser gespeichert. Sie können über die Browserdaten gelöscht werden.</p>
    </div>
  </section>`;
}
function about(){return `<section class="narrow"><div class="back">${button('← Zurück','home','link-button')}</div><span class="eyebrow">ÜBER DIESEN PROTOTYP</span><h1>Ein erster Einblick.</h1><p class="lead">Dieser klickbare Entwurf macht die Idee eines ruhigen, individuellen Lernraums erlebbar.</p><div class="panel prose"><h2>So geht’s</h2><p>Wähle eine Schulstufe und auf Wunsch eine Themenwelt. Danach kannst du eine Beispielaufgabe lösen, einen Tipp ansehen oder eine Pause einlegen.</p><h2>Was hier noch erprobt wird</h2><p>${esc(workshopText.scope)}</p><p>Der Prototyp dient der gemeinsamen Beurteilung des Bedienkonzepts und ist kein fertiges Lernprodukt.</p>${button('Profil erstellen','setup','button primary')}</div></section>`;}
export function render(root, state, ui) {
  const pages = {
    'confirm-delete': () => confirmDelete(state, ui),
    setup,
    learn: () => learn(state, ui),
    pause,
    grownups: () => grownups(state, ui),
    about,
    workshop: () => renderNumberWorkshop(ui.workshop, ui.workshopHints),
    'language-subject': renderLanguageSubject,
    language: () => renderLanguageWorkshop(ui.language, ui.languageFeedback)
  };
  const page = Object.hasOwn(pages, ui.page) ? pages[ui.page] : () => home(state);
  root.innerHTML = shell(page(), state, ui.page);
}
