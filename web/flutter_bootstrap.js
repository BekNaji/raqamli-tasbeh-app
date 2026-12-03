{{flutter_js}}
{{flutter_build_config}}

// Oflayn ishlash: sw.js (tool/gen_sw.mjs yaratadi) ilova fayllarini keshlaydi.
// Service worker o'rnatilishidan oldin yuklangan fayllar (grafika dvigateli, shriftlar)
// ro'yxati unga yuboriladi — shunda birinchi ochilishdan keyinoq internetsiz ishlaydi.
function cacheLoadedResources() {
  if (!('serviceWorker' in navigator)) return;
  navigator.serviceWorker.ready.then((reg) => {
    const urls = performance.getEntriesByType('resource').map((e) => e.name);
    if (reg.active) reg.active.postMessage({ type: 'cache-urls', urls });
  });
}

function registerServiceWorker() {
  if (!('serviceWorker' in navigator)) return;
  navigator.serviceWorker.register('sw.js').catch((e) => console.warn('Service worker:', e));
  cacheLoadedResources();
  // Shriftlar matn chizilganda kechroq yuklanadi — ularni ham ushlab qolamiz
  setTimeout(cacheLoadedResources, 8000);
}

// Flutter birinchi kadrni chizgach HTML splash yo'qoladi
_flutter.loader.load({
  onEntrypointLoaded: async (engineInitializer) => {
    const appRunner = await engineInitializer.initializeEngine();
    await appRunner.runApp();
    const splash = document.getElementById('splash');
    if (splash) {
      requestAnimationFrame(() => requestAnimationFrame(() => {
        splash.classList.add('hide');
        setTimeout(() => splash.remove(), 300);
      }));
    }
    registerServiceWorker();
  },
});
