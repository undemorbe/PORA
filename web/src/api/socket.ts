/** Живые обновления: изменения общих списков и уведомления. */
import { freshAccessToken } from './client';

export interface ListChange {
  'list-id'?: string;
  'family-id'?: string;
  'item-id'?: string;
}

export interface Notice {
  type: 'notification';
  title: string;
  body: string;
  data?: Record<string, string>;
}

type Handler = (message: ListChange | Notice) => void;

const MIN_DELAY = 3_000;
const MAX_DELAY = 60_000;

const handlers = new Set<Handler>();
let socket: WebSocket | null = null;
let timer: ReturnType<typeof setTimeout> | undefined;
let delay = MIN_DELAY;
/** Растёт при каждом запуске и остановке: ответ старого запуска не откроет лишний сокет. */
let generation = 0;

export const isNotice = (message: ListChange | Notice): message is Notice =>
  (message as Notice).type === 'notification';

export function onSocketMessage(handler: Handler): () => void {
  handlers.add(handler);
  return () => handlers.delete(handler);
}

export function startSocket(): void {
  stopSocket();
  void open(generation);
}

export function stopSocket(): void {
  generation++;
  clearTimeout(timer);
  socket?.close();
  socket = null;
  delay = MIN_DELAY;
}

async function open(current: number): Promise<void> {
  const token = await freshAccessToken();
  if (current !== generation) return;
  if (!token) return retry(current);

  const protocol = location.protocol === 'https:' ? 'wss' : 'ws';
  // Браузер не умеет слать Authorization, поэтому токен идёт подпротоколом.
  const ws = new WebSocket(`${protocol}://${location.host}/api/websocket`, ['pora', token]);
  socket = ws;
  let wasOpen = false;
  ws.onopen = () => {
    wasOpen = true;
  };
  ws.onmessage = (event) => {
    let message: ListChange | Notice;
    try {
      message = JSON.parse(String(event.data));
    } catch {
      return;
    }
    delay = MIN_DELAY;
    if (message && typeof message === 'object') handlers.forEach((handle) => handle(message));
  };
  ws.onclose = () => {
    if (current !== generation) return;
    if (wasOpen) delay = MIN_DELAY;
    retry(current);
  };
}

function retry(current: number): void {
  timer = setTimeout(() => void open(current), delay);
  delay = Math.min(delay * 2, MAX_DELAY);
}
