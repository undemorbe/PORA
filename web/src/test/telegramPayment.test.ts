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
const paidCrypto = {
  ...paidStars,
  provider: 'cryptobot',
  'expires-at': '2027-02-02T00:00:00Z',
};

beforeEach(() => {
  signIn();
});

afterEach(() => {
  vi.restoreAllMocks();
});

describe('оплата через CryptoBot и Telegram Stars на сайте', () => {
  it('показывает CryptoBot с +1 днём бесплатно и проверяет оплату счёта', async () => {
    const openWin = vi.spyOn(window, 'open').mockImplementation(() => null);
    const calls = backend({
      'GET /subscription': () => free,
      'GET /subscription/plans': () => ({
        'telegram-bot': 'pora_help_bot',
        'stars-days': 30,
        cryptobot: true,
        'cryptobot-days': 31,
        'cryptobot-bonus-days': 1,
        plans: [
          { code: 'solo', name: 'Solo', 'ai-requests': 180, 'price-cents': 199, 'stars-price': 150 },
          { code: 'plus', name: 'Plus', 'ai-requests': 900, 'price-cents': 399, 'stars-price': 300 },
        ],
      }),
      'POST /subscription/cryptobot/checkout': () => ({
        url: 'https://t.me/CryptoBot?start=IV777',
        'invoice-id': 777,
      }),
      'POST /subscription/cryptobot/verify': () => paidCrypto,
    });

    const page = await open(PremiumPage, '/premium');
    expect(page.text()).toContain('CryptoBot выгоднее: +1 день бесплатно');
    expect(page.text()).toContain('3,99 €');
    expect(page.text()).toContain('31 дн. · +1 бесплатно');
    expect(page.text()).toContain('или 300 Stars · 30 дн.');
    expect(page.text()).toContain('Меню на неделю за минуту');
    expect(page.text()).not.toContain('запросов к AI');

    const cryptoButtons = page.findAll('button.btn.primary');
    expect(cryptoButtons).toHaveLength(2);
    await cryptoButtons[1]!.trigger('click');
    await flushPromises();

    expect(calls.find((c) => c.key === 'POST /subscription/cryptobot/checkout')?.body).toEqual({ plan: 'plus' });
    expect(openWin).toHaveBeenCalledWith('https://t.me/CryptoBot?start=IV777', '_blank', 'noopener,noreferrer');
    expect(page.get('[role=status]').text()).toContain('Завершите оплату в CryptoBot');

    await page.get('[role=status] button').trigger('click');
    await flushPromises();
    expect(calls.find((c) => c.key === 'POST /subscription/cryptobot/verify')?.body).toEqual({ 'invoice-id': 777 });
    expect(page.text()).toContain('Plus');
    expect(page.text()).toContain('Продлить в CryptoBot (+1 день)');
    page.unmount();
  });

  it('показывает цены в Stars и ссылки на оплату в боте когда CryptoBot выключен', async () => {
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
    expect(page.text()).not.toContain('CryptoBot выгоднее');
    const links = page.findAll('a.btn.primary');
    expect(links).toHaveLength(2);
    expect(links[1]!.attributes('href')).toBe('https://t.me/pora_help_bot?start=buy_plus');

    await links[1]!.trigger('click');
    await flushPromises();
    current = paidStars;
    await page.get('[role=status] button').trigger('click');
    await flushPromises();
    expect(page.text()).toContain('Plus');
    expect(page.find('a.btn.primary').attributes('href')).toBe('https://t.me/pora_help_bot?start=buy');
    page.unmount();
  });

  it('без telegram-bot и cryptobot оставляет стандартную подсказку про приложение', async () => {
    backend({
      'GET /subscription': () => free,
      'GET /subscription/plans': () => ({
        plans: [{ code: 'plus', name: 'Plus', 'ai-requests': 900 }],
      }),
    });

    const page = await open(PremiumPage, '/premium');
    expect(page.findAll('a.btn.primary')).toHaveLength(0);
    expect(page.findAll('button.btn.primary')).toHaveLength(0);
    expect(page.text()).toContain('Подписка оформляется в приложении');
    page.unmount();
  });
});
