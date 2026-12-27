/** Вход через Telegram, Google и Apple: начатая попытка и понятные ошибки. */
import { ApiError } from '../api/client';
import { pora } from '../api/pora';
import type { SocialProvider, SocialPurpose } from '../api/types';
import { t, type MessageKey } from '../i18n';
import { errorText } from '../ui/feedback';
import { readJson } from './storage';

export interface SocialAttempt {
  provider: SocialProvider;
  purpose: SocialPurpose;
  /** Знает только этот браузер: без него код бесполезен. */
  secret: string;
  url: string;
  expiresAt: number;
  /** Куда вернуться после входа. */
  next: string;
}

/** В localStorage, а не в sessionStorage: бот открывает сайт в новой вкладке. */
export const ATTEMPT_KEY = 'pora-social-auth';

export const providerNames: Record<SocialProvider, string> = { telegram: 'Telegram', google: 'Google', apple: 'Apple' };

/** Разрешаем переходить только на https-адреса провайдеров входа. */
export function isSafeSocialUrl(raw: unknown): raw is string {
  if (typeof raw !== 'string' || /[\x00-\x1f\x7f]/.test(raw)) return false;
  try {
    return new URL(raw).protocol === 'https:';
  } catch {
    return false;
  }
}

export async function beginSocial(options: Pick<SocialAttempt, 'provider' | 'purpose' | 'next'> & { password?: string }): Promise<SocialAttempt> {
  const { provider, purpose, next, password } = options;
  const started = purpose === 'link' ? await pora.socialLink(provider, password) : await pora.socialStart(provider, purpose);
  if (!isSafeSocialUrl(started.url)) throw new Error('Invalid social auth URL');
  const attempt = { provider, purpose, next, secret: started.secret, url: started.url, expiresAt: Date.now() + started['expires-in'] * 1000 };
  // Без сохранения вход не завершить, поэтому сбой хранилища здесь — ошибка.
  localStorage.setItem(ATTEMPT_KEY, JSON.stringify(attempt));
  return attempt;
}

/** null — вход не начинали в этом браузере или время вышло. */
export function readAttempt(): SocialAttempt | null {
  const attempt = readJson<SocialAttempt | null>(ATTEMPT_KEY, null);
  if (attempt && attempt.expiresAt > Date.now() && isSafeSocialUrl(attempt.url)) return attempt;
  clearAttempt();
  return null;
}

export const clearAttempt = (): void => localStorage.removeItem(ATTEMPT_KEY);

/** Способы входа, которые включены на сервере. Старый сервер о них не знает. */
export async function socialProviders(): Promise<SocialProvider[]> {
  try {
    const known = Object.keys(providerNames) as SocialProvider[];
    const { providers } = await pora.socialProviders();
    return known.filter((provider) => providers.includes(provider));
  } catch {
    return [];
  }
}

const messages: Record<string, MessageKey> = {
  SOCIAL_CODE_INVALID: 'socialCodeInvalid',
  SOCIAL_TAKEN: 'socialTaken',
  SOCIAL_NOT_LINKED: 'socialNotLinked',
  SOCIAL_UNAVAILABLE: 'socialUnavailable',
  INVALID_CREDENTIALS: 'passwordCurrentWrong',
};

export function socialError(error: unknown): string {
  if (!(error instanceof ApiError)) return errorText(error);
  if (error.status === 429) return t('tooManyAttempts');
  const message = messages[error.code];
  return message ? t(message) : errorText(error);
}

/** Уход на страницу Google или Apple; объектом — чтобы подменять в тестах. */
export const browser = { leave: (url: string): void => location.assign(url) };
