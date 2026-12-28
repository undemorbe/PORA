import { flushPromises, mount } from '@vue/test-utils';
import LoginPage from '../pages/LoginPage.vue';
import PasswordLoginPage from '../pages/PasswordLoginPage.vue';
import AppSheet from '../ui/AppSheet.vue';
import { backend, open } from './helpers';

/** Сервер, который отвечает о способах входа по команде теста. */
function slowProviders() {
  let answer!: (providers: string[]) => void;
  const reply = new Promise<Response>((resolve) => (answer = (providers) => resolve(Response.json({ providers }))));
  backend({ 'GET /authorize/social/providers': () => reply });
  const respond = vi.mocked(fetch).getMockImplementation()!;
  vi.stubGlobal('fetch', vi.fn(async (...args: Parameters<typeof fetch>) => (String(args[0]).endsWith('/social/providers') ? reply : respond(...args))));
  return answer;
}

describe('вход не прыгает', () => {
  it.each([['вход по коду', LoginPage, '/login'], ['вход по паролю', PasswordLoginPage, '/login/password']])('%s: место под кнопки занято до ответа сервера', async (_, component, path) => {
    const answer = slowProviders();
    const page = await open(component, path);
    expect(page.findAll('.waiting').length).toBeGreaterThan(0);
    expect(page.findAll('.waiting button')).toHaveLength(0);
    expect(page.find('[data-provider]').exists()).toBe(false);

    answer(['telegram']);
    await flushPromises();
    expect(page.find('.waiting').exists()).toBe(false);
    expect(page.findAll('[data-provider]')).toHaveLength(1);
    page.unmount();
  });

  it('место убирается, если способов входа нет', async () => {
    const answer = slowProviders();
    const page = await open(PasswordLoginPage, '/login/password');
    answer([]);
    await flushPromises();
    expect(page.find('.waiting').exists()).toBe(false);
    expect(page.find('[data-recover]').exists()).toBe(false);
    page.unmount();
  });
});

describe('окно', () => {
  const sheet = () => mount(AppSheet, { props: { title: 'Окно' }, attachTo: document.body });

  it('без анимаций закрывается сразу', async () => {
    const page = sheet();
    await page.find('header button').trigger('click');
    expect(page.emitted('close')).toHaveLength(1);
    page.unmount();
  });

  it('сначала уезжает, потом закрывается — один раз', async () => {
    let finish!: () => void;
    const finished = new Promise<void>((resolve) => (finish = resolve));
    const cancel = vi.fn();
    const page = sheet();
    Object.assign(page.element, { animate: () => ({ finished, cancel }) });
    await page.find('header button').trigger('click');
    await page.find('header button').trigger('click');
    await flushPromises();
    expect(page.emitted('close')).toBeUndefined();
    finish();
    await flushPromises();
    expect(page.emitted('close')).toHaveLength(1);
    // Страница окно не убрала: оно снова видно.
    expect(cancel).toHaveBeenCalledTimes(2);
    page.unmount();
  });
});
