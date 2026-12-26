const CACHE_PREFIX = `learning-platform:${self.registration.scope}:`;
const CACHE = `${CACHE_PREFIX}language-workshop-local-reading-4`;
const assetPaths = [
  'index.html', 'styles.css', 'workshop.css', 'language.css',
  'config/language-content.js', 'config/workshop-links.js', 'config/locales/language-de-AT.js',
  'config/content.js', 'config/reading.js', 'config/workshops.js', 'config/locales/workshops-de-AT.js',
  'src/controller/language-workshop.js', 'src/controller/app.js', 'src/controller/number-workshop.js',
  'src/infrastructure/browser-state.js', 'src/infrastructure/offline.js',
  'src/model/state.js', 'src/model/number-board.js', 'src/model/number-tasks.js', 'src/model/workshop-config.js',
  'src/model/language-validation.js', 'src/model/ordered-tokens.js',
  'src/model/learning-progress.js', 'src/model/workshop-session.js',
  'src/services/language-workshop.js', 'src/services/workshop-links.js',
  'src/services/number-workshop.js', 'src/services/workshop-companion.js',
  'src/view/competency-report.js', 'src/view/language-workshop.js',
  'src/view/render.js', 'src/view/number-workshop.js', 'src/view/html.js'
];
const assets = assetPaths.map(path => new URL(path, self.registration.scope).href);
const installed = new Set(assets);
const entry = new URL('index.html', self.registration.scope).href;

self.addEventListener('install', event => {
  event.waitUntil(caches.open(CACHE).then(cache => cache.addAll(assets)));
});

self.addEventListener('activate', event => {
  event.waitUntil((async () => {
    const names = await caches.keys();
    await Promise.all(names.filter(name => name.startsWith(CACHE_PREFIX) && name !== CACHE)
      .map(name => caches.delete(name)));
    await self.clients.claim();
  })());
});

self.addEventListener('fetch', event => {
  if (event.request.method !== 'GET') return;
  const { url, mode } = event.request;
  const navigation = mode === 'navigate' && (url === self.registration.scope || url === entry);
  if (!navigation && !installed.has(url)) return;
  event.respondWith((async () => {
    const cache = await caches.open(CACHE);
    return await cache.match(navigation ? entry : url) ?? fetch(event.request);
  })());
});
