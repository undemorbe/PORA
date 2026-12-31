/** Проверка логина и пароля до отправки и понятные ошибки сервера. */
import { ApiError } from '../api/client';
import { t, type MessageKey } from '../i18n';
import { failureText, note, type Failure } from '../ui/failure';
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

/** `wrong` — что именно не подошло: логин с паролем или текущий пароль. */
export const signInError = (error: unknown, wrong: MessageKey, title: MessageKey): Failure =>
  error instanceof ApiError && error.code === 'INVALID_CREDENTIALS' ? note(wrong) : failureText(error, title);
