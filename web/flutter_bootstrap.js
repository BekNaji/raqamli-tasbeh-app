{{flutter_js}}
{{flutter_build_config}}

// Flutter birinchi kadrni chizgach HTML splash yo'qoladi
_flutter.loader.load({
  onEntrypointLoaded: async (engineInitializer) => {
    const appRunner = await engineInitializer.initializeEngine();
    await appRunner.runApp();
    const splash = document.getElementById('splash');
    if (!splash) return;
    requestAnimationFrame(() => requestAnimationFrame(() => {
      splash.classList.add('hide');
      setTimeout(() => splash.remove(), 300);
    }));
  },
});
