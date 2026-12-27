import { createPinia, setActivePinia } from 'pinia';
import { flushPromises } from '@vue/test-utils';
import { aiConfig } from '../domain/aiConfig';
import { readTopics, saveTopics, tipOfDay } from '../domain/tips';
import { useGroups } from '../stores/groups';
import { useNotices } from '../stores/notices';
import { useSession } from '../stores/session';
import { useUsage } from '../stores/usage';
import { backend, signIn } from './helpers';

const free = { premium: false, state: 'none', 'auto-renewing': false, 'lists-used': 1, 'lists-limit': 5 };

beforeEach(() => {
  setActivePinia(createPinia());
  signIn();
});

it('выход стирает данные аккаунта, но не настройки браузера', async () => {
  backend({ 'POST /authorize/logout': () => new Response(null, { status: 500 }) });
  localStorage.setItem('pora-prefs', '{}');
  aiConfig.save({ key: 'sk', chat: '', tips: '' });
  useNotices().add({ type: 'notification', title: 'а', body: '' });
  useUsage().record('added');
  await useSession().logout();
  expect(Object.keys(localStorage)).toEqual(['pora-prefs']);
  expect([useNotices().items.length, useUsage().days.length, useSession().signedIn]).toEqual([0, 0, false]);
});

it('уведомления: непрочитанные, порядок, предел', () => {
  const notices = useNotices();
  for (let i = 0; i < 105; i++) notices.add({ type: 'notification', title: String(i), body: '', data: { 'list-id': 'l' } });
  expect([notices.items.length, notices.items[0]!.title, notices.items[0]!.listId]).toEqual([100, '104', 'l']);
  expect(new Set(notices.items.map((n) => n.id)).size).toBe(100);
  notices.markRead(notices.items[0]!.id);
  expect(notices.unread).toBe(99);
  notices.markRead();
  expect(notices.unread).toBe(0);
});

it('статистика устройства копится по дням', () => {
  const usage = useUsage();
  usage.record('added', { section: 'Хлеб' });
  usage.record('bought', { bought: 'Хлеб' });
  usage.record('bought', { bought: 'Хлеб' });
  expect(usage.days).toHaveLength(1);
  expect(usage.days[0]).toMatchObject({ added: 1, bought: 2, 'bought-names': { Хлеб: 2 }, 'added-sections': { Хлеб: 1 } });
  expect(usage.days[0]!.hours!.reduce((a, b) => a + b)).toBe(3);
});

describe('новый список', () => {
  it('сверх лимита не создаёт даже семью', async () => {
    const calls = backend({ 'GET /subscription': () => ({ ...free, 'lists-used': 5 }) });
    await expect(useGroups().create('Дом', true)).rejects.toMatchObject({ code: 'LIST_LIMIT_REACHED' });
    expect(calls).toHaveLength(1);
  });

  it('убирает семью, если список не создался', async () => {
    const calls = backend({
      'GET /subscription': () => free,
      'POST /families/create-family': () => ({ id: 'f' }),
      'POST /lists/create-list': () => new Response('{}', { status: 500 }),
      'DELETE /families/f': () => ({}),
    });
    await expect(useGroups().create('Дом', true)).rejects.toMatchObject({ status: 500 });
    expect(calls.at(-1)!.key).toBe('DELETE /families/f');
  });

  it('после приглашения открывает появившийся список', async () => {
    let joined = false;
    backend({
      'GET /user/groups': () => ({ families: null, 'personal-lists': [{ id: 'a' }, ...(joined ? [{ id: 'b' }] : [])] }),
      'POST /families/join/code': () => ((joined = true), {}),
    });
    expect(await useGroups().join('code')).toBe('b');
  });
});

describe('AI', () => {
  it('свой ключ уходит только в OpenRouter и требует Premium', async () => {
    aiConfig.save({ key: ' sk ', chat: 'm', tips: '' });
    let premium = false;
    const calls = backend({
      'GET /subscription': () => ({ ...free, premium }),
      'POST https://openrouter.ai/api/v1/chat/completions': () => ({ choices: [{ message: { content: 'да' } }] }),
    });
    await expect(aiConfig.complete('tips', {})).rejects.toMatchObject({ code: 'PREMIUM_REQUIRED' });
    expect(calls).toHaveLength(1);
    premium = true;
    setActivePinia(createPinia());
    expect(await aiConfig.complete('tips', { messages: [], feature: 'week-menu', 'cache-key': 'ru' } as object)).toBe('да');
    expect(calls.at(-1)).toEqual({ key: 'POST https://openrouter.ai/api/v1/chat/completions', body: { messages: [], model: 'm' } });
    const headers = vi.mocked(fetch).mock.calls.at(-1)![1]!.headers as Record<string, string>;
    expect(headers.Authorization).toBe('Bearer sk');
  });

  it('серверу Pora сообщает функцию для проверки тарифа', async () => {
    const calls = backend({ 'POST /ai/chat/completions': () => ({ choices: [{ message: { content: 'да' } }] }) });
    await aiConfig.complete('chat', { feature: 'week-menu' });
    expect(calls[0]!.body).toEqual({ feature: 'week-menu', model: 'pora-chat' });
    await aiConfig.complete('tips', { feature: 'tips', 'cache-key': 'ru' });
    expect(calls[1]!.body).toEqual({ feature: 'tips', 'cache-key': 'ru', model: 'pora-tips' });
    await aiConfig.complete('chat', {});
    expect(calls[2]!.body).toEqual({ model: 'pora-chat' });
  });

  describe('запас советов дня', () => {
    let batches = 0;
    const AI = 'POST /ai/chat/completions';
    const premium = () => {
      batches = 0;
      const calls = backend({
        'GET /subscription': () => ({ ...free, premium: true }),
        [AI]: () => {
          batches++;
          return { choices: [{ message: { content: [1, 2, 3, 4, 5].map((n) => `Совет ${batches} номер ${n}`).join('\n') } }] };
        },
      });
      return () => calls.filter((c) => c.key === AI).length;
    };

    it('один запрос даёт пять советов, на четвёртом подгружает ещё', async () => {
      const asked = premium();
      expect(await tipOfDay()).toBe('Совет 1 номер 1');
      expect(await tipOfDay()).toBe('Совет 1 номер 1');
      expect(await tipOfDay(true)).toBe('Совет 1 номер 2');
      expect(await tipOfDay(true)).toBe('Совет 1 номер 3');
      await flushPromises();
      expect(asked()).toBe(1);
      expect(await tipOfDay(true)).toBe('Совет 1 номер 4');
      expect(await tipOfDay(true)).toBe('Совет 1 номер 5');
      expect(await tipOfDay(true)).toBe('Совет 2 номер 1');
      expect(asked()).toBe(2);
    });

    it('после смены тем старые советы не показывает', async () => {
      premium();
      await tipOfDay();
      saveTopics({ off: [], custom: ['каши'] });
      expect(await tipOfDay(true)).toBe('Совет 2 номер 1');
    });

    it('опоздавшие советы вышедшего пользователя не сохраняет', async () => {
      premium();
      const late = tipOfDay();
      await vi.waitFor(() => expect(batches).toBe(1));
      useSession().end();
      await late;
      expect(Object.keys(localStorage).filter((key) => key.includes('tip'))).toEqual([]);
    });
  });

  it('без Premium совет дня готовый, AI не спрашивают', async () => {
    saveTopics({ off: ['tipTopicFish'], custom: ['каши'] });
    expect(readTopics().custom).toEqual(['каши']);
    const calls = backend({ 'GET /subscription': () => free });
    expect(await tipOfDay()).toBeTruthy();
    await flushPromises();
    expect(calls.map((c) => c.key)).toEqual(['GET /subscription']);
  });
});
