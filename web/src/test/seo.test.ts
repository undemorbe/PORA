import { existsSync, readFileSync } from 'node:fs';
import { initMetrika, reachMetrikaGoal, resetMetrikaForTest, trackMetrikaHit } from '../analytics/metrika';
import { clearTokens } from '../api/client';
import { captureAttribution, signUpAttribution } from '../domain/attribution';
import { clearCookieConsent, cookieConsent, resetCookieConsentForTest, setCookieConsent } from '../domain/consent';
import { router } from '../router';
import CookieBanner from '../ui/CookieBanner.vue';
import { syncRouteSeo } from '../ui/seo';
import { open } from './helpers';

const ORIGIN = 'https://pora.milo-studio.org';

describe('SEO и микроразметка в index.html', () => {
  const html = readFileSync('index.html', 'utf8');
  const doc = new DOMParser().parseFromString(html, 'text/html');

  it('содержит yandex-verification, canonical, robots и twitter-теги', () => {
    expect(doc.querySelector('meta[name="yandex-verification"]')?.getAttribute('content')).toBe('84f212391815d3cf');
    expect(doc.querySelector('link[rel="canonical"]')?.getAttribute('href')).toBe(`${ORIGIN}/about`);
    expect(doc.querySelector('meta[name="robots"]')?.getAttribute('content')).toBe('index, follow');
    expect(doc.querySelector('meta[name="twitter:title"]')?.getAttribute('content')).toBeTruthy();
    expect(doc.querySelector('meta[name="twitter:description"]')?.getAttribute('content')).toBeTruthy();
    expect(doc.querySelector('meta[name="twitter:image"]')?.getAttribute('content')).toBe(`${ORIGIN}/og.jpg`);
  });

  it('содержит валидный JSON-LD с WebSite, Organization и SoftwareApplication', () => {
    const raw = doc.querySelector('script[type="application/ld+json"]')?.textContent ?? '';
    expect(raw).not.toBe('');
    const ld = JSON.parse(raw) as { '@context': string; '@graph': Array<{ '@type': string; url?: string }> };
    expect(ld['@context']).toBe('https://schema.org');
    const types = ld['@graph'].map((node) => node['@type']);
    expect(types).toEqual(expect.arrayContaining(['WebSite', 'Organization', 'SoftwareApplication']));
  });
});

describe('sitemap.xml и robots.txt', () => {
  it('sitemap.xml валиден и содержит только публичные индексируемые страницы', () => {
    expect(existsSync('public/sitemap.xml')).toBe(true);
    const xml = readFileSync('public/sitemap.xml', 'utf8');
    const locs = [...xml.matchAll(/<loc>(.*?)<\/loc>/g)].map((m) => m[1]);
    const lastmods = [...xml.matchAll(/<lastmod>(.*?)<\/lastmod>/g)].map((m) => m[1]);

    expect(locs).toEqual([
      `${ORIGIN}/about`,
      `${ORIGIN}/support`,
      `${ORIGIN}/privacy`,
      `${ORIGIN}/terms`,
      `${ORIGIN}/rights`,
    ]);
    expect(lastmods).toHaveLength(locs.length);
    for (const date of lastmods) expect(date).toMatch(/^\d{4}-\d{2}-\d{2}$/);
    expect(xml).not.toContain('<priority>');
    expect(xml).not.toContain('<changefreq>');
  });

  it('robots.txt ссылается на sitemap.xml и закрывает служебные разделы', () => {
    const robots = readFileSync('public/robots.txt', 'utf8');
    expect(robots).toContain(`Sitemap: ${ORIGIN}/sitemap.xml`);
    expect(robots).toContain('Disallow: /login');
  });
});

describe('динамическое SEO при переходах SPA', () => {
  beforeEach(() => {
    document.head.innerHTML = `
      <link rel="canonical" href="${ORIGIN}/about" />
      <meta name="robots" content="index, follow" />
      <meta property="og:url" content="${ORIGIN}/" />
    `;
  });

  it('ставит index, follow и canonical для публичных страниц', () => {
    syncRouteSeo({ path: '/support', name: 'SupportRoute', meta: { public: true, indexable: true } });
    expect(document.querySelector('link[rel="canonical"]')?.getAttribute('href')).toBe(`${ORIGIN}/support`);
    expect(document.querySelector('meta[name="robots"]')?.getAttribute('content')).toBe('index, follow');
    expect(document.querySelector('meta[property="og:url"]')?.getAttribute('content')).toBe(`${ORIGIN}/support`);
  });

  it('ставит noindex, nofollow для страниц входа и приватных маршрутов', () => {
    syncRouteSeo({ path: '/login', name: 'AuthRoute', meta: { public: true } });
    expect(document.querySelector('meta[name="robots"]')?.getAttribute('content')).toBe('noindex, nofollow');

    syncRouteSeo({ path: '/settings', name: 'SettingsRoute', meta: {} });
    expect(document.querySelector('meta[name="robots"]')?.getAttribute('content')).toBe('noindex, nofollow');
  });
});

describe('рекламные метки атрибуции', () => {
  beforeEach(() => {
    localStorage.clear();
    captureAttribution('https://pora.test/', '');
  });

  it('сохраняет yclid, gclid, fbclid и ym_cid вместе с UTM', () => {
    captureAttribution('https://pora.test/about?utm_source=yandex&yclid=1234567890&gclid=AbC_9&fbclid=fb1', '');
    expect(signUpAttribution()).toEqual({
      utm_source: 'yandex',
      yclid: '1234567890',
      gclid: 'abc_9',
      fbclid: 'fb1',
    });
  });
});

describe('Яндекс.Метрика и согласие на cookie', () => {
  beforeEach(() => {
    resetMetrikaForTest();
    resetCookieConsentForTest();
    document.head.innerHTML = '';
    delete (window as unknown as Record<string, unknown>).ym;
  });

  afterEach(() => {
    vi.restoreAllMocks();
    resetMetrikaForTest();
    resetCookieConsentForTest();
  });

  it('не грузит Метрику, пока на вопрос о cookie не ответили', () => {
    expect(initMetrika()).toBe(false);
    expect(document.querySelector('script[src*="mc.yandex.ru"]')).toBeNull();
    expect((window as unknown as { ym?: unknown }).ym).toBeUndefined();
  });

  it('не грузит Метрику при отказе («Только необходимые»)', () => {
    setCookieConsent('necessary');
    expect(initMetrika()).toBe(false);
    expect(document.querySelector('script[src*="mc.yandex.ru"]')).toBeNull();
  });

  it('ничего не грузит без ID счётчика', () => {
    setCookieConsent('accepted');
    expect(initMetrika('')).toBe(false);
    expect(document.querySelector('script[src*="mc.yandex.ru"]')).toBeNull();
  });

  it('не грузится для поисковых роботов', () => {
    setCookieConsent('accepted');
    vi.spyOn(navigator, 'userAgent', 'get').mockReturnValue('Mozilla/5.0 (compatible; YandexBot/3.0)');
    expect(initMetrika('12345678')).toBe(false);
    expect(document.querySelector('script[src*="mc.yandex.ru"]')).toBeNull();
  });

  it('после согласия подключает tag.js с ID 115977721 и отправляет hit/reachGoal', () => {
    setCookieConsent('accepted');
    expect(initMetrika()).toBe(true);
    const script = document.querySelector('script[src="https://mc.yandex.ru/metrika/tag.js?id=115977721"]') as HTMLScriptElement | null;
    expect(script).not.toBeNull();
    expect(script?.async).toBe(true);

    const calls = ((window as unknown as { ym?: { a?: unknown[][] } }).ym?.a) ?? [];
    expect(calls[0]).toEqual([
      115977721,
      'init',
      {
        ssr: true,
        webvisor: true,
        clickmap: true,
        ecommerce: 'dataLayer',
        referrer: document.referrer,
        url: location.href,
        accurateTrackBounce: true,
        trackLinks: true,
      },
    ]);

    trackMetrikaHit('/about', { title: 'Pora', referer: `${ORIGIN}/` });
    reachMetrikaGoal('session_start', { screen: 'GroupsRoute' });

    expect(calls[1]).toEqual([115977721, 'hit', '/about', { title: 'Pora', referer: `${ORIGIN}/` }]);
    expect(calls[2]).toEqual([115977721, 'reachGoal', 'session_start', { screen: 'GroupsRoute' }]);

    // После отказа новые события не отправляются.
    setCookieConsent('necessary');
    trackMetrikaHit('/support');
    reachMetrikaGoal('ai_chat_opened');
    expect(calls).toHaveLength(3);
  });

  it('редирект гостя с / на /about сохраняет параметры проверки _ym_status-check', async () => {
    clearTokens();
    await router.push('/?_ym_status-check=115977721&utm_source=yandex');
    expect(router.currentRoute.value.path).toBe('/about');
    expect(router.currentRoute.value.query).toEqual({
      '_ym_status-check': '115977721',
      utm_source: 'yandex',
    });
  });

  it('CookieBanner скрывается при выборе и открывается заново после сброса', async () => {
    const page = await open(CookieBanner, '/about');
    await vi.waitFor(() => expect(page.find('.cookie-banner').exists()).toBe(true));

    await page.find('.cookie-btn:not(.primary)').trigger('click');
    expect(cookieConsent.value).toBe('necessary');
    expect(page.find('.cookie-banner').exists()).toBe(false);
    expect(document.querySelector('script[src*="mc.yandex.ru"]')).toBeNull();

    clearCookieConsent();
    await vi.waitFor(() => expect(page.find('.cookie-banner').exists()).toBe(true));

    await page.find('.cookie-btn.primary').trigger('click');
    expect(cookieConsent.value).toBe('accepted');
    expect(page.find('.cookie-banner').exists()).toBe(false);
    expect(document.querySelector('script[src="https://mc.yandex.ru/metrika/tag.js?id=115977721"]')).not.toBeNull();
    page.unmount();
  });
});

describe('CSP в nginx.conf для Яндекс.Метрики', () => {
  it('разрешает mc.yandex.ru и yastatic.net без unsafe-inline в script-src', () => {
    const conf = readFileSync('nginx.conf', 'utf8');
    const scriptSrc = conf.match(/script-src[^;]+/)?.[0] ?? '';
    expect(scriptSrc).toContain('https://mc.yandex.ru');
    expect(scriptSrc).toContain('https://yastatic.net');
    expect(scriptSrc).not.toContain('unsafe-inline');
    expect(conf).toContain('strict-origin-when-cross-origin');
  });
});
