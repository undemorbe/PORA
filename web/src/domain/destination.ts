/** Куда прислать код: телефон или почта — правила приложения. */

const EMAIL = /^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$/;
const PHONE = /^\+?[1-9]\d{9,14}$/;

export const PRIVACY_URL = 'https://www.termsfeed.com/live/79b76242-cc24-4d5c-8fd6-1319afe8625d';

/** Буквы или @ — значит, вводят почту. */
export const looksLikeEmail = (value: string): boolean => /[@\p{L}]/u.test(value);

/** «89001234567» → «+7 900 123-45-67». Другие страны не трогаем. */
export function formatPhone(value: string): string {
  const digits = value.replace(/\D/g, '');
  if (!/^[78]/.test(digits) || digits.length > 11 || (value.trim().startsWith('+') && digits[0] !== '7')) return value;
  const d = digits.slice(1);
  let result = '+7';
  if (d) result += ` ${d.slice(0, 3)}`;
  if (d.length > 3) result += ` ${d.slice(3, 6)}`;
  if (d.length > 6) result += `-${d.slice(6, 8)}`;
  if (d.length > 8) result += `-${d.slice(8)}`;
  return result;
}

/** Адрес для сервера или null, если ввели не то. */
export function parseDestination(value: string): string | null {
  const text = value.trim();
  if (looksLikeEmail(text)) return EMAIL.test(text) ? text : null;
  const phone = formatPhone(text).replace(/[\s\-()]/g, '');
  return PHONE.test(phone) ? phone : null;
}
