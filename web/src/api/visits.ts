/** Посещения сайта до входа. Идентификатора посетителя нет: считаются заходы, а не люди. */
import { visitAttribution } from '../domain/attribution';
import { hasSession } from './client';
import { newEvent, type EventProps } from './events';
import { pora } from './pora';

const VISITED_KEY = 'pora-visited';
const CRAWLER = /bot|crawl|spider|slurp|preview|headless|lighthouse/i;

export function trackGuestPage(page: string): void {
  if (hasSession() || !crypto.randomUUID || CRAWLER.test(navigator.userAgent)) return;
  const events = [newEvent('guest_page_view', { page })];
  const visit = startVisit();
  if (visit) events.unshift(newEvent('guest_visit', { page, ...visit, ...visitAttribution() }));
  // Сразу, без очереди: гость может закрыть вкладку через пару секунд.
  pora.visits(events).catch(() => undefined);
}

/** Визит — одна вкладка. null — он уже посчитан или хранилище запрещено. */
function startVisit(): EventProps | null {
  try {
    if (sessionStorage.getItem(VISITED_KEY)) return null;
    sessionStorage.setItem(VISITED_KEY, '1');
    const isNew = !localStorage.getItem(VISITED_KEY);
    localStorage.setItem(VISITED_KEY, '1');
    return { new: isNew };
  } catch {
    return null;
  }
}
