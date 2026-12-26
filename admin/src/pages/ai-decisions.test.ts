import { expect, it, vi } from 'vitest';
import ProductDecisions from '../components/ProductDecisions.vue';
import { PRODUCT_ICON_LABELS } from '../lib/labels';
import { click, mockApi, render, submit, type } from '../test-utils';

const path = '/api/admin/ai/decisions';
const row = { name: 'хумус', icon: 'sauce', section: 'Бакалея', model: 'a/decider:free', manual: false, 'updated-at': '2026-12-26T10:00:00Z' };
const page = (rows: unknown[], total = rows.length) => ({
  decisions: rows,
  icons: ['bag', 'can', 'sauce'],
  sections: ['Бакалея', 'Молочное', 'Разное'],
  total,
  page: 1,
  'page-size': 50,
});
const bodies = (mock: ReturnType<typeof mockApi>, method: string) =>
  mock.mock.calls.filter(([, init]) => init?.method === method);

it('показывает, кто и что решил', async () => {
  mockApi({
    [`GET ${path}`]: [200, page([row, { ...row, name: 'тахини', model: '', manual: true }, { ...row, name: 'нут', section: '', model: '' }])],
  });
  const root = await render(ProductDecisions);
  await vi.waitFor(() => expect(root.querySelectorAll('tbody tr')).toHaveLength(3));
  const [ai, manual, old] = [...root.querySelectorAll('tbody tr')].map((item) => item.textContent);
  expect(ai).toContain('a/decider:free');
  expect(ai).toContain(PRODUCT_ICON_LABELS.sauce);
  expect(manual).toContain('вручную');
  expect(old).toContain('не выбран');
  expect(root.querySelector('tbody img')!.getAttribute('src')).toMatch(/products\/sauce\.webp$/);
});

it('правит решение и обновляет список', async () => {
  const fetchMock = mockApi({ [`GET ${path}`]: [200, page([row])], [`PUT ${path}`]: [200, {}] });
  const root = await render(ProductDecisions);
  await vi.waitFor(() => expect(root.textContent).toContain('хумус'));

  click(root, 'Изменить');
  await vi.waitFor(() => expect(root.querySelector<HTMLInputElement>('[name=name]')!.value).toBe('хумус'));
  const icon = root.querySelector<HTMLSelectElement>('[name=icon]')!;
  expect(icon.value).toBe('sauce');
  icon.value = 'can';
  icon.dispatchEvent(new Event('change'));
  submit(root);
  await vi.waitFor(() => expect(root.textContent).toContain('Сохранено'));

  expect(JSON.parse(String(bodies(fetchMock, 'PUT')[0][1]!.body))).toEqual({
    name: 'хумус',
    icon: 'can',
    section: 'Бакалея',
  });
  expect(bodies(fetchMock, 'GET').length + fetchMock.mock.calls.filter(([, init]) => !init?.method).length).toBe(2);
});

it('сбрасывает решение после подтверждения', async () => {
  const fetchMock = mockApi({ [`GET ${path}`]: [200, page([{ ...row, name: 'сок 50/50' }])], [`DELETE ${path}`]: [200, {}] });
  const root = await render(ProductDecisions);
  await vi.waitFor(() => expect(root.textContent).toContain('сок 50/50'));

  click(root, 'Сбросить');
  await vi.waitFor(() => expect(root.textContent).toContain('Да, сбросить'));
  expect(bodies(fetchMock, 'DELETE')).toHaveLength(0);
  click(root, 'Да, сбросить');
  await vi.waitFor(() => expect(bodies(fetchMock, 'DELETE')).toHaveLength(1));
  const url = new URL(bodies(fetchMock, 'DELETE')[0][0], 'http://x');
  expect(url.searchParams.get('name')).toBe('сок 50/50');
});

it('ищет по названию', async () => {
  const fetchMock = mockApi({ [`GET ${path}`]: [200, page([])] });
  const root = await render(ProductDecisions);
  await vi.waitFor(() => expect(root.textContent).toContain('Незнакомых товаров ещё не было'));
  type(root, '[type=search]', ' хум ');
  await vi.waitFor(() => expect(fetchMock.mock.calls.at(-1)![0]).toContain('q=%D1%85%D1%83%D0%BC'));
  await vi.waitFor(() => expect(root.textContent).toContain('Ничего не нашли'));
});
