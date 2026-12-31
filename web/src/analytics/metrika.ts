/**
 * Интеграция Яндекс.Метрики для SPA без inline-скриптов (совместимо со строгим CSP).
 * По умолчанию используется счётчик 115977721; переопределяется через VITE_YANDEX_METRIKA_ID.
 */

export const DEFAULT_METRIKA_ID = '115977721';
const TAG_BASE = 'https://mc.yandex.ru/metrika/tag.js';
const CRAWLER = /bot|crawl|spider|slurp|preview|headless|lighthouse/i;

import { hasAnalyticsConsent } from '../domain/consent';

type YmFn = ((...args: unknown[]) => void) & { a?: unknown[][]; l?: number };

declare global {
  interface Window {
    ym?: YmFn;
  }
}

let counterId: number | null = null;

function parseCounterId(raw: string | undefined): number | null {
  if (!raw) return null;
  const trimmed = raw.trim();
  if (!/^\d+$/.test(trimmed)) return null;
  const num = Number(trimmed);
  return Number.isSafeInteger(num) && num > 0 ? num : null;
}

function ensureQueue(): YmFn {
  if (!window.ym) {
    const queue: YmFn = (...args: unknown[]) => {
      (queue.a ??= []).push(args);
    };
    queue.l = Date.now();
    window.ym = queue;
  }
  return window.ym;
}

export function initMetrika(
  rawId: string | undefined = import.meta.env.VITE_YANDEX_METRIKA_ID ?? DEFAULT_METRIKA_ID,
  webvisor = import.meta.env.VITE_YANDEX_METRIKA_WEBVISOR !== 'false',
): boolean {
  if (counterId !== null) return true;
  if (typeof window === 'undefined' || typeof document === 'undefined') return false;
  if (!hasAnalyticsConsent()) return false;
  if (CRAWLER.test(navigator.userAgent)) return false;

  const id = parseCounterId(rawId);
  if (id === null) return false;
  counterId = id;

  const ym = ensureQueue();
  ym(id, 'init', {
    ssr: true,
    webvisor,
    clickmap: true,
    ecommerce: 'dataLayer',
    referrer: document.referrer,
    url: location.href,
    accurateTrackBounce: true,
    trackLinks: true,
  });

  const tagUrl = `${TAG_BASE}?id=${id}`;
  if (!document.querySelector(`script[src="${tagUrl}"]`)) {
    const script = document.createElement('script');
    script.async = true;
    script.src = tagUrl;
    document.head.appendChild(script);
  }

  return true;
}

export function trackMetrikaHit(url: string, options?: { title?: string; referer?: string }): void {
  if (counterId === null || !hasAnalyticsConsent() || typeof window === 'undefined' || !window.ym) return;
  window.ym(counterId, 'hit', url, options ?? { title: document.title });
}

export function reachMetrikaGoal(goal: string, params?: Record<string, string | number | boolean>): void {
  if (counterId === null || !hasAnalyticsConsent() || typeof window === 'undefined' || !window.ym) return;
  window.ym(counterId, 'reachGoal', goal, params);
}

/** Только для тестов: сбрасывает состояние инициализации. */
export function resetMetrikaForTest(): void {
  counterId = null;
}
