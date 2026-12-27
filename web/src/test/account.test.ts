import { flushPromises } from '@vue/test-utils';
import { hasSession } from '../api/client';
import PasswordSettingsPage from '../pages/PasswordSettingsPage.vue';
import SettingsPage from '../pages/SettingsPage.vue';
import { question, toast } from '../ui/feedback';
import { backend, open, signIn } from './helpers';

beforeEach(() => {
  signIn();
  toast.value = null;
  vi.stubGlobal('WebSocket', class { close() {} });
});
afterEach(() => question.value?.resolve({ ok: false, skip: false }));

const answer = async (ok: boolean) => {
  question.value!.resolve({ ok, skip: false });
  await flushPromises();
};

/** Сервер, который считает запросы на удаление аккаунта. */
function deletions() {
  const remove = vi.fn(() => ({}));
  backend({ 'DELETE /user/me': remove });
  return remove;
}

describe('удаление аккаунта', () => {
  it('спрашивает дважды и объясняет, что есть 7 дней', async () => {
    const remove = deletions();
    const page = await open(SettingsPage, '/settings');
    await page.find('button.danger').trigger('click');
    expect(question.value!.body).toContain('7 дней');
    expect(question.value!.body).toContain('войдите');
    const first = question.value!.title;
    await answer(true);
    expect(question.value!.title).not.toBe(first);
    expect(remove).not.toHaveBeenCalled();
    await answer(true);
    expect(remove).toHaveBeenCalledTimes(1);
    expect(hasSession()).toBe(false);
    expect(toast.value!.text).toContain('7 дней');
    page.unmount();
  });

  it.each([{ answers: [false] }, { answers: [true, false] }])('отказ на любом шаге ничего не удаляет: $answers', async ({ answers }) => {
    const remove = deletions();
    const page = await open(SettingsPage, '/settings');
    await page.find('button.danger').trigger('click');
    for (const ok of answers) await answer(ok);
    expect(question.value).toBeNull();
    expect(remove).not.toHaveBeenCalled();
    expect(hasSession()).toBe(true);
    page.unmount();
  });
});

it.each([
  { providers: ['telegram'], linked: true },
  { providers: [], linked: false },
])('привязанный Telegram выделен: $linked', async ({ providers, linked }) => {
  backend({
    'GET /authorize/social/providers': () => ({ providers: ['telegram'] }),
    'GET /authorize/password': () => ({ login: 'boris' }),
    'GET /authorize/social/links': () => ({ providers }),
  });
  const page = await open(PasswordSettingsPage, '/settings/password');
  const card = page.find('[data-telegram]');
  expect(card.classes('linked')).toBe(linked);
  expect(card.find('.badge').exists()).toBe(linked);
  if (linked) expect(card.find('.badge').text()).toBe('Привязан');
  page.unmount();
});
