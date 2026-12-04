import { flushPromises } from '@vue/test-utils';
import ItemPage from '../pages/ItemPage.vue';
import ListPage from '../pages/ListPage.vue';
import ListsPage from '../pages/ListsPage.vue';
import LoginPage from '../pages/LoginPage.vue';
import ShopPage from '../pages/ShopPage.vue';
import { router } from '../router';
import { clearTokens } from '../api/client';
import { backend, item, open, signIn } from './helpers';

beforeEach(signIn);
afterEach(() => (document.body.innerHTML = ''));

const list = (...items: ReturnType<typeof item>[]) => ({ id: 'l', name: 'Дом', sections: [{ name: 'Разное', items }] });

it('вход: код уходит сам, существующий пользователь попадает на нужную страницу', async () => {
  clearTokens();
  const calls = backend({
    'POST /authorize/send-otp': () => ({}),
    'POST /authorize/verify-otp': () => ({ status: 'registered', 'access-token': 'a', 'refresh-token': 'r' }),
  });
  vi.stubGlobal('WebSocket', class { close() {} });
  const page = await open(LoginPage, '/login?next=/join/abc');
  await page.find('input').setValue('привет');
  await page.find('form').trigger('submit');
  expect(page.find('[role=alert]').exists()).toBe(true);
  await page.find('input').setValue('89001234567');
  await page.find('form').trigger('submit');
  await flushPromises();
  expect(calls[0]).toEqual({ key: 'POST /authorize/send-otp', body: { phone: '+79001234567' } });
  await page.find('input.code').setValue('123456');
  await flushPromises();
  expect(calls[1]!.body).toEqual({ phone: '+79001234567', otp: '123456', client: 'web' });
  await vi.waitFor(() => expect(router.currentRoute.value.path).toBe('/join/abc'));
  page.unmount();
});

it('списки показывают, сколько осталось', async () => {
  backend({ 'GET /user/groups': () => ({ families: null, 'personal-lists': [{ id: 'l', name: 'Дом', sections: null, items: [item('1'), item('2', { checked: true })] }] }) });
  const page = await open(ListsPage, '/');
  expect(page.text()).toContain('Дом');
  expect(page.text()).toContain('осталось 1');
  page.unmount();
});

describe('список', () => {
  it('нажатие отмечает сразу, при сбое возвращает', async () => {
    let fail = false;
    const calls = backend({ 'GET /lists/l': () => list(item('1')), 'PATCH /items/1/bought': () => (fail ? new Response('{}', { status: 500 }) : {}) });
    const page = await open(ListPage, '/lists/l', { id: 'l' });
    const tile = () => page.find('li button');
    await tile().trigger('click');
    expect(tile().attributes('aria-pressed')).toBe('true');
    await flushPromises();
    expect(calls.find((c) => c.key.startsWith('PATCH'))!.body).toEqual({ checked: true });
    fail = true;
    await tile().trigger('click');
    expect(tile().attributes('aria-pressed')).toBe('false');
    await flushPromises();
    expect(tile().attributes('aria-pressed')).toBe('true');
    page.unmount();
  });

  it('недобавленное возвращается в поле', async () => {
    backend({ 'GET /lists/l': () => list(), 'POST /lists/l/item': (body: { name: string }) => (body.name === 'Хлеб' ? new Response('{}', { status: 500 }) : {}) });
    const page = await open(ListPage, '/lists/l', { id: 'l' });
    await page.find('.quick input').setValue('молоко 2 л, хлеб');
    await page.find('.quick').trigger('submit');
    await flushPromises();
    expect((page.find('.quick input').element as HTMLInputElement).value).toBe('хлеб');
    page.unmount();
  });
});

it('«В магазине»: взять, вернуть, отложить', async () => {
  const calls = backend({ 'GET /lists/l': () => list(item('1'), item('2')), 'PATCH /items/1/bought': () => ({}), 'PATCH /items/2/bought': () => ({}) });
  const page = await open(ShopPage, '/lists/l/shop', { id: 'l' });
  await page.find('.later').trigger('click');
  expect(page.find('h1').text()).toBe('Товар 2');
  await page.find('.take').trigger('click');
  await flushPromises();
  expect(page.find('h1').text()).toBe('Товар 1');
  await page.find('.undo').trigger('click');
  await flushPromises();
  expect(calls.filter((c) => c.key.startsWith('PATCH')).map((c) => [c.key, c.body])).toEqual([
    ['PATCH /items/2/bought', { checked: true }], ['PATCH /items/2/bought', { checked: false }],
  ]);
  page.unmount();
});

it('правка товара не затирает чужую отметку «куплено»', async () => {
  let checked = false;
  const calls = backend({ 'GET /items/1': () => item('1', { checked }), 'PUT /items/1': () => ({}) });
  const page = await open(ItemPage, '/lists/l/items/1', { list: 'l', id: '1' });
  expect(page.find('.main').text()).toBe('Отметить купленным');
  await page.find('.stepper button:last-child').trigger('click');
  expect(page.find('.main').text()).toBe('Сохранить');
  checked = true;
  await page.find('form').trigger('submit');
  await flushPromises();
  expect(calls.find((c) => c.key === 'PUT /items/1')!.body).toMatchObject({ quantity: 2, checked: true });
  page.unmount();
});
