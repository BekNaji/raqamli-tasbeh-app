// `flutter build web` dan keyin ishga tushiriladi: build/web/sw.js (oflayn service worker) ni yozadi.
//   flutter build web --release --no-web-resources-cdn
//   node tool/gen_sw.mjs
//
// Oldindan keshlanadigan fayllar: ilova kodi, sahifa, ikonkalar, ovozlar va boshqa assetlar.
// Grafika dvigateli (canvaskit/*) bir necha variantda keladi (~25 MB) — qurilma qaysi birini
// ishlatsa, o'shasi birinchi ochilishda keshlanadi (tool/sw.js.tmpl).
import { createHash } from 'node:crypto';
import { existsSync, readFileSync, readdirSync, statSync, writeFileSync } from 'node:fs';
import { join, relative, sep } from 'node:path';

const root = 'build/web';
if (!existsSync(root)) {
  console.error('build/web topilmadi — avval: flutter build web --release --no-web-resources-cdn');
  process.exit(1);
}

const skip = (p) =>
  p.startsWith('canvaskit/') ||
  p.endsWith('.map') ||
  p.endsWith('.symbols') ||
  ['assets/NOTICES', '.last_build_id', 'sw.js', 'flutter_service_worker.js'].includes(p);

const walk = (dir) =>
  readdirSync(dir).flatMap((name) => {
    const full = join(dir, name);
    return statSync(full).isDirectory() ? walk(full) : [relative(root, full).split(sep).join('/')];
  });

const files = walk(root).filter((p) => !skip(p)).sort();

// Versiya — barcha fayllar mazmunidan xesh: biror fayl o'zgarsa sw.js ham o'zgaradi
const hash = createHash('sha1');
let size = 0;
for (const f of files) {
  const data = readFileSync(join(root, f));
  size += data.length;
  hash.update(f).update(data);
}
const version = hash.digest('hex').slice(0, 16);

const core = ['./', ...files.filter((f) => f !== 'index.html'), 'index.html'];
const sw = readFileSync('tool/sw.js.tmpl', 'utf8')
  .replaceAll('__VERSION__', version)
  .replaceAll('__CORE__', JSON.stringify(core, null, 2));
writeFileSync(join(root, 'sw.js'), sw);

console.log(`sw.js: ${core.length} fayl, ${(size / 1048576).toFixed(1)} MB, versiya ${version}`);
