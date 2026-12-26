export function enableOffline() {
  if (!navigator.serviceWorker || !globalThis.isSecureContext) return;
  navigator.serviceWorker.register(new URL('../../sw.js', import.meta.url)).catch(() => {
    // The loaded application remains usable without the offline cache.
  });
}
