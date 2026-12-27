import { beforeEach, describe, expect, it, vi } from 'vitest';
import App from './App.vue';
import { clearTokens, getRefresh, setTokens } from './api/tokens';
import { restoreSession, session } from './session';
import { click, mockApi, render, submit, type } from './test-utils';

const CODE = 'POST /api/admin/auth/code';
const VERIFY = 'POST /api/admin/auth/verify';
const TOTP = 'POST /api/admin/auth/totp';
const ME = 'GET /api/admin/me';
const tokens = { 'access-token': 'a', 'refresh-token': 'r' };
const me = { id: '1', name: 'A', surname: 'B', email: 'admin@example.com' };

async function toSecondFactor(): Promise<HTMLElement> {
  const root = await render(App);
  type(root, 'input[type=email]', 'admin@example.com');
  submit(root);
  await vi.waitFor(() => expect(root.textContent).toContain('Код из письма или Telegram'));
  type(root, 'input[autocomplete=one-time-code]', '111111');
  submit(root);
  await vi.waitFor(() => expect(root.textContent).toContain('Код из приложения'));
  return root;
}

beforeEach(async () => {
  clearTokens();
  await restoreSession();
});

describe('вход', () => {
  it('первый вход показывает QR и не пускает дальше, пока не сохранены резервные коды', async () => {
    mockApi({
      [CODE]: [200, {}],
      [VERIFY]: [200, { challenge: 'c', secret: 'ABC234', 'setup-url': 'otpauth://totp/Pora?secret=ABC234' }],
      [TOTP]: [200, { ...tokens, 'recovery-codes': ['AAAA-BBBB'] }],
      [ME]: [200, me],
    });
    const root = await toSecondFactor();
    expect(root.querySelector('svg.qr path')?.getAttribute('d')).toContain('M');
    expect(root.textContent).toContain('ABC234');

    type(root, 'input[autocomplete=one-time-code]', '222222');
    submit(root);
    await vi.waitFor(() => expect(root.textContent).toContain('AAAA-BBBB'));
    expect(session.status).toBe('signedOut');

    click(root, 'Коды сохранены');
    await vi.waitFor(() => expect(root.textContent).toContain('Выйти'));
    expect(getRefresh()).toBe('r');
  });

  it('неверный код и истёкшее время объясняются по-разному', async () => {
    const routes: Record<string, [number, unknown]> = {
      [CODE]: [200, {}],
      [VERIFY]: [200, { challenge: 'c' }],
      [TOTP]: [400, { code: 'OTP_INCORRECT', message: '' }],
    };
    mockApi(routes);
    const root = await toSecondFactor();
    expect(root.querySelector('svg.qr')).toBeNull();

    submit(root);
    await vi.waitFor(() => expect(root.textContent).toContain('Неверный код'));
    expect(root.textContent).toContain('Код из приложения');

    routes[TOTP] = [400, { code: 'OTP_EXPIRED', message: '' }];
    submit(root);
    await vi.waitFor(() => expect(root.textContent).toContain('Время на вход вышло'));
    expect(root.textContent).toContain('Получить код');
  });
});

describe('сессия', () => {
  it('сбой сервера не разлогинивает, отзыв прав закрывает доступ', async () => {
    setTokens('a', 'r');
    const routes: Record<string, [number, unknown]> = { [ME]: [500, {}] };
    mockApi(routes);
    const root = await render(App);
    await restoreSession();
    await vi.waitFor(() => expect(root.textContent).toContain('Сервер не отвечает'));
    expect(getRefresh()).toBe('r');

    routes[ME] = [403, { code: 'FORBIDDEN', message: '' }];
    click(root, 'Повторить');
    await vi.waitFor(() => expect(root.textContent).toContain('Нет доступа'));
  });
});
