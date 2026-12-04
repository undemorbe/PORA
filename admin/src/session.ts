import { reactive } from 'vue';
import { ApiError, setAuthErrorHandler } from './api/client';
import { adminApi } from './api/endpoints';
import { clearTokens, getRefresh, setTokens } from './api/tokens';
import type { AdminMe, AdminSession } from './api/types';

/** offline — сервер не ответил или упал; сессия сохранена, можно повторить. */
export type SessionStatus = 'checking' | 'signedOut' | 'signedIn' | 'forbidden' | 'offline';

export const session = reactive({
  status: 'checking' as SessionStatus,
  me: null as AdminMe | null,
});

function signedOut(): void {
  session.me = null;
  session.status = 'signedOut';
}

// Потеря сессии или прав посреди работы.
setAuthErrorHandler((code) => {
  if (code === 403) session.status = 'forbidden';
  else signedOut();
});

/** Проверяет сохранённую сессию при открытии страницы и по кнопке «Повторить». */
export async function restoreSession(): Promise<void> {
  if (!getRefresh()) return signedOut();
  session.status = 'checking';
  try {
    session.me = await adminApi.me();
    session.status = 'signedIn';
  } catch (error) {
    // 401 и 403 уже обработаны выше; остальное — сбой, а не отказ.
    const status = error instanceof ApiError ? error.status : 0;
    if (status !== 401 && status !== 403) session.status = 'offline';
  }
}

export async function openSession(tokens: AdminSession): Promise<void> {
  setTokens(tokens['access-token'], tokens['refresh-token']);
  await restoreSession();
}

export async function signOut(): Promise<void> {
  try {
    await adminApi.logout();
  } catch {
    // сессия могла уже истечь — локальный выход всё равно выполняем
  }
  clearTokens();
  signedOut();
}
