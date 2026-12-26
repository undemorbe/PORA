import { readFileSync } from 'node:fs';
import { mount, type VueWrapper } from '@vue/test-utils';
import { nextTick } from 'vue';
import App from '../App.vue';
import { isWinter } from '../domain/season';
import LandingPage from '../pages/LandingPage.vue';
import AuthFrame from '../ui/AuthFrame.vue';
import LightGarland from '../ui/LightGarland.vue';
import SnowFall from '../ui/SnowFall.vue';
import WinterDecor from '../ui/WinterDecor.vue';
import { backend, open, signIn } from './helpers';

afterEach(() => {
  document.body.innerHTML = '';
  vi.useRealTimers();
});

const at = (iso: string) => vi.useFakeTimers({ now: new Date(iso), toFake: ['Date'] });
async function landing() {
  const page = await open(LandingPage, '/about');
  await vi.waitFor(() => expect(page.find('h1').exists()).toBe(true));
  return page;
}

it.each([
  ['2026-11-30T23:59:59', false],
  ['2026-12-01T00:00:00', true],
  ['2026-12-31T12:00:00', true],
  ['2027-02-28T23:59:59', true],
  ['2027-03-01T00:00:00', false],
  ['2028-02-29T23:59:59', true],
  ['2030-07-01T12:00:00', false],
])('зимний вид %s: %s', (iso, winter) => expect(isWinter(new Date(iso))).toBe(winter));

const pictures = (page: VueWrapper) => page.findAll('img').map((img) => img.attributes('src') ?? '').join(' ');

it.each([
  ['лендинг', landing],
  ['вход', async () => mount(AuthFrame, { global: { stubs: { RouterLink: true } } })],
])('%s: новогодний вид только зимой', async (_, show) => {
  at('2026-12-26T12:00:00');
  let page: VueWrapper = await show();
  expect(page.findComponent(SnowFall).exists()).toBe(true);
  expect(page.findComponent(LightGarland).exists()).toBe(true);
  expect(pictures(page)).toMatch(/party/);
  expect(pictures(page)).not.toMatch(/bouquet/);
  page.unmount();
  at('2027-03-01T12:00:00');
  page = await show();
  expect(page.findComponent(SnowFall).exists()).toBe(false);
  expect(page.findComponent(LightGarland).exists()).toBe(false);
  expect(pictures(page)).toMatch(/bouquet/);
  expect(pictures(page)).not.toMatch(/party|fir\.|bulb/);
  page.unmount();
});

it.each([
  ['зимой в приложении', '2026-12-26T12:00:00', '/', true],
  ['зимой в режиме «В магазине»', '2026-12-26T12:00:00', '/lists/1/shop', false],
  ['весной в приложении', '2027-03-01T12:00:00', '/', false],
])('убранство приложения, %s: %s %s → %s', async (_, now, path, shown) => {
  at(now);
  backend({});
  signIn();
  const app = await open(App, path);
  if (shown) await vi.waitFor(() => expect(app.findComponent(WinterDecor).exists()).toBe(true));
  // Компонент грузится отдельно: даём ему время появиться там, где его быть не должно.
  else await import('../ui/WinterDecor.vue').then(() => nextTick());
  expect(app.findComponent(WinterDecor).exists()).toBe(shown);
  expect(app.find('.app').classes('winter')).toBe(shown);
  app.unmount();
});

it('украшения гирлянды скрыты от экранного диктора', () => {
  const garland = mount(LightGarland);
  expect(garland.attributes('aria-hidden')).toBe('true');
  expect(garland.findAll('img').length).toBeGreaterThan(5);
});

it('снег без анимаций не рисуется', async () => {
  const context = vi.spyOn(HTMLCanvasElement.prototype, 'getContext').mockReturnValue(null);
  vi.spyOn(window, 'matchMedia').mockReturnValue({ matches: true, addEventListener: () => undefined, removeEventListener: () => undefined } as unknown as MediaQueryList);
  mount(SnowFall).unmount();
  expect(context).not.toHaveBeenCalled();
});

it('блок, до которого ещё не долистали, сдвинут, но не спрятан', () => {
  const styles = readFileSync('src/styles.css', 'utf8');
  const rule = /\[data-reveal='wait'\]\s*\{([^}]*)\}/.exec(styles)![1]!;
  expect(rule).toContain('transform');
  expect(rule).not.toMatch(/opacity|visibility|display/);
});

describe('лендинг отвечает на действия', () => {
  it('в пробный список можно дописать товары', async () => {
    const page = await landing();
    const before = page.findAll('.demo li button').length;
    await page.find('.demo input').setValue('молоко 2 л, бананы');
    await page.find('.demo form').trigger('submit');
    const tiles = page.findAll('.demo li button');
    expect(tiles).toHaveLength(before + 2);
    expect(tiles.at(-1)!.text()).toContain('Бананы');
    expect((page.find('.demo input').element as HTMLInputElement).value).toBe('');
    page.unmount();
  });

  it('в магазине товары идут по одному, отложенный — последним', async () => {
    const page = await landing();
    const shop = page.find('.shop');
    const current = () => shop.findAll('b').at(-1)!.text();
    const first = current();
    await shop.find('.later').trigger('click');
    expect(current()).not.toBe(first);
    let guard = 0;
    while (shop.find('.take').exists() && guard++ < 9) {
      if (!shop.find('.later').exists()) expect(current()).toBe(first);
      await shop.find('.take').trigger('click');
      await nextTick();
    }
    expect(shop.text()).toContain('Всё куплено');
    await shop.find('.undo').trigger('click');
    expect(current()).toBe(first);
    page.unmount();
  });
});
