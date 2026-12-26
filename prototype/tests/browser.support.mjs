import assert from 'node:assert/strict';
import { once } from 'node:events';
import { readFile } from 'node:fs/promises';
import { createServer } from 'node:http';
import { extname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { createRequire } from 'node:module';

const servedDirectory = process.env.LEARNING_BROWSER_BUILD === '1' ? '../dist/' : '../';
const root = fileURLToPath(new URL(servedDirectory, import.meta.url));
const require = createRequire(import.meta.url);
const types = new Map([
  ['.css', 'text/css; charset=utf-8'],
  ['.html', 'text/html; charset=utf-8'],
  ['.js', 'text/javascript; charset=utf-8'],
  ['.json', 'application/json; charset=utf-8'],
  ['.mjs', 'text/javascript; charset=utf-8'],
  ['.svg', 'image/svg+xml'],
  ['.webmanifest', 'application/manifest+json'],
]);

export async function serveApp() {
  const server = createServer(async (request, response) => {
    const url = new URL(request.url, 'http://127.0.0.1');
    const path = url.pathname === '/' ? '/index.html' : url.pathname;
    const type = types.get(extname(path));
    if (!type || !/^\/(?:[A-Za-z0-9_-]+\/)*[A-Za-z0-9_.-]+$/.test(path)) {
      response.writeHead(404).end();
      return;
    }
    try {
      const contents = await readFile(join(root, path));
      response.writeHead(200, { 'content-type': type, 'cache-control': 'no-store' }).end(contents);
    } catch (error) {
      response.writeHead(error.code === 'ENOENT' ? 404 : 500).end();
    }
  });
  server.listen(0, '127.0.0.1');
  await once(server, 'listening');
  return {
    origin: `http://127.0.0.1:${server.address().port}`,
    close: () =>
      new Promise((resolve, reject) => {
        if (!server.listening) {
          resolve();
          return;
        }
        server.close((error) => (error ? reject(error) : resolve()));
        server.closeAllConnections();
      }),
  };
}

export async function isolatedPage(test, browser, origin, options) {
  const context = await browser.newContext(options);
  context.setDefaultTimeout(7500);
  const externalRequests = new Set();
  const pageErrors = [];
  context.on('request', (request) => {
    const url = new URL(request.url());
    if (['http:', 'https:'].includes(url.protocol) && url.origin !== origin) {
      externalRequests.add(url.origin);
    }
  });
  context.on('page', (target) => {
    target.on('pageerror', (error) => pageErrors.push(error.message));
  });
  const page = await context.newPage();
  test.after(async () => {
    await context.close();
    assert.deepEqual([...externalRequests], [], 'The browser must not request external services');
    assert.deepEqual(pageErrors, [], 'The page must not throw an uncaught error');
  });
  await page.goto(origin);
  return { context, page };
}

export const byAction = (page, action) => page.locator(`button[data-action="${action}"]`);

export async function createProfile(page, name, grade = '1') {
  await page.locator('#name').fill(name);
  await page.locator('#grade').selectOption(grade);
  await page.locator('#profile-form button[type="submit"]').click();
}

export async function assertText(locator, expected) {
  await locator.waitFor({ state: 'visible' });
  const contents = await locator.innerText();
  if (typeof expected === 'string') {
    assert.equal(contents.trim(), expected);
  } else {
    assert.match(contents, expected);
  }
}

export async function auditAccessibility(page, selector) {
  await page.addScriptTag({ path: require.resolve('axe-core/axe.min.js') });
  const violations = await page.evaluate(async (cssSelector) => {
    const results = await window.axe.run(cssSelector ?? document, {
      runOnly: { type: 'tag', values: ['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa', 'wcag22aa'] },
    });
    return results.violations.map(({ id, nodes }) => ({
      id,
      targets: nodes.map((node) => node.target),
    }));
  }, selector);
  assert.deepEqual(violations, [], 'Expected no detected WCAG A/AA violations in the audited view');
}

export async function assertNoHorizontalOverflow(page) {
  const widths = await page.evaluate(() => [
    document.documentElement.scrollWidth,
    window.innerWidth,
  ]);
  assert.ok(
    widths[0] <= widths[1],
    `Content width ${widths[0]} exceeds the ${widths[1]}px viewport`,
  );
}
