import { checkLogin, checkPassword, learnProduct, matchProduct, defaults, parseInviteCode, parseQuickAdd } from '../domain/core';
import { extractRecipe, generateWeekMenu, menuPurchases, parseMenu, scrapeRecipe, usageSummary, type Meal } from '../domain/assistant';
import { setTokens } from '../api/client';
import { item } from './helpers';

describe('логика из Dart', () => {
  it('узнаёт товар, разбирает ввод и код приглашения', () => {
    expect(matchProduct('Молоко')).toMatchObject({ section: 'Молочное' });
    expect(matchProduct('Томатный сок').section).toBe('Напитки');
    expect(parseQuickAdd('картошка 0,5 кг, хлеб')).toMatchObject([
      { name: 'Картошка', quantity: 500, unit: 'г' },
      { name: 'Хлеб', quantity: 1, unit: 'шт' },
    ]);
    expect(parseInviteCode('https://x.ru/api/families/join/abc123')).toBe('abc123');
    expect(parseInviteCode('нет')).toBeNull();
    expect(defaults.units).toContain('кг');
  });

  it('достаёт рецепт из ответа AI', async () => {
    const result = await extractRecipe('Вот.<recipe>{"title":"Суп","ingredients":[{"name":"Картофель","quantity":"0.5","unit":"кг"}]}</recipe>');
    expect(result.text).toBe('Вот.');
    expect(result.recipe?.ingredients[0]).toMatchObject({ name: 'Картофель', shopping: { quantity: 500, unit: 'г' } });
  });

  it('импортирует рецепт через загрузчик бэкенда', async () => {
    setTokens({ 'access-token': 'a', 'refresh-token': 'r' });
    const html = `<html lang="ru"><head><title>Блины</title><script type="application/ld+json">${JSON.stringify({
      '@context': 'https://schema.org', '@type': 'Recipe', name: 'Блины', recipeIngredient: ['200 г муки', '500 мл молока', '2 яйца'],
    })}</script></head><body></body></html>`;
    const fetchMock = vi.fn(async (url: string, init: RequestInit) => {
      if (url !== '/api/recipes/page') return new Response('{"code":"PREMIUM_REQUIRED"}', { status: 403 });
      const asked = JSON.parse(String(init.body)).url as string;
      return Response.json({ status: 200, url: asked, 'content-type': 'text/html; charset=utf-8', body: Buffer.from(html).toString('base64') });
    });
    vi.stubGlobal('fetch', fetchMock);
    const { recipe } = await scrapeRecipe('https://example.com/bliny', 'ru');
    expect(recipe?.title).toBe('Блины');
    expect(recipe?.ingredients).toHaveLength(3);
    expect(recipe?.ingredients[0]!.shopping).toEqual({ quantity: 200, unit: 'г' });
    expect(await scrapeRecipe('не ссылка', 'ru')).toEqual({ error: 'invalidUrl' });
  });

  it('считает сводку пользования', async () => {
    const summary = await usageSummary({
      days: [{ date: '2026-12-03', added: 4, bought: 2, 'bought-names': { Хлеб: 2 } }],
      period: 7, now: '2026-12-04T12:00:00Z', logins: [],
    });
    expect(summary).toMatchObject({ added: 4, completionRate: 0.5, currentStreak: 1, topBought: [{ name: 'Хлеб', count: 2 }] });
    expect(summary.series).toHaveLength(7);
  });

  it('проверяет логин и пароль', () => {
    expect(checkLogin(' Boris.s ')).toBe(true);
    expect(checkLogin('ив')).toBe(false);
    expect(checkPassword('short', 'boris')).toBe('tooShort');
    expect(checkPassword('boris-login', 'Boris-Login')).toBe('sameAsLogin');
    expect(checkPassword('ж'.repeat(40), 'boris')).toBe('tooLong');
    expect(checkPassword('long enough', 'boris')).toBeNull();
  });

  it('запоминает картинку незнакомого товара', () => {
    expect(matchProduct('Кракозябра').known).toBe(false);
    expect(learnProduct('Кракозябра', 'такой картинки нет', '')).toBe(false);
    const { art } = matchProduct('Молоко');
    expect(learnProduct('Кракозябра', art, 'Напитки')).toBe(true);
    expect(matchProduct('Кракозябра')).toMatchObject({ art, section: 'Напитки', known: true });
  });

  it('составляет меню, при сбое оставляет готовое и продолжает', async () => {
    setTokens({ 'access-token': 'a', 'refresh-token': 'r' });
    let fail = false;
    const asked: string[] = [];
    vi.stubGlobal('fetch', vi.fn(async (_url: string, init: RequestInit) => {
      if (fail) return new Response('{"code":"AI_LIMIT_REACHED"}', { status: 429 });
      fail = asked.length === 0;
      const { messages, feature } = JSON.parse(String(init.body)) as { messages: { content: string }[]; feature?: string };
      expect(feature).toBe('week-menu');
      asked.push(messages[1]!.content);
      const slots = [...messages[1]!.content.split('\n')[0]!.matchAll(/(\d) (breakfast|lunch|dinner)/g)];
      const content = slots.map(([, day, type]) => `${day}|${type}|Каша|300|рис=80 g;молоко=200 ml`).join('\n');
      return Response.json({ choices: [{ message: { content } }] });
    }));
    const request = { language: 'ru', cuisine: 'Русская', wishes: '', products: [], brief: [] };
    let meals: Meal[] = [];
    await expect(generateWeekMenu({ ...request, meals: [] }, (ready) => (meals = ready))).rejects.toMatchObject({ code: 'AI_LIMIT_REACHED' });
    expect(meals).toHaveLength(12);
    expect(meals[0]).toMatchObject({ day: 1, type: 'breakfast', title: 'Каша', portion: 300, ingredients: [{ name: 'рис', amount: 80, unit: 'г' }, {}] });
    fail = false;
    await generateWeekMenu({ ...request, meals: meals.map((m) => m.line) }, (ready) => (meals = ready));
    expect(meals).toHaveLength(21);
    expect(asked[0]).toContain('Cuisine: Русская');
    expect(asked[1]).not.toContain('1 breakfast');
    const lines = meals.map((m) => m.line);
    expect(await parseMenu([...lines, 'мусор'])).toEqual(meals);
    const purchases = await menuPurchases(lines, 2, [item('1', { name: 'Молоко', quantity: 9, unit: 'л' })]);
    expect(purchases).toEqual([
      { key: 'рис|г', name: 'рис', quantity: 3360, unit: 'г', dishes: 21, available: false },
      { key: 'молоко|мл', name: 'молоко', quantity: 8400, unit: 'мл', dishes: 21, available: true },
    ]);
  });
});
