// Переносит в сайт общее с приложением: логику (Dart → JS), переводы, картинки
// товаров, 3D-сценки и шрифт. Запуск: npm run sync. Нужен Dart SDK и flutter pub get.
import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { cpSync, mkdirSync, mkdtempSync, readdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { basename, dirname, join, relative, resolve } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

const web = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const root = resolve(web, '..');
const generated = join(web, 'src/generated');
const l10n = join(root, 'lib/core/internal/localization/l10n');
const products = join(root, 'assets/products3d');
const motion = join(root, 'assets/motion');
/** Сценки, которые показывает сайт (src/ui/ClipArt.vue). */
const clips = ['bag', 'bell', 'done', 'empty', 'error', 'helper', 'offline', 'premium', 'search'];

/** Исходники приложения, от которых зависит сборка: проверяет тест. */
export function sourceFiles() {
  const list = JSON.parse(readFileSync(join(generated, 'sources.json'), 'utf8')).files;
  return list;
}

export function hashFiles(files) {
  const hash = createHash('sha256');
  for (const file of [...files].sort()) {
    hash.update(file).update('\0').update(readFileSync(join(root, file))).update('\0');
  }
  return hash.digest('hex');
}

function syncLocales() {
  rmSync(join(generated, 'locales'), { recursive: true, force: true });
  mkdirSync(join(generated, 'locales'), { recursive: true });
  const files = readdirSync(l10n).filter((f) => f.endsWith('.arb'));
  for (const file of files) {
    const arb = JSON.parse(readFileSync(join(l10n, file), 'utf8'));
    const messages = Object.fromEntries(Object.entries(arb).filter(([key]) => !key.startsWith('@')));
    const name = file.replace('app_', '').replace('.arb', '.json');
    writeFileSync(join(generated, 'locales', name), JSON.stringify(messages, null, 1) + '\n');
  }
  return files.map((f) => relative(root, join(l10n, f)));
}

function syncProducts() {
  const target = join(generated, 'products');
  rmSync(target, { recursive: true, force: true });
  cpSync(products, target, { recursive: true, filter: (f) => f === products || f.endsWith('.webp') });
  return readdirSync(products).filter((f) => f.endsWith('.webp')).map((f) => relative(root, join(products, f)));
}

function syncMotion() {
  const target = join(generated, 'motion');
  rmSync(target, { recursive: true, force: true });
  mkdirSync(target, { recursive: true });
  const files = clips.flatMap((clip) => [`${clip}.webp`, `${clip}_still.webp`]);
  for (const file of files) cpSync(join(motion, file), join(target, file));
  return files.map((f) => relative(root, join(motion, f)));
}

function syncFonts() {
  const fonts = ['Regular', 'Medium', 'Bold'].map((w) => `assets/fonts/Rubik-${w}.ttf`);
  mkdirSync(join(generated, 'fonts'), { recursive: true });
  for (const font of [...fonts, 'assets/fonts/OFL.txt']) cpSync(join(root, font), join(generated, 'fonts', basename(font)));
  return fonts;
}

function compileEngine() {
  const stage = mkdtempSync(join(tmpdir(), 'pora-engine-'));
  try {
    cpSync(join(root, 'lib/core'), join(stage, 'lib/core'), { recursive: true });
    cpSync(join(web, 'engine/stubs/pora/analytics_service.dart'), join(stage, 'lib/core/internal/analytics/analytics_service.dart'));

    const config = JSON.parse(readFileSync(join(root, '.dart_tool/package_config.json'), 'utf8'));
    const overrides = { pora: stage, flutter: join(web, 'engine/stubs/flutter') };
    for (const pkg of config.packages) {
      if (overrides[pkg.name]) {
        pkg.rootUri = pathToFileURL(overrides[pkg.name]).href;
        pkg.packageUri = 'lib/';
      }
    }
    const packages = join(stage, 'package_config.json');
    writeFileSync(packages, JSON.stringify(config));

    const used = new Set();
    for (const name of ['core', 'assistant']) {
      const out = join(stage, `${name}.js`);
      execFileSync('dart', ['compile', 'js', '-O2', '--no-source-maps', `--packages=${packages}`, '-o', out, join(web, `engine/${name}.dart`)], { stdio: 'inherit' });
      writeFileSync(join(generated, `${name}.js`), '/* eslint-disable */\n// Собрано из Dart-кода приложения: npm run sync\n' + readFileSync(out, 'utf8'));
      for (const uri of readFileSync(`${out}.deps`, 'utf8').split('\n')) {
        const path = uri.startsWith('file:') ? fileURLToPath(uri.trim()) : '';
        const inStage = path.replace(/^\/private/, '').split('/lib/core/');
        if (path.includes('pora-engine-') && inStage.length === 2 && !path.endsWith('analytics_service.dart')) {
          used.add(`lib/core/${inStage[1]}`);
        }
      }
    }
    const own = ['engine/core.dart', 'engine/assistant.dart', 'engine/stubs/flutter/lib/foundation.dart', 'engine/stubs/pora/analytics_service.dart'];
    return [...used, ...own.map((f) => `web/${f}`)];
  } finally {
    rmSync(stage, { recursive: true, force: true });
  }
}

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  mkdirSync(generated, { recursive: true });
  const files = [...syncLocales(), ...syncProducts(), ...syncMotion(), ...syncFonts(), ...compileEngine()].sort();
  writeFileSync(join(generated, 'sources.json'), JSON.stringify({ hash: hashFiles(files), files }, null, 1) + '\n');
  console.log(`Готово: ${files.length} исходников`);
}
