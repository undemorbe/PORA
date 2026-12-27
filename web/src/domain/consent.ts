/** Согласие на аналитические cookie (Яндекс.Метрика). Хранится без приставки аккаунта. */
import { ref } from 'vue';

export type CookieConsent = 'accepted' | 'necessary';

const KEY = 'pora-cookie-consent';

function readConsent(): CookieConsent | null {
  try {
    const value = localStorage.getItem(KEY);
    return value === 'accepted' || value === 'necessary' ? value : null;
  } catch {
    return null;
  }
}

export const cookieConsent = ref<CookieConsent | null>(readConsent());

export const hasAnalyticsConsent = (): boolean => cookieConsent.value !== 'necessary';

export function setCookieConsent(choice: CookieConsent): void {
  cookieConsent.value = choice;
  try {
    localStorage.setItem(KEY, choice);
  } catch {
    // Приватный режим или запрет хранилища: выбор действует в рамках вкладки.
  }
}

export function clearCookieConsent(): void {
  cookieConsent.value = null;
  try {
    localStorage.removeItem(KEY);
  } catch {
    // Игнорируем недоступное хранилище.
  }
}

export function resetCookieConsentForTest(): void {
  clearCookieConsent();
}
