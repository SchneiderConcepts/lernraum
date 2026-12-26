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

test('preserves the legacy mathematics path, pause and reload', async (test) => {
  const { page } = await isolatedPage(test, browser, application.origin, {
    viewport: { width: 320, height: 640 },
  });
  await page.getByRole('button', { name: 'Mathe starten' }).click();
  await createProfile(page, 'Mondfuchs');

  const mathAnswer = page.getByRole('textbox', { name: 'Deine Antwort' });
  await assertText(page.locator('#task-equation'), /4\s*\+\s*3\s*=\s*\?/);
  await byAction(page, 'toggle-visual').press('Enter');
  assert.equal(await byAction(page, 'toggle-visual').getAttribute('aria-expanded'), 'true');
  await mathAnswer.fill('8');
  await byAction(page, 'pause').press('Enter');
  await byAction(page, 'resume').press('Enter');
  assert.equal(await mathAnswer.inputValue(), '8');
  await mathAnswer.press('Enter');
  await assertText(
    page.getByRole('status').filter({ hasText: /noch nicht ganz richtig/ }),
    /noch nicht ganz richtig/,
  );
  await mathAnswer.fill('7');
  await mathAnswer.press('Enter');
  await assertText(page.getByRole('status').filter({ hasText: /Richtig/ }), /Richtig/);
  await assertNoHorizontalOverflow(page);

  await page.reload();
  await page.getByRole('button', { name: 'Weiterlernen' }).click();
  assert.equal(await mathAnswer.inputValue(), '7');
  assert.ok(await mathAnswer.isDisabled());
});

async function openWorkshop(page, profile, grade) {
  await page.getByRole('button', { name: 'Zahlenwerkstatt', exact: true }).click();
  if (profile) await createProfile(page, profile, grade);
  await page.getByRole('heading', { name: 'Zahlenwerkstatt', exact: true }).waitFor();
}

const workshopAction = (page, action) => byAction(page, `workshop-${action}`);
const levelAction = (page, action, level) =>
  page.locator(`button[data-action="workshop-${action}"][data-level="${level}"]`);
const selectWorkshopOption = (page, setting, value) =>
  page.locator(`#workshop-${setting}`).selectOption(value);
const formatNumber = new Intl.NumberFormat('de-AT');
const assertTotal = (page, value) =>
  assertText(page.locator('#workshop-total'), formatNumber.format(value));

async function addOnes(page, count) {
  const add = workshopAction(page, 'add');
  for (let index = 0; index < count; index += 1) {
    await add.press('Enter');
  }
}

async function assertFocus(locator) {
  assert.ok(
    await locator.evaluate((element) => element === document.activeElement),
    'Focus must stay on the operated keyboard control',
  );
}

test('adds, exchanges and reverses units with keyboard alternatives and linked representations', async (test) => {
  const { page } = await isolatedPage(test, browser, application.origin, {
    viewport: { width: 320, height: 640 },
    reducedMotion: 'reduce',
  });
  await openWorkshop(page, 'Himmelsfuchs', '4');
  assert.equal(await page.locator('#workshop-range').inputValue(), '1000');
  await selectWorkshopOption(page, 'range', '100');
  await selectWorkshopOption(page, 'bundling', 'manual');
  await assertTotal(page, 0);
  assert.ok(await workshopAction(page, 'remove').isDisabled());
  await addOnes(page, 9);
  await assertFocus(workshopAction(page, 'add'));
  await assertTotal(page, 9);
  assert.ok(await levelAction(page, 'bundle', 0).isDisabled());
  await addOnes(page, 1);
  await assertTotal(page, 10);
  await levelAction(page, 'bundle', 0).press('Space');
  await assertTotal(page, 10);
  assert.ok(await levelAction(page, 'unbundle', 1).isEnabled());

  await selectWorkshopOption(page, 'representation', 'place-table');
  await page.getByRole('table').waitFor();
  const placeTable = page.locator('#workshop-place-table');
  const tensRow = placeTable
    .getByRole('row')
    .filter({ has: page.getByRole('rowheader', { name: 'Zehner', exact: true }) });
  assert.deepEqual(await tensRow.getByRole('cell').allTextContents(), ['1', '10']);
  await selectWorkshopOption(page, 'representation', 'field');
  await page.locator('#workshop-field').waitFor();
  assert.equal(await page.locator('#workshop-field .occupied').count(), 10);
  await assertTotal(page, 10);
  await selectWorkshopOption(page, 'representation', 'number-line');
  await page.locator('#workshop-line').waitFor();
  assert.equal(await page.locator('#workshop-line progress').getAttribute('value'), '10');
  await assertTotal(page, 10);
  await selectWorkshopOption(page, 'representation', 'symbolic');
  await assertText(page.locator('#workshop-symbolic'), '10 = 10');
  await addOnes(page, 1);
  await assertText(page.locator('#workshop-symbolic'), '11 = 10 + 1');
  await workshopAction(page, 'undo').press('Enter');
  await assertText(page.locator('#workshop-symbolic'), '10 = 10');
  await assertTotal(page, 10);
  await selectWorkshopOption(page, 'representation', 'boxes');
  await levelAction(page, 'unbundle', 1).press('Enter');
  await assertTotal(page, 10);
  assert.ok(await levelAction(page, 'bundle', 0).isEnabled());
  await workshopAction(page, 'remove').press('Enter');
  await assertTotal(page, 9);
  await workshopAction(page, 'undo').press('Enter');
  await assertTotal(page, 10);
  await workshopAction(page, 'undo').press('Enter');
  assert.ok(await levelAction(page, 'unbundle', 1).isEnabled());
  await assertNoHorizontalOverflow(page);
  await auditAccessibility(page);
});

test('forms and unpacks a hundred and conserves its value across undo', async (test) => {
  const { page } = await isolatedPage(test, browser, application.origin);
  await openWorkshop(page, 'Silbermond', '3');
  await selectWorkshopOption(page, 'range', '100');
  await selectWorkshopOption(page, 'bundling', 'automatic');
  await addOnes(page, 99);
  await assertTotal(page, 99);
  await assertText(page.locator('[data-count="1"]'), '9');
  await assertText(page.locator('[data-count="0"]'), '9');
  await selectWorkshopOption(page, 'bundling', 'manual');
  await addOnes(page, 1);
  await assertTotal(page, 100);
  await levelAction(page, 'bundle', 0).press('Enter');
  await levelAction(page, 'bundle', 1).press('Enter');
  await assertTotal(page, 100);
  assert.ok(await levelAction(page, 'unbundle', 2).isEnabled());
  assert.ok(await workshopAction(page, 'add').isDisabled());
  await levelAction(page, 'unbundle', 2).press('Enter');
  await assertTotal(page, 100);
  assert.ok(await levelAction(page, 'bundle', 1).isEnabled());
  await workshopAction(page, 'undo').press('Enter');
  await assertTotal(page, 100);
  assert.ok(await levelAction(page, 'unbundle', 2).isEnabled());
});

test('reopens the workshop and persists changes with Chromium offline and the server stopped', async (test) => {
  const server = await serveApp();
  try {
    const { context, page } = await isolatedPage(test, browser, server.origin);
    await openWorkshop(page, 'Wolkenwal', '1');
    await addOnes(page, 2);
    await page.waitForFunction(() => Boolean(navigator.serviceWorker.controller));
    await server.close();
    await context.setOffline(true);
    await page.reload();
    await openWorkshop(page);
    await assertTotal(page, 2);
    await addOnes(page, 1);
    await assertTotal(page, 3);
    await page.reload();
    await openWorkshop(page);
    await assertTotal(page, 3);
  } finally {
    await server.close();
  }
});

test('restores separate workshop states and removes a deleted profile', async (test) => {
  const { page } = await isolatedPage(test, browser, application.origin);
  const start = () => page.getByRole('button', { name: 'Start', exact: true }).click();
  await openWorkshop(page, 'Sternschnuppe', '1');
  await addOnes(page, 2);
  await start();
  await page.getByRole('button', { name: /Noch jemanden hinzufügen/ }).click();
  await createProfile(page, 'Schneefalke', '4');
  await start();
  await openWorkshop(page);
  await assertTotal(page, 0);
  await addOnes(page, 4);
  await start();
  await page.getByRole('button', { name: /Sternschnuppe.*Schulstufe/ }).click();
  await page.reload();
  await openWorkshop(page);
  await assertTotal(page, 2);
  await start();
  await page.getByRole('button', { name: 'Profil Sternschnuppe löschen' }).click();
  await page.getByRole('button', { name: 'Profil endgültig löschen' }).click();
  await page.getByRole('button', { name: /Schneefalke.*Schulstufe/ }).click();
  await openWorkshop(page);
  await assertTotal(page, 4);
  await start();
  assert.equal(await page.getByRole('button', { name: /Sternschnuppe.*Schulstufe/ }).count(), 0);
});

test('supports reduced motion and labelled mode controls in the dark theme', async (test) => {
  const { page } = await isolatedPage(test, browser, application.origin, {
    viewport: { width: 768, height: 900 },
    colorScheme: 'dark',
    reducedMotion: 'reduce',
  });
  await page.getByRole('button', { name: 'Zahlenwerkstatt', exact: true }).click();
  await byAction(page, 'toggle-theme').click();
  await byAction(page, 'toggle-theme').click();
  await createProfile(page, 'Abendstern', '2');
  await page.getByRole('heading', { name: 'Zahlenwerkstatt', exact: true }).waitFor();
  assert.equal(await page.locator('html').getAttribute('data-theme'), 'dark');
  assert.equal(await page.locator('#workshop-range').inputValue(), '100');
  await selectWorkshopOption(page, 'range', '20');
  await selectWorkshopOption(page, 'mode', 'guided');
  await page.locator('#workshop-answer').waitFor();
  const blankButtons = await page
    .locator('#number-workshop')
    .getByRole('button', { name: '', exact: true })
    .count();
  assert.equal(blankButtons, 0, 'Workshop buttons must have accessible names');
  await assertNoHorizontalOverflow(page);
  await auditAccessibility(page);
});

test('separates exploration, guided help, practice and assessment observations', async (test) => {
  const { page } = await isolatedPage(test, browser, application.origin);
  await openWorkshop(page, 'Regenbogen', '1');
  await addOnes(page, 3);
  assert.equal(await page.locator('#workshop-answer').count(), 0);
  const report = async () => {
    await page.getByRole('button', { name: 'Für Begleitpersonen', exact: true }).click();
    const section = page.locator('#workshop-report');
    await section
      .getByRole('heading', { name: 'Lernbeobachtungen in der Zahlenwerkstatt' })
      .waitFor();
    return section.locator('[data-competency="quantity"]');
  };
  const explorationReport = await (await report()).innerText();
  assert.match(explorationReport, /Noch keine Antwort beobachtet|In der Werkstatt ausprobiert/);
  assert.doesNotMatch(explorationReport, /Versuche in/);
  await page.getByRole('button', { name: 'Start', exact: true }).click();
  await openWorkshop(page);
  await selectWorkshopOption(page, 'mode', 'guided');
  await workshopAction(page, 'hint').press('Enter');
  const answer = page.locator('#workshop-answer');
  await workshopAction(page, 'pause').press('Enter');
  await page.getByRole('heading', { name: 'Zeit für eine Pause' }).waitFor();
  await workshopAction(page, 'resume').press('Enter');
  await answer.fill('13');
  await answer.press('Enter');
  await assertText(page.getByText('Das passt!', { exact: true }), 'Das passt!');
  await selectWorkshopOption(page, 'mode', 'practice');
  await answer.fill('12');
  await answer.press('Enter');
  await assertText(page.getByText(/Schau noch einmal/), /Schau noch einmal/);
  await answer.fill('13');
  await answer.press('Enter');
  await assertText(page.getByText('Das passt!', { exact: true }), 'Das passt!');
  await selectWorkshopOption(page, 'mode', 'assessment');
  await answer.fill('13');
  await answer.press('Enter');
  await assertText(page.getByText('Das passt!', { exact: true }), 'Das passt!');
  const observation = await (await report()).innerText();
  assert.match(observation, /4 Versuche in 1 Aufgaben?\. 3 passend/);
  assert.match(observation, /Verwendete Lernhilfen: Tipp/);
  assert.match(observation, /Unterbrechungen bei offenen Aufgaben: 1/);
  await page.reload();
  await assertText(await report(), observation.trim());
});

test('offers a voluntary foundation task and returns to the original exercise', async (test) => {
  const { page } = await isolatedPage(test, browser, application.origin);
  await openWorkshop(page, 'Nachtkranich', '1');
  await selectWorkshopOption(page, 'mode', 'practice');
  const answer = page.locator('#workshop-answer');
  const question = page.locator('#workshop-question');
  const submit = async (value) => {
    await answer.fill(value);
    await answer.press('Enter');
  };
  await submit('13');
  await workshopAction(page, 'next').press('Enter');
  await assertText(question, /ganze Zahl ist 17/);
  await submit('11');
  assert.equal(await workshopAction(page, 'foundation').count(), 0);
  await submit('12');
  await assertText(workshopAction(page, 'foundation'), 'Eine Grundlage ausprobieren');
  await assertText(question, /ganze Zahl ist 17/);
  await workshopAction(page, 'foundation').press('Enter');
  assert.equal(await page.locator('#workshop-mode').inputValue(), 'guided');
  assert.equal(await page.locator('#workshop-range').inputValue(), '10');
  await assertText(question, 'Zähle die Punkte.');
  await submit('7');
  await assertText(page.getByText('Das passt!', { exact: true }), 'Das passt!');
  await workshopAction(page, 'revisit').press('Enter');
  assert.equal(await page.locator('#workshop-mode').inputValue(), 'practice');
  assert.equal(await page.locator('#workshop-range').inputValue(), '20');
  await assertText(question, /ganze Zahl ist 17/);
  await submit('10');
  await assertText(page.getByText('Das passt!', { exact: true }), 'Das passt!');
});

test('removes a profile and its workshop from another open tab', async (test) => {
  const { context, page } = await isolatedPage(test, browser, application.origin);
  await openWorkshop(page, 'Kristallkauz', '1');
  await addOnes(page, 4);
  const secondTab = await context.newPage();
  await secondTab.goto(application.origin);
  const removedProfile = await secondTab
    .getByRole('button', { name: /Kristallkauz.*Schulstufe/ })
    .getAttribute('data-id');
  assert.ok(removedProfile);
  await secondTab.getByRole('button', { name: 'Profil Kristallkauz löschen' }).click();
  await secondTab.getByRole('button', { name: 'Profil endgültig löschen' }).click();
  await page
    .getByRole('heading', { name: 'Zahlenwerkstatt', exact: true })
    .waitFor({ state: 'hidden' });
  assert.equal(await page.getByRole('button', { name: /Kristallkauz.*Schulstufe/ }).count(), 0);
  await byAction(page, 'toggle-theme').click();
  const deleted = await page.evaluate((id) => {
    const stored = JSON.parse(localStorage.getItem('learning-prototype-v1'));
    return (
      !stored.profiles.some((profile) => profile.id === id) && !Object.hasOwn(stored.workshops, id)
    );
  }, removedProfile);
  assert.ok(deleted, 'A write from the other tab must not reintroduce deleted profile entries');
});

test('shows the 1,000 boundary as a thousand in boxes and place values', async (test) => {
  const { page } = await isolatedPage(test, browser, application.origin);
  await openWorkshop(page, 'Fernglas', '4');
  await selectWorkshopOption(page, 'bundling', 'automatic');
  // The keyboard path is covered separately. Invoke the same UI action in a batch for the boundary.
  await page.evaluate(() => {
    for (let index = 0; index < 1000; index += 1) {
      document.querySelector('[data-action="workshop-add"]').click();
    }
  });
  await assertTotal(page, 1000);
  await assertText(page.locator('[data-count="3"]'), '1');
  assert.ok(await workshopAction(page, 'add').isDisabled());
  await selectWorkshopOption(page, 'representation', 'place-table');
  const thousandsRow = page
    .locator('#workshop-place-table')
    .getByRole('row')
    .filter({
      has: page.getByRole('rowheader', { name: 'Tausender', exact: true }),
    });
  await thousandsRow.waitFor();
  assert.deepEqual(await thousandsRow.getByRole('cell').allTextContents(), [
    '1',
    formatNumber.format(1000),
  ]);
});
