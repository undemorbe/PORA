import { expect, it, vi } from 'vitest';
import AiBudgetCard from '../components/AiBudgetCard.vue';
import PremiumCard from '../components/PremiumCard.vue';
import { click, mockApi, render, submit, type } from '../test-utils';
import FinancePage from './FinancePage.vue';

const totals = { gross: 399, tax: 66.5, 'store-fee': 49.9, net: 282.6, ai: 20, fixed: 683.3, profit: -420.7 };
const plan = {
  code: 'plus',
  name: 'Plus',
  'price-cents': 399,
  'ai-budget-micros': 500_000,
  'play-ids': ['plus'],
  'week-menu': true,
  insights: true,
  members: 1,
  default: true,
  net: 282.6,
  ai: 49.3,
  profit: 233.3,
  'ai-requests': 900,
  'break-even': 3,
  paying: 1,
};
const finance = {
  totals,
  previous: totals,
  days: [{ date: '2026-12-26', net: 282.6, expense: 23, profit: 259.6 }],
  payments: 1,
  estimated: 0,
  refunded: 0,
  'ai-micros': 200_000,
  'fixed-monthly': 683.3,
  plans: [plan],
  expenses: [
    { id: 'e1', name: 'Сервер', 'amount-cents': 600, period: 'month', 'started-on': '2026-01-01', 'ended-on': '' },
  ],
  settings: { 'tax-percent': 20, 'store-fee-percent': 15, 'ai-fee-percent': 5.5, 'usd-per-eur': 1.0695 },
};
const text = (root: HTMLElement) => root.textContent!.replace(/\s/g, ' ');
const bodyOf = (fetchMock: ReturnType<typeof mockApi>, method: string) =>
  JSON.parse(String(fetchMock.mock.calls.find(([, init]) => init?.method === method)![1]!.body));

it('финансы: показывает прибыль и сохраняет тариф в центах и долях доллара', async () => {
  const fetchMock = mockApi({
    'GET /api/admin/finance': [200, finance],
    'PUT /api/admin/plans/plus': [200, {}],
  });
  const root = await render(FinancePage, '/finance?days=30');
  await vi.waitFor(() => expect(text(root)).toContain('Прибыль-4,21 €'));
  expect(text(root)).toContain('6,83 € в месяц');
  expect(text(root)).toContain('от 3 чел.');

  type(root, '.plan [name=price]', '4.49');
  type(root, '.plan [name=budget]', '1.1');
  type(root, '.plan [name=play-ids]', 'plus, old-plus');
  type(root, '.plan [name=members]', '4');
  root.querySelector<HTMLInputElement>('.plan [name=insights]')!.click();
  submit(root, '.plan');
  await vi.waitFor(() => expect(bodyOf(fetchMock, 'PUT')).toEqual({
    name: 'Plus',
    'price-cents': 449,
    'ai-budget-micros': 1_100_000,
    'play-ids': ['plus', 'old-plus'],
    'week-menu': true,
    insights: false,
    members: 4,
    default: true,
  }));
});

it('финансы: расход добавляется и удаляется только после подтверждения', async () => {
  const fetchMock = mockApi({
    'GET /api/admin/finance': [200, finance],
    'POST /api/admin/finance/expenses': [200, {}],
    'DELETE /api/admin/finance/expenses/e1': [200, {}],
  });
  const root = await render(FinancePage, '/finance');
  await vi.waitFor(() => expect(root.querySelectorAll('.expense')).toHaveLength(2));

  type(root, '.expense:last-child [name=name]', 'Домен');
  type(root, '.expense:last-child [name=amount]', '10');
  submit(root, '.expense:last-child');
  await vi.waitFor(() =>
    expect(bodyOf(fetchMock, 'POST')).toEqual({
      name: 'Домен',
      'amount-cents': 1000,
      period: 'month',
      'started-on': '',
      'ended-on': '',
    }),
  );

  const deletions = () => fetchMock.mock.calls.filter(([, init]) => init?.method === 'DELETE').length;
  click(root, 'Удалить');
  await vi.waitFor(() => expect(text(root)).toContain('Да, удалить'));
  expect(deletions()).toBe(0);
  click(root, 'Да, удалить');
  await vi.waitFor(() => expect(deletions()).toBe(1));
});

it('премиум выдаётся по часам с выбранным тарифом и отзывается', async () => {
  const path = '/api/admin/users/u1/subscription';
  const free = { state: 'free', premium: false, 'lists-used': 1, 'lists-limit': 3 };
  const granted = { ...free, state: 'active', premium: true, provider: 'manual', plan: 'plus', 'plan-name': 'Plus' };
  const fetchMock = mockApi({
    'GET /api/admin/finance': [200, finance],
    [`GET ${path}`]: [200, free],
    [`POST ${path}`]: [200, granted],
    [`DELETE ${path}`]: [200, free],
  });
  const root = await render(PremiumCard, '/', { userId: 'u1' });
  await vi.waitFor(() => expect(root.querySelectorAll('option')).toHaveLength(4));

  type(root, 'input', '3');
  const [unit, plans] = root.querySelectorAll('select');
  unit.value = '1';
  unit.dispatchEvent(new Event('change'));
  plans.value = 'plus';
  plans.dispatchEvent(new Event('change'));
  submit(root);
  await vi.waitFor(() => expect(text(root)).toContain('тариф Plus'));
  expect(bodyOf(fetchMock, 'POST')).toEqual({ hours: 3, plan: 'plus' });

  click(root, 'Отозвать Premium');
  await vi.waitFor(() => expect(text(root)).not.toContain('Отозвать Premium'));
});

it('бюджет ИИ пополняется в долларах', async () => {
  const path = '/api/admin/users/u1/ai-budget';
  const budget = { plan: 'plus', 'limit-micros': 800_000, 'spent-micros': 1000, 'extra-micros': 0, 'left-micros': 799_000 };
  const fetchMock = mockApi({
    [`GET ${path}`]: [200, budget],
    [`POST ${path}`]: [200, { ...budget, 'extra-micros': 500_000, 'left-micros': 1_299_000 }],
  });
  const root = await render(AiBudgetCard, '/', { userId: 'u1' });
  await vi.waitFor(() => expect(text(root)).toContain('Потрачено за месяц0,001 $'));

  type(root, 'input', '0.5');
  submit(root);
  await vi.waitFor(() => expect(text(root)).toContain('Осталось1,30 $'));
  expect(bodyOf(fetchMock, 'POST')).toEqual({ micros: 500_000 });
});
