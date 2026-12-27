/** События сайта для аналитики. Доменные события пишет сам сервер. */
import { reachMetrikaGoal } from '../analytics/metrika';
import { ApiError, hasSession } from './client';
import { pora } from './pora';

const SEND_DELAY = 5_000;
const MAX_QUEUE = 100;
let queue: object[] = [];
let timer: ReturnType<typeof setTimeout> | undefined;

export type EventProps = Record<string, string | boolean>;

export const newEvent = (name: string, props: EventProps): object => ({
  id: crypto.randomUUID(),
  name,
  props,
  platform: 'web',
  'app-version': __APP_VERSION__,
  'occurred-at': new Date().toISOString(),
});

export function track(name: string, props: EventProps = {}): void {
  if (!hasSession() || !crypto.randomUUID) return;
  if (name !== 'screen_view') reachMetrikaGoal(name, props);
  queue.push(newEvent(name, props));
  queue = queue.slice(-MAX_QUEUE);
  timer ??= setTimeout(flush, SEND_DELAY);
}

async function flush(): Promise<void> {
  timer = undefined;
  const batch = queue;
  queue = [];
  if (!batch.length || !hasSession()) return;
  try {
    await pora.events(batch);
  } catch (e) {
    const status = e instanceof ApiError ? e.status : 0;
    // Битые события не повторяем; при сбое связи или лимите уйдут со следующими.
    if (status === 0 || status === 429 || status >= 500) queue = [...batch, ...queue].slice(-MAX_QUEUE);
  }
}

/** События ушедшего пользователя не должны уйти от имени следующего. */
export function clearEvents(): void {
  queue = [];
  clearTimeout(timer);
  timer = undefined;
}
