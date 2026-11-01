{{flutter_js}}
{{flutter_build_config}}

// Default bootstrap fetches canvaskit.wasm (~7MB) from gstatic.com's CDN on
// every load, even though the identical file already ships locally in
// build/web/canvaskit/ — that CDN round-trip was the dominant contributor to
// the multi-second gap before flutter-first-frame. Point it at the local
// copy instead.
_flutter.loader.load({
  serviceWorkerSettings: {
    serviceWorkerVersion: {{flutter_service_worker_version}}
  },
  config: {
    canvasKitBaseUrl: "canvaskit/"
  }
});
