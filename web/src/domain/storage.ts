/** JSON в localStorage; битые данные не роняют сайт. */

/** Данные аккаунта — с этой приставкой; при выходе удаляются. */
export const ACCOUNT_PREFIX = 'pora-account-';

export function readJson<T>(key: string, fallback: T): T {
  try {
    const raw = localStorage.getItem(key);
    return raw === null ? fallback : (JSON.parse(raw) as T);
  } catch {
    return fallback;
  }
}

export function writeJson(key: string, value: unknown): void {
  try {
    localStorage.setItem(key, JSON.stringify(value));
  } catch {
    // Хранилище переполнено или запрещено — продолжаем без сохранения.
  }
}

export function clearAccountData(): void {
  for (const key of Object.keys(localStorage)) {
    if (key.startsWith(ACCOUNT_PREFIX)) localStorage.removeItem(key);
  }
}
