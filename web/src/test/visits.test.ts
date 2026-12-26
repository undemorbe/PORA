import { flushPromises } from '@vue/test-utils';
import { pora } from '../api/pora';
import { trackGuestPage } from '../api/visits';
import { captureAttribution, signUpAttribution } from '../domain/attribution';
import { clearAccountData } from '../domain/storage';
import { backend, signIn } from './helpers';

const HOME = 'https://pora.test';
const tokens = { 'access-token': 'a', 'refresh-token': 'r', status: 'OK' };

type Visit = { name: string; props: Record<string, unknown>; platform: string };
const sent = (calls: { key: string; body: unknown }[]) =>
  calls.filter((c) => c.key === 'POST /visits').flatMap((c) => (c.body as { events: Visit[] }).events);

beforeEach(() => {
  sessionStorage.clear();
  captureAttribution(`${HOME}/`, '');
});
afterEach(() => vi.useRealTimers());

describe('источник перехода', () => {
  it('берёт метки из адреса и запоминает их до регистрации', async () => {
    const calls = backend({ 'POST /authorize/verify-otp': () => tokens, 'POST /authorize/register': () => tokens });
    captureAttribution(`${HOME}/?utm_source=Telegram&utm_medium=post&utm_campaign=%20launch%20&utm_term=&x=1`, 'https://t.me/pora');
    const expected = { utm_source: 'telegram', utm_medium: 'post', utm_campaign: 'launch', referrer: 't.me' };
    expect(signUpAttribution()).toEqual(expected);

    await pora.verifyOtp('a@b.co', '123456');
    await pora.passwordRegister({ login: 'anna', password: 'x' });
    expect(calls.map((c) => (c.body as { attribution: unknown }).attribution)).toEqual([expected, expected]);
  });

  it('без меток запоминает сайт, с которого пришли, но не себя', () => {
    captureAttribution(`${HOME}/about`, `${HOME}/login`);
    expect(signUpAttribution()).toEqual({});
    captureAttribution(`${HOME}/about`, 'https://www.google.com/search?q=secret');
    expect(signUpAttribution()).toEqual({ referrer: 'google.com' });
  });

  it('новые метки заменяют старые, обычный переход — нет', () => {
    captureAttribution(`${HOME}/?utm_source=telegram`, '');
    captureAttribution(`${HOME}/`, 'https://google.com/');
    captureAttribution(`${HOME}/`, '');
    expect(signUpAttribution()).toEqual({ utm_source: 'telegram' });
    captureAttribution(`${HOME}/?utm_source=vk`, '');
    expect(signUpAttribution()).toEqual({ utm_source: 'vk' });
  });

  it('забывает источник через 30 дней и переживает выход из аккаунта', () => {
    vi.useFakeTimers({ now: new Date('2026-12-01T00:00:00Z') });
    captureAttribution(`${HOME}/?utm_source=telegram`, '');
    clearAccountData();
    vi.setSystemTime(new Date('2026-12-30T00:00:00Z'));
    expect(signUpAttribution()).toEqual({ utm_source: 'telegram' });
    vi.setSystemTime(new Date('2027-01-01T00:00:00Z'));
    expect(signUpAttribution()).toEqual({});
  });

  it('не падает на битых данных', () => {
    for (const broken of ['null', '{', '5', '{"at":1}']) {
      localStorage.setItem('pora-attribution', broken);
      expect(signUpAttribution()).toEqual({});
    }
    captureAttribution(`${HOME}/`, 'не адрес');
    expect(signUpAttribution()).toEqual({});
  });
});

describe('гостевые визиты', () => {
  it('считает визит один раз за вкладку, а страницы — каждую', async () => {
    const calls = backend({ 'POST /visits': () => ({}) });
    captureAttribution(`${HOME}/?utm_source=telegram`, '');
    trackGuestPage('LandingRoute');
    trackGuestPage('AuthRoute');
    await flushPromises();

    expect(sent(calls).map((e) => [e.name, e.props])).toEqual([
      ['guest_visit', { page: 'LandingRoute', new: true, utm_source: 'telegram' }],
      ['guest_page_view', { page: 'LandingRoute' }],
      ['guest_page_view', { page: 'AuthRoute' }],
    ]);
    expect(sent(calls).every((e) => e.platform === 'web')).toBe(true);
    // Запрос должен уйти, даже если вкладку сразу закрыли; токена в нём нет.
    const init = vi.mocked(fetch).mock.calls[0]![1]!;
    expect(init.keepalive).toBe(true);
    expect(init.headers).not.toHaveProperty('Authorization');
  });

  it('в новой вкладке посетитель уже не новый', async () => {
    const calls = backend({ 'POST /visits': () => ({}) });
    trackGuestPage('LandingRoute');
    sessionStorage.clear();
    trackGuestPage('LandingRoute');
    await flushPromises();
    expect(sent(calls).filter((e) => e.name === 'guest_visit').map((e) => e.props.new)).toEqual([true, false]);
  });

  it('не считает вошедших и поисковых роботов', async () => {
    const calls = backend({ 'POST /visits': () => ({}) });
    vi.spyOn(navigator, 'userAgent', 'get').mockReturnValue('Mozilla/5.0 (compatible; Googlebot/2.1)');
    trackGuestPage('LandingRoute');
    vi.restoreAllMocks();
    signIn();
    trackGuestPage('GroupsRoute');
    await flushPromises();
    expect(sent(calls)).toEqual([]);
  });

  it('ошибка сервера не мешает сайту', async () => {
    backend({ 'POST /visits': () => new Response('{}', { status: 500 }) });
    trackGuestPage('LandingRoute');
    await flushPromises();
  });
});
