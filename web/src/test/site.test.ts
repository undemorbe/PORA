import { flushPromises } from '@vue/test-utils';
import { clearTokens } from '../api/client';
import { loadContent } from '../content';
import { SUPPORT_EMAIL } from '../content/contacts';
import { locales, setLocale, type Locale } from '../i18n';
import LandingPage from '../pages/LandingPage.vue';
import LegalPage from '../pages/LegalPage.vue';
import SupportPage from '../pages/SupportPage.vue';
import { router } from '../router';
import { backend, open, signIn } from './helpers';

afterEach(() => (document.body.innerHTML = ''));

describe('публичные страницы', () => {
  it('гость на главной видит лендинг, вошедший — списки', async () => {
    clearTokens();
    await router.push('/settings');
    expect(router.currentRoute.value.name).toBe('AuthRoute');
    await router.push('/');
    expect(router.currentRoute.value.name).toBe('LandingRoute');
    signIn();
    await router.push('/');
    expect(router.currentRoute.value.name).toBe('GroupsRoute');
  });

  it.each(['/about', '/privacy', '/terms', '/rights', '/support'])('%s открывается без входа', async (path) => {
    clearTokens();
    await router.push(path);
    expect(router.currentRoute.value.path).toBe(path);
  });

  it('все юридические тексты есть на каждом языке целиком', async () => {
    const ru = await loadContent('ru');
    for (const code of Object.keys(locales) as Locale[]) {
      const content = await loadContent(code);
      for (const name of ['privacy', 'terms', 'rights'] as const) {
        expect(content[name].sections.map((s) => [s.body.length, s.list?.length]), `${code}/${name}`).toEqual(ru[name].sections.map((s) => [s.body.length, s.list?.length]));
      }
      expect(content.support.faq).toHaveLength(ru.support.faq.length);
      expect(content.landing.demo.items).toHaveLength(ru.landing.demo.items.length);
      expect(JSON.stringify(content)).toContain(SUPPORT_EMAIL);
    }
  });
});

describe('лендинг', () => {
  it('зовёт войти, а в подвале — права, документы и студия', async () => {
    clearTokens();
    const page = await open(LandingPage, '/about');
    await vi.waitFor(() => expect(page.find('h1').exists()).toBe(true));
    expect(page.find('.hero a.btn').attributes('href')).toBe('/login');
    const links = page.findAll('footer a').map((a) => a.attributes('href'));
    expect(links).toEqual(expect.arrayContaining(['/privacy', '/terms', '/rights', '/support', 'https://milo-studio.org']));
    expect(page.find('footer').text()).toContain('milo-studio.org');
    expect(page.find('footer').text()).toContain('Boris Stankov');
    page.unmount();
  });

  it('пробный список вычёркивает и начинается заново', async () => {
    const page = await open(LandingPage, '/about');
    await vi.waitFor(() => expect(page.find('.demo li button').exists()).toBe(true));
    const tiles = () => page.findAll('.demo li button');
    await tiles()[0]!.trigger('click');
    expect(tiles()[0]!.attributes('aria-pressed')).toBe('true');
    expect(page.find('.demo').text()).toContain(`осталось ${tiles().length - 1}`);
    for (const tile of tiles().slice(1)) await tile.trigger('click');
    expect(page.find('.demo').text()).toContain('Всё куплено');
    await page.find('.demo .again').trigger('click');
    expect(tiles().every((x) => x.attributes('aria-pressed') === 'false')).toBe(true);
    page.unmount();
  });
});

it('юридическая страница меняет язык вместе с сайтом', async () => {
  const page = await open(LegalPage, '/privacy', { doc: 'privacy' });
  await vi.waitFor(() => expect(page.find('h1').text()).toBe('Политика конфиденциальности'));
  await setLocale('en');
  await vi.waitFor(() => expect(page.find('h1').text()).toBe('Privacy Policy'));
  page.unmount();
});

describe('поддержка', () => {
  it('гостю — почта, без формы: сервер принимает письма только из аккаунта', async () => {
    clearTokens();
    const page = await open(SupportPage, '/support');
    await vi.waitFor(() => expect(page.find('h1').exists()).toBe(true));
    expect(page.find(`a[href="mailto:${SUPPORT_EMAIL}"]`).exists()).toBe(true);
    expect(page.find('.write').exists()).toBe(false);
    page.unmount();
  });

  it('вошедший пишет прямо со страницы', async () => {
    signIn();
    const calls = backend({ 'POST /help/message': () => ({}) });
    const page = await open(SupportPage, '/support');
    await vi.waitFor(() => expect(page.find('.write').exists()).toBe(true));
    await page.find('.write').trigger('click');
    await page.find('textarea').setValue('Не приходит код');
    await page.find('dialog form').trigger('submit');
    await flushPromises();
    expect(calls.find(({ key }) => key === 'POST /help/message')!.body).toMatchObject({ message: 'Не приходит код' });
    page.unmount();
  });
});
