// Self-destructing shim. Anyone who visited academiavault.com while it still
// served the Flutter PWA has flutter_service_worker.js registered in their
// browser; on their next visit it checks this exact path for an update.
// The marketing site has no service worker of its own, so this replaces the
// old one just long enough to unregister it and clear its caches, instead of
// leaving a stale Flutter service worker (and its cached app shell) in
// control of this origin indefinitely.
self.addEventListener('install', function (event) {
  self.skipWaiting();
});

self.addEventListener('activate', function (event) {
  event.waitUntil(
    caches.keys()
      .then(function (keys) {
        return Promise.all(keys.map(function (key) { return caches.delete(key); }));
      })
      .then(function () {
        return self.registration.unregister();
      })
      .then(function () {
        return self.clients.matchAll({ type: 'window' });
      })
      .then(function (clients) {
        clients.forEach(function (client) { client.navigate(client.url); });
      })
  );
});
