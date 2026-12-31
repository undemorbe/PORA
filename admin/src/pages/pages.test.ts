import { describe, expect, it, vi } from 'vitest';
import { nextTick } from 'vue';
import { click, mockApi, render, submit, type } from '../test-utils';
import AiPage from './AiPage.vue';
import PushPage from './PushPage.vue';
import SitePage from './SitePage.vue';
import SubscriptionsPage from './SubscriptionsPage.vue';
import UsersPage from './UsersPage.vue';

const usage = { requests: 3, failed: 1, tokens: 1500, users: 2, 'cost-micros': 1650, 'avg-ms': 2000, days: [], models: [], 'top-users': [] };
const setting = (model: string) => ({
  'key-configured': true,
  models: [
    {
      alias: 'pora-chat',
      model,
      default: 'a/old',
      fallbacks: ['b/spare'],
      free: ['c/one:free'],
      'free-every': 10,
      rotate: false,
      effort: 'minimal',
    },
  ],
});
const price = { 'context-length': 1, 'prompt-price': '0.000001', 'completion-price': '0.000002' };

describe('AI', () => {
  it('меняет модель только на существующую', async () => {
    const fetchMock = mockApi({
      'GET /api/admin/ai/usage': [200, usage],
      'GET /api/admin/ai/settings': [200, setting('a/old')],
      'GET /api/admin/ai/catalog': [200, { models: [{ id: 'b/new', name: 'New', ...price }] }],
      'PUT /api/admin/ai/models/pora-chat': [200, setting('b/new')],
    });
    const root = await render(AiPage);
    await vi.waitFor(() => expect(root.querySelectorAll('#ai-models option')).toHaveLength(1));
    const save = () => root.querySelector<HTMLButtonElement>('.model-form [type=submit]')!;

    type(root, '.model-form input', 'b/typo');
    await vi.waitFor(() => expect(root.textContent).toContain('Такой модели нет'));
    expect(save().disabled).toBe(true);

    type(root, '.model-form input', 'b/new');
    await vi.waitFor(() => expect(root.textContent).toContain('$1 вход, $2 выход'));
    submit(root, '.model-form');
    await vi.waitFor(() => expect(root.textContent).toContain('Модели сохранены'));

    const put = fetchMock.mock.calls.find(([, init]) => init?.method === 'PUT')!;
    expect(JSON.parse(String(put[1]!.body))).toEqual({
      model: 'b/new',
      fallbacks: ['b/spare'],
      free: ['c/one:free'],
      'free-every': 10,
      rotate: false,
      effort: 'minimal',
    });
    expect(root.textContent).toContain('Вернуть a/old');
  });

  it('бесплатные модели меняются списком, модель сервера уходит пустой строкой', async () => {
    const fetchMock = mockApi({
      'GET /api/admin/ai/usage': [200, usage],
      'GET /api/admin/ai/settings': [200, setting('a/old')],
      'GET /api/admin/ai/catalog': [200, { models: [] }],
      'PUT /api/admin/ai/models/pora-chat': [200, setting('a/old')],
    });
    const root = await render(AiPage);
    await vi.waitFor(() => expect(root.textContent).toContain('c/one:free'));
    const draft = '[aria-label^="Бесплатные"]';
    const add = () => root.querySelector<HTMLButtonElement>(`${draft} + button`)!.click();

    type(root, draft, 'd/paid');
    await nextTick();
    add();
    await vi.waitFor(() => expect(root.textContent).toContain('только модели с :free'));

    type(root, draft, 'd/two:free');
    await nextTick();
    add();
    await nextTick();
    click(root, 'c/one:free');
    type(root, '[name=free-every]', '5');
    await vi.waitFor(() => expect(root.textContent).toContain('d/two:free ×'));
    submit(root, '.model-form');
    await vi.waitFor(() => expect(root.textContent).toContain('Модели сохранены'));

    const put = fetchMock.mock.calls.find(([, init]) => init?.method === 'PUT')!;
    expect(JSON.parse(String(put[1]!.body))).toMatchObject({ model: '', free: ['d/two:free'], 'free-every': 5 });
  });

  it('без ключа подсказывает, что настроить', async () => {
    mockApi({
      'GET /api/admin/ai/usage': [200, usage],
      'GET /api/admin/ai/settings': [200, { 'key-configured': false, models: [] }],
      'GET /api/admin/ai/catalog': [503, { code: 'AI_UNAVAILABLE', message: '' }],
    });
    const root = await render(AiPage);
    await vi.waitFor(() => expect(root.textContent).toContain('Ключ OpenRouter не настроен'));
  });
});

it('подписки: смена периода запрашивает новые данные', async () => {
  const fetchMock = mockApi({
    'GET /api/admin/subscriptions': [
      200,
      { buyers: 17, paying: 9, canceling: 2, granted: 1, new: 4, 'new-prev': 2, days: [], plans: [], latest: [] },
    ],
  });
  const root = await render(SubscriptionsPage, '/subscriptions?days=7');
  await vi.waitFor(() => expect(root.textContent).toContain('Купили за всё время17'));
  expect(root.textContent).toContain('+100%');

  const { router } = await import('../router');
  await router.replace({ query: { days: 90 } });
  await vi.waitFor(() => expect(fetchMock).toHaveBeenCalledTimes(2));
  const from = fetchMock.mock.calls.map(([url]) => new URL(url, 'http://x').searchParams.get('from')!);
  expect(from[1] < from[0]).toBe(true);
});

it('рассылка уходит только после подтверждения', async () => {
  const fetchMock = mockApi({ 'POST /api/admin/push': [200, {}] });
  const root = await render(PushPage);
  type(root, 'input', ' Привет ');
  type(root, 'textarea', 'Текст');
  submit(root);
  await vi.waitFor(() => expect(document.activeElement?.textContent).toBe('Отмена'));
  expect(fetchMock).not.toHaveBeenCalled();

  click(root, 'Да, отправить');
  await vi.waitFor(() => expect(root.textContent).toContain('Рассылка отправлена'));
  expect(JSON.parse(String(fetchMock.mock.calls[0][1]!.body))).toEqual({ title: 'Привет', body: 'Текст' });
});

it('рассылка: выбор каналов email и in_app с deeplink и историей', async () => {
  const fetchMock = mockApi({
    'POST /api/admin/push': [
      200,
      {
        id: 'b-1',
        title: 'Обновление',
        body: 'Попробуйте **меню**',
        deeplink: 'week_menu',
        channels: ['push', 'in_app', 'email'],
        'push-sent': 10,
        'in-app-count': 12,
        'email-sent': 5,
        'email-failed': 0,
        'created-at': '2026-12-27T12:00:00Z',
      },
    ],
    'GET /api/admin/broadcasts': [
      200,
      {
        broadcasts: [
          {
            id: 'b-1',
            title: 'Обновление',
            body: 'Попробуйте **меню**',
            deeplink: 'week_menu',
            channels: ['push', 'in_app', 'email'],
            'push-sent': 10,
            'in-app-count': 12,
            'email-sent': 5,
            'email-failed': 0,
            'created-at': '2026-12-27T12:00:00Z',
          },
        ],
      },
    ],
  });
  const root = await render(PushPage);
  click(root, 'Уведомления в приложении');
  click(root, 'Почта (email)');
  type(root, 'input', 'Обновление');
  type(root, 'textarea', 'Попробуйте **меню**');
  const select = root.querySelector('select')!;
  select.value = 'week_menu';
  select.dispatchEvent(new Event('change'));

  submit(root);
  await vi.waitFor(() => expect(document.activeElement?.textContent).toBe('Отмена'));
  click(root, 'Да, отправить');
  await vi.waitFor(() => expect(root.textContent).toContain('email: 5'));

  expect(JSON.parse(String(fetchMock.mock.calls[0][1]!.body))).toEqual({
    title: 'Обновление',
    body: 'Попробуйте **меню**',
    channels: ['push', 'in_app', 'email'],
    deeplink: 'week_menu',
  });

  click(root, 'Показать историю');
  await vi.waitFor(() => expect(root.textContent).toContain('week_menu'));
});

it('рассылка: фильтрация аудитории и подсчёт охвата', async () => {
  const fetchMock = mockApi({
    'POST /api/admin/broadcasts/audience': [200, { total: 14, 'with-email': 9, 'with-push': 11 }],
    'POST /api/admin/push': [
      200,
      {
        id: 'b-2',
        title: 'Вернитесь',
        body: 'Ждём вас',
        channels: ['push', 'email'],
        audience: { activity: 'inactive', 'activity-days': 7, subscription: 'free' },
        'push-sent': 11,
        'in-app-count': 0,
        'email-sent': 9,
        'email-failed': 0,
        'created-at': '2026-12-27T15:00:00Z',
      },
    ],
  });
  const root = await render(PushPage);
  click(root, 'Почта (email)');
  type(root, 'input', 'Вернитесь');
  type(root, 'textarea', 'Ждём вас');

  const actSelect = root.querySelector<HTMLSelectElement>('select[aria-label="Активность"]')!;
  actSelect.value = 'inactive';
  actSelect.dispatchEvent(new Event('change'));

  const subSelect = root.querySelector<HTMLSelectElement>('select[aria-label="Подписка"]')!;
  subSelect.value = 'free';
  subSelect.dispatchEvent(new Event('change'));

  click(root, 'Посчитать охват');
  await vi.waitFor(() => expect(root.textContent).toContain('Подходит пользователей: 14'));

  submit(root);
  await vi.waitFor(() => expect(document.activeElement?.textContent).toBe('Отмена'));
  click(root, 'Да, отправить');
  await vi.waitFor(() => expect(root.textContent).toContain('email: 9'));

  const sendCall = fetchMock.mock.calls.find(([url]) => String(url).includes('/api/admin/push'))!;
  expect(JSON.parse(String(sendCall[1]!.body))).toEqual({
    title: 'Вернитесь',
    body: 'Ждём вас',
    channels: ['push', 'email'],
    audience: { activity: 'inactive', 'activity-days': 7, subscription: 'free' },
  });
});

it('пользователи: ошибка показывает «Повторить», повтор загружает список', async () => {
  const routes: Record<string, [number, unknown]> = { 'GET /api/admin/users': [500, {}] };
  mockApi(routes);
  const root = await render(UsersPage);
  await vi.waitFor(() => expect(root.textContent).toContain('Сервер недоступен'));

  routes['GET /api/admin/users'] = [200, { users: [], total: 0, page: 1, 'page-size': 50 }];
  click(root, 'Повторить');
  await vi.waitFor(() => expect(root.textContent).toContain('Пользователей пока нет'));
});

it('сайт: визиты, доля регистраций и источники', async () => {
  mockApi({
    'GET /api/admin/site': [
      200,
      {
        visits: 40,
        'new-visitors': 30,
        signups: 2,
        days: [{ date: '2026-12-26', count: 40 }],
        sources: [
          { source: 'telegram', medium: 'post', campaign: 'launch', visits: 25, signups: 2 },
          { source: '', medium: '', campaign: '', visits: 15, signups: 0 },
        ],
        pages: [{ name: 'LandingRoute', count: 38 }],
      },
    ],
  });
  const root = await render(SitePage);
  await vi.waitFor(() => expect(root.textContent).toContain('telegram'));
  const rows = [...root.querySelectorAll('.table-wrap tbody tr')].map((row) =>
    [...row.children].map((cell) => cell.textContent),
  );
  expect(rows).toEqual([
    ['telegram', 'post', 'launch', '25', '2'],
    ['Прямой заход', '—', '—', '15', '0'],
  ]);
  expect(root.textContent).toContain('5,0% от визитов');
  expect(root.textContent).toContain('Главная');
});
