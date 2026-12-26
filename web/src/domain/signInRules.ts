/** Проверка логина и пароля до отправки и понятные ошибки сервера. */
import { ApiError } from '../api/client';
import { t, type MessageKey } from '../i18n';
import { errorText } from '../ui/feedback';
import { checkLogin, checkPassword, type PasswordIssue } from './core';

const issues: Record<PasswordIssue, MessageKey> = {
  tooShort: 'passwordTooShort',
  tooLong: 'passwordTooLong',
  sameAsLogin: 'passwordSameAsLogin',
};

/** Пустая строка — всё в порядке. */
export const loginError = (login: string): string => (checkLogin(login) ? '' : t('passwordLoginInvalid'));

export function newPasswordError(password: string, login: string): string {
  if (!password) return t('passwordRequired');
  const issue = checkPassword(password, login);
  return issue ? t(issues[issue]) : '';
}

export function signInError(error: unknown, wrong: MessageKey, fallback: MessageKey): string {
  if (error instanceof ApiError) {
    if (error.status === 429) return t('tooManyAttempts');
    if (error.code === 'LOGIN_TAKEN') return t('passwordLoginTaken');
    if (error.code === 'INVALID_CREDENTIALS') return t(wrong);
  }
  return errorText(error, fallback);
}
