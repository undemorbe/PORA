/** HTTP-клиент: access-токен в памяти, refresh — в localStorage. */

const REFRESH_KEY = 'pora-refresh';
/** Токен живёт час; обновляем чуть раньше. */
const ACCESS_TTL = 55 * 60 * 1000;
let access: string | null = null;
let accessAt = 0;
let refreshing: Promise<RefreshResult> | null = null;
let onSessionLost: (() => void) | null = null;

export class ApiError extends Error {
  constructor(
    readonly status: number,
    readonly code: string,
    message: string,
  ) {
    super(message);
    this.name = 'ApiError';
  }

  /** Нет связи или сервер временно недоступен. */
  get isNetwork(): boolean {
    return this.status === 0 || this.status >= 500;
  }
}

export interface Tokens {
  'access-token': string;
  'refresh-token': string;
}

export const hasSession = (): boolean => localStorage.getItem(REFRESH_KEY) !== null;

export function setTokens(tokens: Tokens): void {
  access = tokens['access-token'];
  accessAt = Date.now();
  localStorage.setItem(REFRESH_KEY, tokens['refresh-token']);
}

export function clearTokens(): void {
  access = null;
  localStorage.removeItem(REFRESH_KEY);
}

export function setSessionLostHandler(handler: (() => void) | null): void {
  onSessionLost = handler;
}

/** ok — токен обновлён; refused — сессия закрыта сервером; unavailable — сбой связи, сессия цела. */
type RefreshResult = 'ok' | 'refused' | 'unavailable';

/** Вкладки обновляют токен по очереди: старый refresh-токен сразу перестаёт действовать. */
function locked<T>(task: () => Promise<T>): Promise<T> {
  return navigator.locks ? navigator.locks.request('pora-refresh', task) as Promise<T> : task();
}

async function doRefresh(): Promise<RefreshResult> {
  const token = localStorage.getItem(REFRESH_KEY);
  if (!token) return 'refused';
  let res: Response;
  try {
    res = await fetch('/api/authorize/refresh', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ 'refresh-token': token }),
    });
  } catch {
    return 'unavailable';
  }
  if (res.status >= 400 && res.status < 500 && res.status !== 429) {
    // За время запроса пользователь мог войти заново — чужую сессию не трогаем.
    if (localStorage.getItem(REFRESH_KEY) === token) clearTokens();
    return 'refused';
  }
  const body: Partial<Tokens> | null = res.ok ? await res.json().catch(() => null) : null;
  if (!body?.['access-token'] || !body['refresh-token']) return 'unavailable';
  // Вышли из аккаунта, пока шёл запрос: токен не возвращаем.
  if (localStorage.getItem(REFRESH_KEY) !== token) return 'refused';
  setTokens(body as Tokens);
  return 'ok';
}

export function refreshSession(): Promise<RefreshResult> {
  refreshing ??= locked(doRefresh).finally(() => {
    refreshing = null;
  });
  return refreshing;
}

/** Действующий access-токен для WebSocket; null — войти не удалось. */
export async function freshAccessToken(): Promise<string | null> {
  if (access && Date.now() - accessAt < ACCESS_TTL) return access;
  return (await refreshSession()) === 'ok' ? access : null;
}

const offline = () => new ApiError(0, 'NETWORK', 'network');

async function ensureAccess(): Promise<void> {
  const result = await refreshSession();
  if (result === 'ok') return;
  if (result === 'unavailable') throw offline();
  onSessionLost?.();
  throw new ApiError(401, 'UNAUTHORIZED', 'session');
}

export interface RequestOptions {
  method?: 'GET' | 'POST' | 'PUT' | 'PATCH' | 'DELETE';
  body?: unknown;
  /** false — публичный вызов: без токена и без refresh. */
  auth?: boolean;
  /** Запрос уйдёт, даже если вкладку сразу закроют. */
  keepalive?: boolean;
}

export async function api<T = void>(path: string, options: RequestOptions = {}): Promise<T> {
  const { method = 'GET', body, auth = true, keepalive } = options;
  const isForm = body instanceof FormData;

  const send = async () => {
    const headers: Record<string, string> = { Accept: 'application/json' };
    if (body !== undefined && !isForm) headers['Content-Type'] = 'application/json';
    if (auth) headers.Authorization = `Bearer ${access}`;
    try {
      return await fetch(`/api${path}`, {
        method,
        headers,
        keepalive,
        body: isForm ? body : body === undefined ? undefined : JSON.stringify(body),
      });
    } catch {
      throw offline();
    }
  };

  if (auth && !access) await ensureAccess();
  const used = access;
  let res = await send();
  if (auth && res.status === 401) {
    // Пока запрос летел, токен мог обновить соседний запрос.
    if (access === used) await ensureAccess();
    res = await send();
  }

  if (!res.ok) {
    const error: { code?: string; message?: string } | null = await res.json().catch(() => null);
    throw new ApiError(res.status, error?.code ?? '', error?.message ?? res.statusText);
  }
  const text = await res.text();
  if (!text) return undefined as T;
  try {
    return JSON.parse(text) as T;
  } catch {
    throw new ApiError(502, 'BAD_RESPONSE', 'bad response');
  }
}
