import { flushPromises, type VueWrapper } from '@vue/test-utils';
import type { FriendsOverview } from '../api/types';
import FriendActivityPage from '../pages/FriendActivityPage.vue';
import FriendsPage from '../pages/FriendsPage.vue';
import ListsPage from '../pages/ListsPage.vue';
import MembersPage from '../pages/MembersPage.vue';
import { router } from '../router';
import { useFriends } from '../stores/friends';
import { useSession } from '../stores/session';
import { question, toast } from '../ui/feedback';
import InviteSheet from '../ui/InviteSheet.vue';
import { backend, open, signIn } from './helpers';

beforeEach(() => {
  signIn();
  toast.value = null;
});
afterEach(() => {
  document.body.innerHTML = '';
});

const user = (id: string, name = id) => ({ id, name, surname: '', 'image-url': '' });
const friend = (id: string, name: string, invited: string[] = []) => ({ user: user(id, name), 'week-added': 4, 'week-bought': 2, 'invited-family-ids': invited });
const overview = (fields: Partial<FriendsOverview> = {}): FriendsOverview => ({
  code: 'abc-123', 'share-activity': true, friends: [], incoming: [], outgoing: [], suggestions: [], invitations: [], ...fields,
});
const request = (id: string, name: string) => ({ id, user: user(`u-${id}`, name), 'created-at': '2026-12-01T10:00:00Z' });
const invitation = { id: 'i1', 'family-id': 'f1', 'family-name': 'Дача', inviter: user('u2', 'Анна'), 'created-at': '2026-12-01T10:00:00Z' };
const activity = (fields = {}) => ({
  user: user('u1', 'Мария'), scope: 'all', added: 5, bought: 3,
  days: [{ date: '2026-12-01', added: 5, bought: 0 }, { date: '2026-12-02', added: 0, bought: 3 }, { date: '2026-12-03', added: 0, bought: 0 }],
  recent: [{ kind: 'bought', 'item-name': 'Молоко', 'list-name': 'Дом', 'created-at': '2026-12-02T10:00:00Z' }], ...fields,
});
const refusal = (status: number, code = '') => new Response(JSON.stringify({ code }), { status });
const sent = (calls: { key: string; body: unknown }[], route: string) => calls.filter(({ key }) => key === route).map(({ body }) => body);
const activityRoute = (days: number) => `GET /friends/u1/activity?days=${days}&tz-offset=${-new Date().getTimezoneOffset()}`;

const button = (page: VueWrapper, text: string) => page.findAll('button').find((b) => b.text() === text || b.attributes('aria-label') === text)!;
const press = async (page: VueWrapper, text: string) => {
  await button(page, text).trigger('click');
  await flushPromises();
};
/** Окна живут в body, вне страницы. */
const inBody = (text: string) => [...document.querySelectorAll('button')].find((b) => b.textContent!.trim() === text);

describe('друзья', () => {
  it('принимает приглашение и заявку, показывает неделю друга', async () => {
    let data = overview({ invitations: [invitation], incoming: [request('r1', 'Иван')], friends: [friend('u1', 'Мария')] });
    const calls = backend({
      'GET /friends': () => data,
      'POST /friends/invitations/i1/accept': () => void (data = { ...data, invitations: [] }),
      'POST /friends/requests/r1/accept': () => void (data = { ...data, incoming: [], friends: [...data.friends, friend('u-r1', 'Иван')] }),
    });
    const page = await open(FriendsPage, '/friends');
    expect(page.text()).toContain('Дача');
    expect(page.text()).toContain('Приглашает Анна');
    expect(page.text()).toContain('За неделю добавлено 4, куплено 2');
    expect(useFriends().waiting).toBe(2);
    await press(page, 'Принять');
    expect(page.text()).not.toContain('Дача');
    expect(sent(calls, 'GET /user/groups')).toHaveLength(1);
    await press(page, 'Принять');
    expect(toast.value?.text).toBe('Теперь вы друзья');
    expect(useFriends().waiting).toBe(0);
    expect(page.find('a[href="/friends/u-r1"]').exists()).toBe(true);
  });

  it('добавляет по коду и объясняет ошибки рядом с полем', async () => {
    let answer: unknown = refusal(404, 'NOT_FOUND');
    const calls = backend({ 'GET /friends': () => overview(), 'POST /friends/requests': () => answer });
    const page = await open(FriendsPage, '/friends');
    await press(page, 'Добавить по коду');
    const input = document.querySelector<HTMLInputElement>('input.field')!;
    const submit = async (value: string) => {
      input.value = value;
      input.dispatchEvent(new Event('input'));
      await flushPromises();
      input.form!.dispatchEvent(new Event('submit', { cancelable: true }));
      await flushPromises();
    };
    const alert = () => document.querySelector('[role=alert]')?.textContent;
    const code = '7d444840-9dc0-11d1-b245-5ffdce74fad2';
    await submit('не код');
    expect(sent(calls, 'POST /friends/requests')).toHaveLength(0);
    expect(alert()).toBeTruthy();
    await submit(code);
    expect(alert()).toContain('Такого кода нет');
    answer = refusal(400, 'FRIEND_SELF');
    await submit(code);
    expect(alert()).toContain('Это ваш код');
    answer = { status: 'pending', user: user('u5') };
    await submit(code);
    expect(sent(calls, 'POST /friends/requests').at(-1)).toEqual({ code });
    expect(toast.value?.text).toBe('Заявка отправлена');
    expect(document.querySelector('input.field')).toBeNull();
  });

  it('возвращает выключатель активности, если сервер отказал', async () => {
    const calls = backend({ 'GET /friends': () => overview(), 'PUT /friends/settings': () => refusal(500) });
    const page = await open(FriendsPage, '/friends');
    const input = page.find<HTMLInputElement>('input.switch');
    await input.setValue(false);
    await flushPromises();
    expect(sent(calls, 'PUT /friends/settings')).toEqual([{ 'share-activity': false }]);
    expect(input.element.checked).toBe(true);
    expect(toast.value?.type).toBe('error');
  });

  it('без загрузки объясняет ошибку и повторяет', async () => {
    let fail = true;
    backend({ 'GET /friends': () => (fail ? refusal(500) : overview()) });
    const page = await open(FriendsPage, '/friends');
    expect(page.find('[role=alert]').text()).toContain('Не удалось загрузить друзей');
    fail = false;
    await page.find('[role=alert] button').trigger('click');
    await flushPromises();
    expect(page.text()).toContain('Добавьте первого друга');
  });

  it('после выхода из аккаунта ничего не остаётся', async () => {
    backend({ 'GET /friends': () => overview({ friends: [friend('u1', 'Мария')] }) });
    await open(FriendsPage, '/friends');
    expect(useFriends().overview).not.toBeNull();
    await useSession().logout();
    expect(useFriends().overview).toBeNull();
  });
});

describe('активность друга', () => {
  it('считает активные дни, меняет период и удаляет друга', async () => {
    let friends = [friend('u1', 'Мария')];
    const calls = backend({
      [activityRoute(30)]: () => activity(),
      [activityRoute(7)]: () => activity({ added: 1 }),
      'GET /friends': () => overview({ friends }),
      'DELETE /friends/u1': () => void (friends = []),
    });
    const page = await open(FriendActivityPage, '/friends/u1', { id: 'u1' });
    const totals = () => page.findAll('dd').map((d) => d.text());
    expect(page.find('h1').text()).toBe('Мария');
    expect(totals()).toEqual(['5', '3', '2']);
    expect(page.text()).toContain('Куплено, Дом');
    await page.findAll('.chip')[0]!.trigger('click');
    await flushPromises();
    expect(totals()[0]).toBe('1');
    await page.find('header [aria-haspopup]').trigger('click');
    await flushPromises();
    inBody('Удалить из друзей')!.click();
    await flushPromises();
    question.value!.resolve({ ok: true, skip: false });
    await flushPromises();
    expect(sent(calls, 'DELETE /friends/u1')).toHaveLength(1);
    await vi.waitFor(() => expect(router.currentRoute.value.path).toBe('/friends'));
  });

  it('объясняет скрытую активность и показ только общих списков', async () => {
    let answer: unknown = refusal(403);
    backend({ [activityRoute(30)]: () => answer, 'GET /friends': () => overview({ suggestions: [user('u1', 'Мария')] }) });
    const closed = await open(FriendActivityPage, '/friends/u1', { id: 'u1' });
    expect(closed.text()).toContain('Активность скрыта');
    expect(button(closed, 'Добавить в друзья')).toBeTruthy();
    closed.unmount();
    answer = activity({ scope: 'shared', recent: [] });
    const shared = await open(FriendActivityPage, '/friends/u1', { id: 'u1' });
    expect(shared.text()).toContain('Здесь только ваши общие списки');
    expect(shared.text()).toContain('В общих списках пока тихо');
  });
});

describe('приглашение без кода', () => {
  const groups = { families: [{ id: 'f1', name: 'Дом', owner: user('me'), members: [user('u3', 'Олег')], lists: [{ id: 'l1', name: 'Дом' }] }], 'personal-lists': [] };

  it('зовёт друга, а приглашённого и участника не зовёт повторно', async () => {
    let invited: string[] = [];
    const calls = backend({
      'GET /user/groups': () => groups,
      'GET /friends': () => overview({ friends: [friend('u1', 'Мария', invited), friend('u3', 'Олег')] }),
      'POST /friends/u1/invitations': () => void (invited = ['f1']),
    });
    await open(InviteSheet, '/', { family: 'f1' });
    expect(document.body.textContent).toContain('Уже в списке');
    inBody('Пригласить')!.click();
    await flushPromises();
    expect(sent(calls, 'POST /friends/u1/invitations')).toEqual([{ 'family-id': 'f1' }]);
    expect(toast.value?.text).toBe('Приглашение отправлено');
    expect(document.body.textContent).toContain('Ждём ответа');
    expect(inBody('Пригласить')).toBeUndefined();
  });

  it('из участников открывается активность, на списках видна отметка', async () => {
    backend({ 'GET /user/groups': () => groups, 'GET /user/me': () => ({ lists: [] }), 'GET /friends': () => overview({ incoming: [request('r1', 'Иван')] }) });
    const members = await open(MembersPage, '/', { id: 'l1' });
    expect(members.find('a[href="/friends/u3"]').exists()).toBe(true);
    const lists = await open(ListsPage, '/');
    expect(lists.find('a[href="/friends"]').attributes('aria-label')).toBe('Друзья: 1');
  });
});
