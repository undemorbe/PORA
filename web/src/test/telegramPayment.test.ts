import { flushPromises } from '@vue/test-utils';
import PremiumPage from '../pages/PremiumPage.vue';
import { backend, open, signIn } from './helpers';

const free = { premium: false, state: 'none', 'auto-renewing': false, 'lists-used': 1, 'lists-limit': 5 };
const paidStars = {
  ...free,
  premium: true,
  state: 'active',
  provider: 'telegram_stars',
  'plan-name': 'Plus',
  'expires-at': '2027-02-01T00:00:00Z',
  'lists-limit': null,
};

beforeEach(() => {
  signIn();
});

describe('оплата через Telegram Stars на сайте', () => {
  it('показывает цены в Stars и ссылки на оплату в боте', async () => {
    let current: object = free;
    backend({
      'GET /subscription': () => current,
      'GET /subscription/plans': () => ({
        'telegram-bot': 'pora_help_bot',
        'stars-days': 30,
        plans: [
          { code: 'solo', name: 'Solo', 'ai-requests': 180, 'stars-price': 150 },
          { code: 'plus', name: 'Plus', 'ai-requests': 900, 'stars-price': 300 },
        ],
      }),
    });

    const page = await open(PremiumPage, '/premium');
    expect(page.text()).toContain('150 Stars на 30 дн.');
    expect(page.text()).toContain('300 Stars на 30 дн.');
    const links = page.findAll('a.btn.primary');
    expect(links).toHaveLength(2);
    expect(links[0]!.attributes('href')).toBe('https://t.me/pora_help_bot?start=buy_solo');
    expect(links[1]!.attributes('href')).toBe('https://t.me/pora_help_bot?start=buy_plus');

    // После клика появляется блок проверки оплаты; при активации статус обновляется
    await links[1]!.trigger('click');
    await flushPromises();
    expect(page.get('[role=status]').text()).toContain('После оплаты в Telegram');

    current = paidStars;
    await page.get('[role=status] button').trigger('click');
    await flushPromises();
    expect(page.text()).toContain('Plus');
    expect(page.find('a.btn.primary').attributes('href')).toBe('https://t.me/pora_help_bot?start=buy');
    page.unmount();
  });

  it('без telegram-bot оставляет стандартную подсказку про приложение', async () => {
    backend({
      'GET /subscription': () => free,
      'GET /subscription/plans': () => ({
        plans: [{ code: 'plus', name: 'Plus', 'ai-requests': 900 }],
      }),
    });

    const page = await open(PremiumPage, '/premium');
    expect(page.findAll('a.btn.primary')).toHaveLength(0);
    expect(page.text()).toContain('Подписка оформляется в приложении');
    page.unmount();
  });
});
