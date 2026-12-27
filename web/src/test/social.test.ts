import { flushPromises } from '@vue/test-utils';
import { clearTokens, hasSession } from '../api/client';
import { ATTEMPT_KEY, browser } from '../domain/socialAuth';
import LoginPage from '../pages/LoginPage.vue';
import PasswordLoginPage from '../pages/PasswordLoginPage.vue';
import PasswordSettingsPage from '../pages/PasswordSettingsPage.vue';
import SocialAuthPage from '../pages/SocialAuthPage.vue';
import { router } from '../router';
import { backend, open, signIn } from './helpers';

const tokens = { status: 'registered', 'access-token': 'a', 'refresh-token': 'r' };
const started = { secret: 's', url: 'https://provider.test/start', 'expires-in': 600 };
const refusal = (status: number, code: string) => Response.json({ code, message: code }, { status });
const all = { 'GET /authorize/social/providers': () => ({ providers: ['apple', 'google', 'telegram', 'unknown'] }) };

/** Google и Apple возвращают длинный код, а не шесть цифр, как бот. */
const longCode = 'q7Vb-2mXw_9KcLr4TzYp0NsEuHj3GdFa6BiQo8WtRvM';

const pending = (fields: Record<string, unknown> = {}) =>
  localStorage.setItem(ATTEMPT_KEY, JSON.stringify({ provider: 'telegram', purpose: 'sign-in', secret: 's', url: started.url, expiresAt: Date.now() + 60_000, next: '/', ...fields }));
const path = () => router.currentRoute.value.path;

beforeEach(() => {
  clearTokens();
  localStorage.removeItem(ATTEMPT_KEY);
  vi.stubGlobal('WebSocket', class { close() {} });
});

describe('кнопки входа', () => {
  it('видны только для включённых способов', async () => {
    backend({});
    const old = await open(LoginPage, '/login');
    expect(old.findAll('[data-provider]')).toHaveLength(0);
    old.unmount();

    backend(all);
    const page = await open(LoginPage, '/login');
    expect(page.findAll('[data-provider]').map((b) => b.attributes('aria-label'))).toEqual(['Вход через Telegram', 'Вход через Google', 'Вход через Apple']);
    page.unmount();
  });

  it('Google открывается сразу, Telegram ждёт код на сайте', async () => {
    const leave = vi.spyOn(browser, 'leave').mockImplementation(() => undefined);
    const calls = backend({ ...all, 'POST /authorize/social/start': () => started });
    const page = await open(LoginPage, '/login?next=/join/abc');
    await page.find('[data-provider=google]').trigger('click');
    await flushPromises();
    expect(calls.at(-1)!.body).toEqual({ provider: 'google', purpose: 'sign-in', client: 'web' });
    expect(leave).toHaveBeenCalledWith(started.url);
    expect(JSON.parse(localStorage.getItem(ATTEMPT_KEY)!)).toMatchObject({ provider: 'google', secret: 's', next: '/join/abc' });

    await page.find('[data-provider=telegram]').trigger('click');
    await vi.waitFor(() => expect(path()).toBe('/login/return'));
    expect(leave).toHaveBeenCalledTimes(1);
    page.unmount();
  });

  it('сбой сервера объясняется', async () => {
    backend({ ...all, 'POST /authorize/social/start': () => refusal(503, 'SOCIAL_UNAVAILABLE') });
    const page = await open(LoginPage, '/login');
    await page.find('[data-provider=apple]').trigger('click');
    await flushPromises();
    expect(page.find('[role=alert]').text()).toBe('Этот способ входа сейчас недоступен');
    expect(localStorage.getItem(ATTEMPT_KEY)).toBeNull();
    page.unmount();
  });
});

describe('возврат от провайдера', () => {
  it('завершает вход и убирает код из адреса', async () => {
    pending({ provider: 'google', next: '/join/abc' });
    const calls = backend({ 'POST /authorize/social/complete': () => tokens });
    const page = await open(SocialAuthPage, `/login/return#code=${longCode}`);
    await vi.waitFor(() => expect(path()).toBe('/join/abc'));
    expect(calls.find((c) => c.key === 'POST /authorize/social/complete')!.body).toEqual({ secret: 's', code: longCode });
    expect(router.currentRoute.value.hash).toBe('');
    expect(hasSession()).toBe(true);
    expect(localStorage.getItem(ATTEMPT_KEY)).toBeNull();
    page.unmount();
  });

  it('нового пользователя спрашивает об имени', async () => {
    pending({ next: '/join/abc' });
    backend({ 'POST /authorize/social/complete': () => ({ ...tokens, status: 'notRegistered' }) });
    const page = await open(SocialAuthPage, '/login/return#code=123456');
    await vi.waitFor(() => expect(router.currentRoute.value.name).toBe('UserCreateProfileRoute'));
    expect(router.currentRoute.value.query.next).toBe('/join/abc');
    page.unmount();
  });

  it('в чужом браузере показывает код и никого не пускает', async () => {
    const calls = backend({});
    const page = await open(SocialAuthPage, '/login/return#code=123456');
    expect(page.find('output').text()).toBe('123456');
    expect(calls).toHaveLength(0);
    expect(hasSession()).toBe(false);
    page.unmount();
  });

  it('длинный код без начатого входа не показывает: ввести его негде', async () => {
    const calls = backend({});
    const page = await open(SocialAuthPage, `/login/return#code=${longCode}`);
    await vi.waitFor(() => expect(path()).toBe('/login'));
    expect(page.find('output').exists()).toBe(false);
    expect(calls).toHaveLength(0);
    page.unmount();
  });

  it('после отмены предлагает вернуться', async () => {
    pending({ provider: 'apple' });
    backend({});
    const page = await open(SocialAuthPage, '/login/return#error=cancelled');
    expect(page.find('[role=alert]').text()).toBe('Вход отменён');
    expect(localStorage.getItem(ATTEMPT_KEY)).toBeNull();
    page.unmount();
  });

  it('без начатого или с просроченным входом ведёт ко входу', async () => {
    pending({ expiresAt: Date.now() - 1 });
    backend({});
    const page = await open(SocialAuthPage, '/login/return');
    await vi.waitFor(() => expect(path()).toBe('/login'));
    page.unmount();
  });
});

it('код бота вводится вручную; неверный можно исправить', async () => {
  pending();
  let wrong = true;
  backend({ 'POST /authorize/social/complete': () => (wrong ? refusal(400, 'SOCIAL_CODE_INVALID') : tokens) });
  const page = await open(SocialAuthPage, '/login/return');
  expect(page.find('a[target=_blank]').attributes('href')).toBe(started.url);
  await page.find('input.code').setValue('000000');
  await flushPromises();
  expect(page.find('[role=alert]').text()).toContain('Код неверный');
  wrong = false;
  await page.find('input.code').setValue('12a3456');
  await vi.waitFor(() => expect(path()).toBe('/'));
  page.unmount();
});

it('забытый пароль меняется через Telegram', async () => {
  const calls = backend({ ...all, 'POST /authorize/social/start': () => started, 'POST /authorize/social/recover': () => tokens });
  const login = await open(PasswordLoginPage, '/login/password');
  await login.find('[data-recover]').trigger('click');
  await vi.waitFor(() => expect(path()).toBe('/login/return'));
  expect(calls.at(-1)!.body).toEqual({ provider: 'telegram', purpose: 'recover', client: 'web' });
  login.unmount();

  const page = await open(SocialAuthPage, '/login/return#code=123456');
  expect((page.find('input.code').element as HTMLInputElement).value).toBe('123456');
  await page.find('form').trigger('submit');
  expect(calls.some((c) => c.key === 'POST /authorize/social/recover')).toBe(false);
  await page.find('[autocomplete=new-password]').setValue('new-word-1');
  await page.find('form').trigger('submit');
  await vi.waitFor(() => expect(path()).toBe('/'));
  expect(calls.find((c) => c.key === 'POST /authorize/social/recover')!.body).toEqual({ secret: 's', code: '123456', password: 'new-word-1' });
  page.unmount();
});

it('привязка Telegram требует текущий пароль', async () => {
  signIn();
  let wrong = true;
  const calls = backend({
    ...all,
    'GET /authorize/password': () => ({ login: 'boris' }),
    'GET /authorize/social/links': () => ({ providers: [] }),
    'POST /authorize/social/link': () => (wrong ? refusal(400, 'INVALID_CREDENTIALS') : started),
    'POST /authorize/social/link/complete': () => ({}),
  });
  const settings = await open(PasswordSettingsPage, '/settings/password');
  const form = settings.find('[data-telegram]');
  await form.trigger('submit');
  expect(form.find('[role=alert]').exists()).toBe(true);
  await form.find('[autocomplete=current-password]').setValue('old-word-1');
  await form.trigger('submit');
  await flushPromises();
  expect(form.find('[role=alert]').text()).toBeTruthy();
  wrong = false;
  await form.trigger('submit');
  await vi.waitFor(() => expect(path()).toBe('/login/return'));
  expect(calls.at(-1)!.body).toEqual({ provider: 'telegram', client: 'web', 'current-password': 'old-word-1' });
  settings.unmount();

  const page = await open(SocialAuthPage, '/login/return#code=123456');
  await vi.waitFor(() => expect(path()).toBe('/settings/password'));
  expect(calls.find((c) => c.key === 'POST /authorize/social/link/complete')!.body).toEqual({ secret: 's', code: '123456' });
  page.unmount();
});
