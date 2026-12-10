// Service worker of the HP-CPR web app. tool/web/generate_service_worker.dart
// fills in the cache version and the precache list after `flutter build web`
// and writes the result to build/web/service_worker.js.
//
// - The app shell and all build files are served cache-first, so the app
//   starts without waiting for the network, also offline.
// - A new version downloads the complete build into its own cache while the
//   old version keeps running. It takes over when the app asks for it
//   (`skip-waiting` message) or at the next real start.
'use strict';

const CACHE_PREFIX = 'hp-cpr-';
const CACHE_NAME = CACHE_PREFIX + '__HP_CACHE_VERSION__';

// Paths relative to the worker scope, e.g. 'main.dart.js'.
const PRECACHE = __HP_PRECACHE__;

const scope = new URL(self.registration.scope);

function scopedUrl(path) {
  return new URL(path, scope).href;
}

self.addEventListener('install', (event) => {
  event.waitUntil(
    (async () => {
      const cache = await caches.open(CACHE_NAME);
      // Bypass the HTTP cache (GitHub Pages: max-age=600), so a new version
      // never stores an old file. addAll fails as a whole, so a half-loaded
      // version never installs.
      await cache.addAll(
        PRECACHE.map((path) => new Request(scopedUrl(path), { cache: 'reload' })),
      );
      // Flutter's own worker from older builds caches nothing useful; replace
      // it right away instead of waiting for all windows to close.
      const active = self.registration.active;
      if (active && active.scriptURL.endsWith('/flutter_service_worker.js')) {
        await self.skipWaiting();
      }
    })(),
  );
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    (async () => {
      // Only this app's caches: the origin may host other apps.
      const names = await caches.keys();
      await Promise.all(
        names
          .filter((name) => name.startsWith(CACHE_PREFIX) && name !== CACHE_NAME)
          .map((name) => caches.delete(name)),
      );
      await self.clients.claim();
    })(),
  );
});

self.addEventListener('message', (event) => {
  if (event.data && event.data.type === 'skip-waiting') {
    self.skipWaiting();
  }
});

self.addEventListener('fetch', (event) => {
  const request = event.request;
  if (request.method !== 'GET') return;

  const url = new URL(request.url);
  if (url.origin !== scope.origin || !url.pathname.startsWith(scope.pathname)) {
    return;
  }

  const path = url.pathname.slice(scope.pathname.length);

  // Glyphs missing from the bundled font are requested here (see
  // web/flutter_bootstrap.js). They do not exist; answer at once instead of
  // waiting for the network, and never cache the answer.
  if (path.startsWith('font-fallback/')) {
    event.respondWith(new Response(null, { status: 404 }));
    return;
  }

  event.respondWith(
    (async () => {
      const cache = await caches.open(CACHE_NAME);
      const key = path === '' ? scopedUrl('index.html') : url.href;
      const cached = await cache.match(key, { ignoreSearch: true });
      if (cached) return cached;
      if (request.mode === 'navigate') {
        const shell = await cache.match(scopedUrl('index.html'));
        if (shell) return shell;
      }
      return fetch(request);
    })(),
  );
});
