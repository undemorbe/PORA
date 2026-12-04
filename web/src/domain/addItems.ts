/** Добавление товаров и рецептов в список. */
import { ApiError } from '../api/client';
import { pora } from '../api/pora';
import type { NewItem } from '../api/types';
import { useUsage } from '../stores/usage';
import type { Ingredient } from './assistant';
import { defaults, matchProduct } from './core';
import { newItem } from './shopping';

export const MAX_NAME = 100;

export async function addItem(list: string, item: NewItem): Promise<void> {
  await pora.addItem(list, item);
  useUsage().record('added', { section: item.section });
}

/** Добавляет ингредиенты; возвращает, сколько не получилось. */
export async function addIngredients(list: string, ingredients: Ingredient[]): Promise<number> {
  let failed = 0;
  for (const { name, shopping } of ingredients) {
    const title = [...name.trim()].slice(0, MAX_NAME).join('');
    try {
      await addItem(list, newItem({ name: title, section: matchProduct(title).section || defaults.section, ...shopping }));
    } catch (e) {
      failed++;
      // Связи нет — остальные тоже не дойдут.
      if (e instanceof ApiError && e.status === 0) return failed + ingredients.length - ingredients.findIndex((i) => i.name === name) - 1;
    }
  }
  return failed;
}
