import { flushPromises, mount } from '@vue/test-utils';
import { clearTokens, hasSession } from '../api/client';
import type { Item } from '../api/types';
import { markSeen } from '../domain/hints';
import { requestIcon, resetIcons } from '../domain/productIcons';
import HelpPage from '../pages/HelpPage.vue';
import InsightsPage from '../pages/InsightsPage.vue';
import ListPage from '../pages/ListPage.vue';
import ListsPage from '../pages/ListsPage.vue';
import PasswordLoginPage from '../pages/PasswordLoginPage.vue';
import PasswordSettingsPage from '../pages/PasswordSettingsPage.vue';
import PoraPage from '../pages/PoraPage.vue';
import PremiumPage from '../pages/PremiumPage.vue';
import RecipePage from '../pages/RecipePage.vue';
import ShopPage from '../pages/ShopPage.vue';
import WeekMenuPage from '../pages/WeekMenuPage.vue';
import { router } from '../router';
import { toast } from '../ui/feedback';
import SupportSheet from '../ui/SupportSheet.vue';
import { backend, item, open, signIn } from './helpers';

beforeEach(() => {
  signIn();
  resetIcons();
  toast.value = null;
});
afterEach(() => {
  vi.useRealTimers();
  document.body.innerHTML = '';
});

const list = (...items: Item[]) => ({ id: 'l', name: 'Дом', sections: [{ name: 'Разное', items }] });
const tokens = { status: 'registered', 'access-token': 'a', 'refresh-token': 'r' };
const refusal = (status: number, code: string) => new Response(JSON.stringify({ code }), { status });
const subscription = { premium: true, state: 'active', 'auto-renewing': false, 'lists-used': 1, 'lists-limit': null };

const plans = [
  { code: 'solo', name: 'Solo', 'ai-requests': 180, 'week-menu': false, insights: false, members: 1 },
  { code: 'plus', name: 'Plus', 'ai-requests': 900, 'week-menu': true, insights: true, members: 1 },
  { code: 'family', name: 'Family', 'ai-requests': 2700, 'week-menu': true, insights: true, members: 6 },
];

describe('вход по паролю', () => {
  it('объясняет ошибки и пускает на нужную страницу', async () => {
    clearTokens();
    vi.stubGlobal('WebSocket', class { close() {} });
    let wrong = true;
    const calls = backend({ 'POST /authorize/login': () => (wrong ? refusal(401, 'INVALID_CREDENTIALS') : tokens) });
    const page = await open(PasswordLoginPage, '/login/password?next=/join/abc');
    const submit = async () => {
      await page.find('form').trigger('submit');
      await flushPromises();
    };
    await submit();
    expect(page.findAll('[role=alert]')).toHaveLength(2);
    expect(calls).toHaveLength(0);
    await page.find('[autocomplete=username]').setValue(' bo ris');
    await page.find('[autocomplete=current-password]').setValue('test-word');
    await submit();
    expect(page.find('[role=alert]').text()).toBe('Неверный логин или пароль');
    expect(calls[0]!.body).toEqual({ login: 'boris', password: 'test-word', client: 'web' });
    wrong = false;
    await submit();
    await vi.waitFor(() => expect(router.currentRoute.value.path).toBe('/join/abc'));
    page.unmount();
  });

  it('после регистрации спрашивает имя', async () => {
    clearTokens();
    let taken = true;
    const calls = backend({ 'POST /authorize/register': () => (taken ? refusal(409, 'LOGIN_TAKEN') : { ...tokens, status: 'notRegistered' }) });
    const page = await open(PasswordLoginPage, '/login/password');
    await page.find('button.text').trigger('click');
    await page.find('[autocomplete=username]').setValue('boris');
    await page.find('[autocomplete=new-password]').setValue('short');
    await page.find('form').trigger('submit');
    expect(calls).toHaveLength(0);
    await page.find('[autocomplete=new-password]').setValue('test-word');
    await page.find('form').trigger('submit');
    await flushPromises();
    expect(page.find('[role=alert]').text()).toContain('занят');
    taken = false;
    await page.find('form').trigger('submit');
    await vi.waitFor(() => expect(router.currentRoute.value.name).toBe('UserCreateProfileRoute'));
    page.unmount();
  });

  it('смена пароля требует текущий и оставляет в аккаунте', async () => {
    const calls = backend({
      'GET /authorize/password': () => ({ login: 'boris' }),
      'PUT /authorize/password': (body: { 'current-password': string }) => (body['current-password'] === 'old-word-1' ? {} : refusal(400, 'INVALID_CREDENTIALS')),
      'POST /authorize/login': () => tokens,
    });
    const page = await open(PasswordSettingsPage, '/settings/password');
    await page.find('[autocomplete=new-password]').setValue('new-word-1');
    await page.find('[autocomplete=current-password]').setValue('wrong');
    await page.find('form').trigger('submit');
    await flushPromises();
    expect(page.find('[role=alert]').exists()).toBe(true);
    expect(hasSession()).toBe(true);
    await page.find('[autocomplete=current-password]').setValue('old-word-1');
    await page.find('form').trigger('submit');
    await vi.waitFor(() => expect(router.currentRoute.value.path).toBe('/settings'));
    expect(calls.find((c) => c.key === 'POST /authorize/login')!.body).toEqual({ login: 'boris', password: 'new-word-1', client: 'web' });
    page.unmount();
  });
});

it('зовёт семью в магазин только из общего списка', async () => {
  let answer: unknown;
  let members = [{ id: 'm', name: 'Аня' }, { id: 'n', name: 'Олег' }];
  backend({
    'GET /lists/l': () => list(),
    'GET /user/groups': () => ({ families: [{ id: 'f', name: 'Дом', owner: members[0], members, lists: [{ id: 'l', name: 'Дом', sections: null, items: [] }] }], 'personal-lists': null }),
    'POST /lists/l/shopping-trip': () => answer,
  });
  const page = await open(ListPage, '/lists/l', { id: 'l' });
  const said: (string | undefined)[] = [];
  for (const next of [{ notified: 1 }, { notified: 0 }, refusal(429, 'TOO_MANY')]) {
    answer = next;
    await page.find('.call').trigger('click');
    await flushPromises();
    said.push(toast.value?.text);
  }
  expect(new Set(said).size).toBe(3);
  expect(said).not.toContain(undefined);
  page.unmount();
  members = members.slice(0, 1);
  const alone = await open(ListPage, '/lists/l', { id: 'l' });
  expect(alone.find('.call').exists()).toBe(false);
  alone.unmount();
});

it('«В магазине» сообщает, что добавили другие', async () => {
  const items = [item('1'), item('2')];
  backend({ 'GET /lists/l': () => list(...items), 'PATCH /items/1/bought': () => ({}) });
  const page = await open(ShopPage, '/lists/l/shop', { id: 'l' });
  expect(page.find('.added').text()).toBe('');
  items.push(item('3', { name: 'Сыр' }));
  document.dispatchEvent(new Event('visibilitychange'));
  await vi.waitFor(() => expect(page.find('.added').text()).toContain('Сыр'));
  await page.find('.take').trigger('click');
  expect(page.find('.added').text()).toBe('');
  page.unmount();
});

it('подсказки показываются один раз, повтор — в справке', async () => {
  backend({ 'GET /user/groups': () => ({ families: null, 'personal-lists': [{ id: 'l', name: 'Дом', sections: null, items: [] }] }) });
  const visit = async () => {
    // Часы не трогаем: Vue не замечает кликов «из прошлого».
    vi.useFakeTimers({ toFake: ['setTimeout', 'clearTimeout'] });
    const page = await open(ListsPage, '/');
    await vi.advanceTimersByTimeAsync(1000);
    vi.useRealTimers();
    return page;
  };
  const page = await visit();
  for (const buttons of [2, 2, 1]) {
    expect(page.findAll('.tour button')).toHaveLength(buttons);
    await page.find('.tour .primary').trigger('click');
    await flushPromises();
  }
  expect(page.find('.tour').exists()).toBe(false);
  page.unmount();

  const again = await visit();
  expect(again.find('.tour').exists()).toBe(false);
  again.unmount();

  const help = await open(HelpPage, '/settings/help');
  expect(help.findAll('details')).toHaveLength(9);
  await help.find('button.line').trigger('click');
  help.unmount();
  const replayed = await visit();
  expect(replayed.find('.tour').exists()).toBe(true);
  replayed.unmount();
});

describe('подсказки экранов', () => {
  /** Проходит подсказки до конца и возвращает их заголовки. */
  async function walk(...args: Parameters<typeof open>): Promise<string[]> {
    vi.useFakeTimers({ toFake: ['setTimeout', 'clearTimeout'] });
    const page = await open(...args);
    await vi.advanceTimersByTimeAsync(1000);
    vi.useRealTimers();
    const titles: string[] = [];
    while (page.find('.tour').exists()) {
      titles.push(page.find('#hint-title').text());
      await page.find('.tour .primary').trigger('click');
      await flushPromises();
    }
    page.unmount();
    return titles;
  }

  it('список показывает импорт рецепта и тем, кто остальное уже видел', async () => {
    backend({ 'GET /lists/l': () => list(item('1')) });
    const visit = () => walk(ListPage, '/lists/l', { id: 'l' });
    const all = await visit();
    expect(all).toHaveLength(5);
    expect(all.at(-1)).toBe('Товары из рецепта');
    expect(await visit()).toEqual([]);
    localStorage.clear();
    signIn();
    markSeen('list');
    expect(await visit()).toEqual(['Товары из рецепта']);
  });

  it('«В магазине» объясняет обе кнопки', async () => {
    backend({ 'GET /lists/l': () => list(item('1'), item('2')) });
    expect(await walk(ShopPage, '/lists/l/shop', { id: 'l' })).toEqual(['Взяли товар?', 'Ещё не дошли до полки?']);
  });

  it('вкладка Pora показывает, что на ней есть', async () => {
    backend({ 'GET /user/statistics/popular-products': () => ({ items: [] }) });
    expect(await walk(PoraPage, '/pora')).toEqual(['Что скоро закончится', 'Инсайты', 'Меню на неделю', 'Помощник']);
  });
});

describe('картинки незнакомых товаров', () => {
  it('спрашивает сервер один раз и только про незнакомое', async () => {
    const calls = backend({ 'POST /ai/icon': () => ({ icon: 'bag', section: 'Разное' }) });
    ['Бубумбра', 'бубумбра ', 'Молоко', '12345', 'ж'.repeat(101)].forEach(requestIcon);
    await flushPromises();
    requestIcon('Бубумбра');
    await flushPromises();
    expect(calls).toEqual([{ key: 'POST /ai/icon', body: { name: 'Бубумбра' } }]);
  });

  it('после сбоя делает паузу', async () => {
    const calls = backend({});
    requestIcon('Тырмыр');
    requestIcon('Дрынзик');
    await flushPromises();
    requestIcon('Дрынзик');
    await flushPromises();
    expect(calls).toHaveLength(1);
  });

  it('без входа не спрашивает', async () => {
    clearTokens();
    const calls = backend({});
    requestIcon('Шмякодявка');
    await flushPromises();
    expect(calls).toHaveLength(0);
  });
});

describe('инсайты', () => {
  it('без Premium ведут на страницу подписки', async () => {
    backend({ 'GET /subscription': () => ({ ...subscription, premium: false }) });
    const page = await open(InsightsPage, '/insights');
    await vi.waitFor(() => expect(router.currentRoute.value.fullPath).toBe('/premium?from=insights'));
    expect(page.find('.chip').exists()).toBe(false);
    page.unmount();
  });

  it('тариф без инсайтов ведёт на страницу подписки и объясняет почему', async () => {
    backend({
      'GET /subscription': () => ({ ...subscription, 'plan-name': 'Solo', insights: false, 'week-menu': false }),
      'GET /subscription/plans': () => ({ plans }),
    });
    const page = await open(InsightsPage, '/insights');
    await vi.waitFor(() => expect(router.currentRoute.value.fullPath).toBe('/premium?from=insights'));
    page.unmount();
    const premium = await open(PremiumPage, '/premium?from=insights');
    expect(premium.text()).toContain('не входит в ваш тариф');
    expect(premium.text()).toContain('Только в тарифах: Plus, Family');
    premium.unmount();
  });

  it('с Premium показывают статистику', async () => {
    backend({ 'GET /subscription': () => subscription });
    const page = await open(InsightsPage, '/insights');
    await vi.waitFor(() => expect(page.findAll('.tiles').length).toBeGreaterThan(0));
    expect(router.currentRoute.value.fullPath).toBe('/insights');
    page.unmount();
  });
});

describe('меню на неделю', () => {
  const meal = (day: number, type: string) => `${day}|${type}|Каша|300|рис=80 g;молоко=200 ml`;

  it('без Premium ведёт на страницу подписки', async () => {
    backend({ 'GET /subscription': () => ({ ...subscription, premium: false }) });
    const page = await open(WeekMenuPage, '/pora/menu');
    await vi.waitFor(() => expect(router.currentRoute.value.fullPath).toBe('/premium?from=week_menu'));
    page.unmount();
  });

  it('тариф без меню ведёт на страницу подписки', async () => {
    backend({ 'GET /subscription': () => ({ ...subscription, 'week-menu': false }) });
    const page = await open(WeekMenuPage, '/pora/menu');
    await vi.waitFor(() => expect(router.currentRoute.value.fullPath).toBe('/premium?from=week_menu'));
    page.unmount();
  });

  it('хранится в браузере, считает порции и добавляет недостающее в список', async () => {
    localStorage.setItem('pora-account-week-menu', JSON.stringify({ servings: 2, meals: [meal(1, 'breakfast'), meal(2, 'lunch')] }));
    const calls = backend({
      'GET /subscription': () => subscription,
      'GET /user/groups': () => ({ families: null, 'personal-lists': [{ id: 'l', name: 'Дом', sections: null, items: [] }] }),
      'GET /user/statistics/products': () => ({ items: [item('1', { name: 'Молоко', quantity: 9, unit: 'л' })] }),
      'POST /lists/l/item': () => ({}),
    });
    const page = await open(WeekMenuPage, '/pora/menu');
    // Рис купить, молоко уже есть.
    await vi.waitFor(() => expect(page.findAll<HTMLInputElement>('input[type=checkbox]').map((b) => b.element.checked)).toEqual([true, false]));
    expect(page.findAll('h2').map((h) => h.text()).slice(0, 2)).toEqual(['Понедельник', 'Вторник']);
    await page.findAll('.soft')[1]!.trigger('click');
    expect(page.find('.meal').text()).toContain('рис 240 г');
    await vi.waitFor(() => expect(page.find('.line').text()).toContain('480'));
    await page.find('.cta button').trigger('click');
    await flushPromises();
    [...document.querySelectorAll<HTMLButtonElement>('dialog button')].find((b) => b.textContent!.includes('Дом'))!.click();
    await vi.waitFor(() => expect(calls.some((c) => c.key === 'POST /lists/l/item')).toBe(true));
    expect(calls.filter((c) => c.key === 'POST /lists/l/item').map((c) => c.body)).toEqual([expect.objectContaining({ name: 'рис', quantity: 480, unit: 'г' })]);
    expect(JSON.parse(localStorage.getItem('pora-account-week-menu')!).servings).toBe(3);
    page.unmount();
  });

  it('при сбое оставляет готовое и предлагает продолжить', async () => {
    let asked = 0;
    backend({
      'GET /subscription': () => subscription,
      'POST /ai/chat/completions': (body: { messages: { content: string }[] }) => {
        if (asked++) return refusal(429, 'AI_LIMIT_REACHED');
        const slots = [...body.messages[1]!.content.split('\n')[0]!.matchAll(/(\d) (breakfast|lunch|dinner)/g)];
        return { choices: [{ message: { content: slots.map(([, day, type]) => meal(Number(day), type!)).join('\n') } }] };
      },
    });
    const page = await open(WeekMenuPage, '/pora/menu');
    await page.find('form').trigger('submit');
    await vi.waitFor(() => expect(page.find('[role=alert]').exists()).toBe(true));
    expect(page.findAll('.meal').length).toBeGreaterThan(0);
    expect(page.find('form .primary').text()).toBe('Продолжить');
    page.unmount();
  });
});

describe('Импорт рецепта', () => {
  it('без Premium ведёт на страницу подписки', async () => {
    backend({ 'GET /subscription': () => ({ ...subscription, premium: false }) });
    const page = await open(RecipePage, '/lists/l/recipe', { id: 'l' });
    await vi.waitFor(() => expect(router.currentRoute.value.fullPath).toBe('/premium?from=recipe_import'));
    page.unmount();
  });

  it('с Premium открывает поле для ссылки', async () => {
    backend({ 'GET /subscription': () => subscription });
    const page = await open(RecipePage, '/lists/l/recipe', { id: 'l' });
    await vi.waitFor(() => expect(page.find('input.field').exists()).toBe(true));
    page.unmount();
  });
});

it('Premium показывает тарифы, а с подпиской — остаток AI', async () => {
  let current: object = { ...subscription, premium: false, 'lists-limit': 3 };
  backend({ 'GET /subscription': () => current, 'GET /subscription/plans': () => ({ plans }) });
  const free = await open(PremiumPage, '/premium');
  expect(free.text()).toContain('Plus');
  expect(free.text()).toContain('900');
  expect(free.text()).toContain('до 6 человек');
  free.unmount();
  current = { ...subscription, 'plan-name': 'Family', 'ai-budget-left': 40, provider: 'google_play', shared: true };
  const paid = await open(PremiumPage, '/premium');
  expect(paid.text()).toContain('Family');
  expect(paid.text()).toContain('40');
  expect(paid.text()).not.toContain('900');
  expect(paid.text()).toContain('Подписку оформил участник вашей семьи');
  expect(paid.text()).not.toContain('Управлять в Google Play');
  paid.unmount();
});

it('обращение в поддержку уходит с выбранной темой', async () => {
  const calls = backend({ 'POST /help/message': () => ({}) });
  const sheet = mount(SupportSheet, { attachTo: document.body });
  await sheet.findAll('.chip')[1]!.trigger('click');
  await sheet.find('textarea').setValue('Хочу виджет');
  await sheet.find('form').trigger('submit');
  await flushPromises();
  expect(calls[0]!.body).toEqual({ title: 'Feature idea', message: 'Хочу виджет' });
  sheet.unmount();
});
