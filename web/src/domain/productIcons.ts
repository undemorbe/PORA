/** Картинки незнакомых товаров: спрашиваем сервер и запоминаем ответ. Правила — как у ProductIcons в приложении. */
import { hasSession } from '../api/client';
import { pora } from '../api/pora';
import { knowsProduct, learnProduct, matchProduct, productKey } from './core';
import { ACCOUNT_PREFIX, readJson, writeJson } from './storage';

const KEY = `${ACCOUNT_PREFIX}product-icons`;
/** После сбоя сервер не дёргаем: картинка не срочная. */
const PAUSE = 60_000;
/** Потом спрашиваем снова, чтобы подхватить правку из админки. */
const FRESH_FOR = 7 * 24 * 60 * 60_000;
/** Дольше сервер название не примет. */
const MAX_NAME = 100;
const MAX_STORED = 500;

interface Choice {
  icon: string;
  section: string;
  at: number;
}

/** Известные ответы, от старых к новым; null — ещё не читали. */
let icons: Map<string, Choice> | null = null;
/** Ждут ответа: ключ → название, как его написал пользователь. */
const queue = new Map<string, string>();
const asked = new Set<string>();
let running = false;
let retryAt = 0;

function stored(): Map<string, Choice> {
  if (!icons) {
    icons = new Map(readJson<[string, Choice][]>(KEY, []));
    for (const [key, { icon, section }] of icons) learnProduct(key, icon, section);
  }
  return icons;
}

const isFresh = (choice: Choice): boolean => Date.now() - choice.at < FRESH_FOR;

/** Ставит название в очередь, если свежего ответа для него ещё нет. */
export function requestIcon(name: string): void {
  const trimmed = name.trim();
  if (trimmed.length > MAX_NAME || !/\p{L}/u.test(trimmed) || !hasSession()) return;
  const known = stored();
  const key = productKey(trimmed);
  if (asked.has(key) || queue.has(key)) return;
  const choice = known.get(key);
  if (choice ? isFresh(choice) || knowsProduct(trimmed) : matchProduct(trimmed).known) return;
  if (Date.now() < retryAt) return;
  queue.set(key, trimmed);
  if (!running) void run();
}

async function run(): Promise<void> {
  running = true;
  for (const [key, name] of queue) {
    try {
      const { icon, section } = await pora.productIcon(name);
      // Пока ждали, из аккаунта вышли.
      if (!queue.has(key)) continue;
      asked.add(key);
      // Картинку, которой на сайте ещё нет, не запоминаем: появится — покажем.
      if (learnProduct(key, icon, section)) remember(key, { icon, section, at: Date.now() });
    } catch {
      queue.clear();
      retryAt = Date.now() + PAUSE;
    }
    queue.delete(key);
  }
  running = false;
}

function remember(key: string, choice: Choice): void {
  const known = stored();
  known.delete(key);
  known.set(key, choice);
  if (known.size > MAX_STORED) known.delete(known.keys().next().value!);
  writeJson(KEY, [...known]);
}

/** Из аккаунта вышли: чужие названия дальше не храним. */
export function resetIcons(): void {
  icons = null;
  queue.clear();
  asked.clear();
  retryAt = 0;
}
