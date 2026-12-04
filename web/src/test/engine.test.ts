import { matchProduct, defaults, parseInviteCode, parseQuickAdd } from '../domain/core';
import { extractRecipe, scrapeRecipe, usageSummary } from '../domain/assistant';
import { setTokens } from '../api/client';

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
});
