import assert from 'node:assert/strict';
import { after, before, test } from 'node:test';
import { chromium } from 'playwright';
import {
  assertNoHorizontalOverflow,
  assertText,
  auditAccessibility,
  byAction,
  createProfile,
  isolatedPage,
  serveApp,
} from './browser.support.mjs';

let application;
let browser;

before(async () => {
  application = await serveApp();
  browser = await chromium.launch();
});

after(async () => {
  await browser?.close();
  await application?.close();
});

const start = (page) => page.getByRole('button', { name: 'Start', exact: true }).click();
const languageAction = (page, action) => byAction(page, `language-${action}`);
const numberAction = (page, action) => byAction(page, `workshop-${action}`);
const languageMode = (page) => page.locator('#language-mode');
const languageTask = (page) => page.locator('#language-task');
const feedback = (page) => page.locator('#language-feedback');
const chosenTiles = (page) => page.locator('#language-answer > li > span');
const competencyRow = (section, id) => section.locator(`[data-competency="${id}"]`);
const tileWith = (page, label) =>
  languageAction(page, 'tile').filter({
    hasText: new RegExp(`^\\s*${RegExp.escape(label)}\\s*$`, 'u'),
  });

async function openLanguage(page, profile, grade) {
  await page.getByRole('button', { name: 'Deutsch · Sprachwerkstatt', exact: true }).click();
  if (profile) await createProfile(page, profile, grade);
  await page.getByRole('heading', { name: 'Sprachwerkstatt', exact: true }).waitFor();
}

async function placeTiles(page, labels, key = 'Enter') {
  for (const label of labels) {
    await tileWith(page, label).press(key);
  }
}

async function assertChosenTiles(page, labels) {
  assert.deepEqual(
    (await chosenTiles(page).allTextContents()).map((value) => value.trim()),
    labels,
  );
}

async function checkLanguage(page) {
  await page
    .locator('#language-workshop')
    .getByRole('button', { name: 'Prüfen', exact: true })
    .press('Enter');
}

async function report(page) {
  await page.getByRole('button', { name: 'Für Begleitpersonen', exact: true }).click();
  const section = page.locator('#language-report');
  await section.waitFor();
  return section;
}

test('opens Deutsch, explores letters by keyboard and undoes a move without scoring', async (test) => {
  const { page } = await isolatedPage(test, browser, application.origin, {
    viewport: { width: 320, height: 650 },
    colorScheme: 'light',
    reducedMotion: 'reduce',
  });
  await openLanguage(page, 'Morgenamsel', '1');
  assert.equal(await languageMode(page).inputValue(), 'exploration');
  assert.equal(await page.locator('html').getAttribute('lang'), 'de-AT');
  await languageTask(page).selectOption('letters-rose');
  await placeTiles(page, ['R', 's'], 'Space');
  await assertChosenTiles(page, ['R', 's']);
  await languageAction(page, 'undo').press('Enter');
  await assertChosenTiles(page, ['R']);
  assert.ok(
    await languageAction(page, 'undo').evaluate((element) => element === document.activeElement),
    'Focus must stay on the operated keyboard control',
  );
  assert.equal(await page.getByRole('button', { name: 'Prüfen', exact: true }).count(), 0);
  await assertNoHorizontalOverflow(page);
  await auditAccessibility(page);
  const section = await report(page);
  const row = competencyRow(section, 'language.grapheme.recognition');
  await assertText(row, /In der Werkstatt ausprobiert/);
  assert.doesNotMatch(await row.innerText(), /[1-9]\d*\s+(?:Versuch|Antwort|Beobachtung)/);
});

test('uses guided help, pauses an open task and solves letter and syllable activities', async (test) => {
  const { page } = await isolatedPage(test, browser, application.origin, {
    viewport: { width: 768, height: 900 },
    colorScheme: 'dark',
    reducedMotion: 'reduce',
  });
  await openLanguage(page, 'Abendsegler', '1');
  await languageMode(page).selectOption('guided');
  await languageTask(page).selectOption('letters-rose');
  const hint = languageAction(page, 'hint');
  await hint.press('Enter');
  assert.equal(await hint.getAttribute('aria-expanded'), 'true');
  await languageAction(page, 'example').press('Space');
  await assertNoHorizontalOverflow(page);
  await auditAccessibility(page);
  await placeTiles(page, ['R', 'o']);
  await checkLanguage(page);
  await assertText(feedback(page), /Bausteine|vollständig/);
  await languageAction(page, 'pause').press('Enter');
  await languageAction(page, 'resume').press('Enter');
  await assertChosenTiles(page, ['R', 'o']);
  await placeTiles(page, ['s', 'e']);
  await checkLanguage(page);
  await assertText(feedback(page), 'Das passt!');
  await languageMode(page).selectOption('practice');
  await languageTask(page).selectOption('syllables-flower');
  await page.locator('#language-readable').check();
  assert.ok(await page.locator('#language-readable').isChecked());
  await placeTiles(page, ['Blu', 'me']);
  await checkLanguage(page);
  await assertText(feedback(page), 'Das passt!');
  await assertNoHorizontalOverflow(page);
  const section = await report(page);
  const letters = competencyRow(section, 'language.grapheme.recognition');
  await assertText(letters, /1 Versuche?/);
  await assertText(letters, /Verwendete Lernhilfen: Tipp, Beispiel/);
  await assertText(letters, /Unterbrechungen bei offenen Aufgaben: 1/);
  const syllables = competencyRow(section, 'language.syllable.segmentation');
  await assertText(syllables, /1 selbstständig und 0 mit Lernhilfe/);
  assert.doesNotMatch(await syllables.innerText(), /Verwendete Lernhilfen/);
});

test('reopens Deutsch and a saved partial answer after the HTTP server stops', async (test) => {
  const server = await serveApp();
  try {
    const { context, page } = await isolatedPage(test, browser, server.origin);
    await openLanguage(page, 'Gartenhase', '1');
    await languageMode(page).selectOption('practice');
    await languageTask(page).selectOption('letters-rose');
    await placeTiles(page, ['R', 'o']);
    await page.waitForFunction(() => Boolean(navigator.serviceWorker.controller));
    await server.close();
    await context.setOffline(true);
    await page.reload();
    await openLanguage(page);
    assert.equal(await languageMode(page).inputValue(), 'practice');
    assert.equal(await languageTask(page).inputValue(), 'letters-rose');
    await assertChosenTiles(page, ['R', 'o']);
    await placeTiles(page, ['s', 'e']);
    await checkLanguage(page);
    await assertText(feedback(page), 'Das passt!');
    await page.reload();
    await openLanguage(page);
    await assertText(feedback(page), 'Das passt!');
  } finally {
    await server.close();
  }
});

test('accepts both reviewed sentence orders and rejects an invalid word order', async (test) => {
  const { page } = await isolatedPage(test, browser, application.origin);
  await openLanguage(page, 'Silberlerche', '2');
  await languageMode(page).selectOption('assessment');
  await languageTask(page).selectOption('sentences-actions');
  await placeTiles(page, ['und', 'Mia', 'malt', 'Amir', 'liest', '.']);
  await checkLanguage(page);
  await assertText(feedback(page), /noch|Tipp|Reihenfolge/i);
  await languageAction(page, 'reset').press('Enter');
  await placeTiles(page, ['Mia', 'liest', 'und', 'Amir', 'malt', '.']);
  await checkLanguage(page);
  await assertText(feedback(page), 'Das passt!');
  await languageAction(page, 'retry').press('Enter');
  await placeTiles(page, ['Amir', 'malt', 'und', 'Mia', 'liest', '.']);
  await checkLanguage(page);
  await assertText(feedback(page), 'Das passt!');
});

test('keeps color and quantity in the required order for a two-step instruction', async (test) => {
  const { page } = await isolatedPage(test, browser, application.origin);
  await openLanguage(page, 'Kieselhasel', '2');
  await languageMode(page).selectOption('practice');
  await languageTask(page).selectOption('instruction-colors');
  const blue = 'Drei blaue Würfel in die Schachtel legen';
  const yellow = 'Zwei gelbe Würfel in dieselbe Schachtel legen';
  await placeTiles(page, [yellow, blue]);
  await checkLanguage(page);
  await assertText(feedback(page), /noch|Tipp|Reihenfolge/i);
  await languageAction(page, 'undo').press('Enter');
  await assertChosenTiles(page, [yellow]);
  await placeTiles(page, [blue]);
  await page
    .getByRole('button', { name: `${blue} nach vorne verschieben`, exact: true })
    .press('Enter');
  await assertChosenTiles(page, [blue, yellow]);
  await assertText(
    page.getByText('Du kannst die Reihenfolge jetzt prüfen.'),
    'Du kannst die Reihenfolge jetzt prüfen.',
  );
  await checkLanguage(page);
  await assertText(feedback(page), 'Das passt!');
});

test('opens a language foundation from mathematics and returns to the original exercise', async (test) => {
  const { page } = await isolatedPage(test, browser, application.origin);
  await openLanguage(page, 'Murmelfuchs', '1');
  await languageMode(page).selectOption('practice');
  await languageTask(page).selectOption('letters-rose');
  await placeTiles(page, ['R', 'o']);
  await start(page);
  await page.getByRole('button', { name: 'Zahlenwerkstatt', exact: true }).click();
  await page.locator('#workshop-mode').selectOption('practice');
  const mathAnswer = page.locator('#workshop-answer');
  const submitMath = async (value) => {
    await mathAnswer.fill(value);
    await mathAnswer.press('Enter');
  };
  await submitMath('13');
  await numberAction(page, 'next').press('Enter');
  const mathQuestion = page.locator('#workshop-question');
  await assertText(mathQuestion, /ganze Zahl ist 17/);
  await numberAction(page, 'language-foundation').press('Enter');
  await page.getByRole('heading', { name: 'Sprachwerkstatt', exact: true }).waitFor();
  assert.equal(await languageTask(page).inputValue(), 'instruction-marbles');
  await placeTiles(page, [
    '17 Murmeln bereitlegen',
    '7 Murmeln wegnehmen',
    'Übrige Murmeln zählen',
  ]);
  await assertText(
    page.getByText('Du kannst die Reihenfolge jetzt prüfen.'),
    'Du kannst die Reihenfolge jetzt prüfen.',
  );
  await checkLanguage(page);
  await assertText(feedback(page), 'Das passt!');
  await languageAction(page, 'revisit').press('Enter');
  assert.equal(await page.locator('#workshop-mode').inputValue(), 'practice');
  assert.equal(await page.locator('#workshop-range').inputValue(), '20');
  await assertText(mathQuestion, /ganze Zahl ist 17/);
  await submitMath('10');
  await assertText(page.locator('#workshop-feedback'), 'Das passt!');
  const languageReport = await report(page);
  const mathReport = page.locator('#workshop-report');
  await assertText(mathReport.locator('[data-competency="quantity"]'), /1 Versuche?/);
  await assertText(mathReport.locator('[data-competency="decomposition"]'), /1 Versuche?/);
  await assertText(competencyRow(languageReport, 'language.instruction.sequencing'), /1 Versuche?/);
  await start(page);
  await openLanguage(page);
  assert.equal(await languageTask(page).inputValue(), 'letters-rose');
  await assertChosenTiles(page, ['R', 'o']);
});

test('keeps German answers and observations private to the selected local profile', async (test) => {
  const { page } = await isolatedPage(test, browser, application.origin);
  await openLanguage(page, 'Buchenfalter', '1');
  await languageMode(page).selectOption('practice');
  await languageTask(page).selectOption('letters-rose');
  await placeTiles(page, ['R', 'o', 's', 'e']);
  await checkLanguage(page);
  await assertText(feedback(page), 'Das passt!');
  const firstProfileReport = await (await report(page)).innerText();
  assert.match(firstProfileReport, /1\s+(?:Versuch|Antwort|Beobachtung)/);

  await start(page);
  await page.getByRole('button', { name: /Noch jemanden hinzufügen/ }).click();
  await createProfile(page, 'Wasserfloh', '4');
  await start(page);
  await openLanguage(page);
  assert.equal(await languageMode(page).inputValue(), 'exploration');
  assert.equal(await page.locator('#language-grade').inputValue(), '4');
  await page.locator('#language-grade').selectOption('1');
  await languageTask(page).selectOption('letters-rose');
  await assertChosenTiles(page, []);
  const secondProfileReport = await (await report(page)).innerText();
  assert.doesNotMatch(secondProfileReport, /[1-9]\d*\s+(?:Versuch|Antwort|Beobachtung)/);

  await start(page);
  await page.getByRole('button', { name: /Buchenfalter.*Schulstufe/ }).click();
  await page.reload();
  await openLanguage(page);
  await assertText(feedback(page), 'Das passt!');
  await assertText(await report(page), firstProfileReport.trim());
  await start(page);
  const removedProfile = await page
    .getByRole('button', { name: /Buchenfalter.*Schulstufe/ })
    .getAttribute('data-id');
  assert.ok(removedProfile);
  await page.getByRole('button', { name: 'Profil Buchenfalter löschen' }).click();
  await page.getByRole('button', { name: 'Profil endgültig löschen' }).click();
  const deleted = await page.evaluate((id) => {
    const stored = JSON.parse(localStorage.getItem('learning-prototype-v1'));
    return (
      !stored.profiles.some((profile) => profile.id === id) &&
      !Object.hasOwn(stored.languageWorkshops, id)
    );
  }, removedProfile);
  assert.ok(deleted, 'The removed profile and its German workshop must both be cleared');
  await page.getByRole('button', { name: /Wasserfloh.*Schulstufe/ }).click();
  await openLanguage(page);
  await assertChosenTiles(page, []);
});

test('honors scoped Austrian vocabulary and spelling variants with the original graphemes', async (test) => {
  const { page } = await isolatedPage(test, browser, application.origin);
  await openLanguage(page, 'Jännerhase', '3');
  await languageMode(page).selectOption('assessment');
  await languageTask(page).selectOption('words-january');
  for (const month of ['Jänner', 'Januar']) {
    await placeTiles(page, [month]);
    await checkLanguage(page);
    await assertText(feedback(page), 'Das passt!');
    await languageAction(page, 'retry').press('Enter');
  }
  await languageTask(page).selectOption('spelling-street');
  await placeTiles(page, ['ss']);
  await checkLanguage(page);
  await assertText(feedback(page), /noch|Tipp|Reihenfolge/i);
  await languageAction(page, 'undo').press('Enter');
  await placeTiles(page, ['ß']);
  await checkLanguage(page);
  await assertText(feedback(page), 'Das passt!');
  await page.locator('#language-grade').selectOption('4');
  await languageTask(page).selectOption('spelling-effort');
  for (const spelling of ['aufwändig', 'aufwendig']) {
    await placeTiles(page, [spelling]);
    await checkLanguage(page);
    await assertText(feedback(page), 'Das passt!');
    await languageAction(page, 'retry').press('Enter');
  }
});
