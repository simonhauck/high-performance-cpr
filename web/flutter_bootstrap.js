{{flutter_js}}
{{flutter_build_config}}

_flutter.loader.load({
  config: {
    // Glyphs missing from the bundled Roboto would otherwise be fetched from
    // fonts.gstatic.com. Point the fallback at our own origin so the web app
    // never contacts Google servers; such glyphs then show as placeholders.
    fontFallbackBaseUrl: new URL('font-fallback/', document.baseURI).href,
  },
  serviceWorkerSettings: {
    serviceWorkerVersion: {{flutter_service_worker_version}},
  },
});
