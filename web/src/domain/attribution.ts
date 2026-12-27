/** Откуда пришёл посетитель: метки рекламной ссылки и сайт-источник. */
import { readJson, writeJson } from './storage';

/** Без приставки аккаунта: источник не относится к аккаунту и нужен до входа. */
const KEY = 'pora-attribution';
const KEEP_FOR = 30 * 24 * 60 * 60 * 1000;
const UTM = ['utm_source', 'utm_medium', 'utm_campaign', 'utm_content', 'utm_term', 'yclid', 'gclid', 'fbclid', 'ym_cid'];
/** Столько же хранит сервер. */
const MAX_LENGTH = 64;

export type Attribution = Record<string, string>;
let current: Attribution = {};

/** Вызывается до роутера: перенаправление гостя убирает метки из адреса. */
export function captureAttribution(href: string, referrer: string): void {
  const url = new URL(href);
  current = {};
  for (const key of UTM) {
    const value = url.searchParams.get(key)?.trim().toLowerCase().slice(0, MAX_LENGTH);
    if (value) current[key] = value;
  }
  const tagged = Object.keys(current).length > 0;
  const site = referrerHost(referrer, url.host);
  if (site) current.referrer = site;

  // Метки важнее всего; обычный переход не затирает то, что уже известно.
  if (tagged || (site && !Object.keys(signUpAttribution()).length)) writeJson(KEY, { at: Date.now(), from: current });
}

/** Источник текущего захода. */
export const visitAttribution = (): Attribution => current;

/** Источник, который приписывается регистрации; забывается через 30 дней. */
export function signUpAttribution(): Attribution {
  const saved = readJson<{ at?: number; from?: Attribution } | null>(KEY, null);
  return saved?.from && Date.now() - (saved.at ?? 0) < KEEP_FOR ? saved.from : {};
}

/** Только домен: в полном адресе бывают поисковые запросы. */
function referrerHost(referrer: string, own: string): string {
  if (!URL.canParse(referrer)) return '';
  const { host } = new URL(referrer);
  return host === own ? '' : host.replace(/^www\./, '').slice(0, MAX_LENGTH);
}
