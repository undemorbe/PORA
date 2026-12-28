/** Добавление товаров и рецептов в список. */
import { ApiError } from '../api/client';
import { pora } from '../api/pora';
import type { NewItem } from '../api/types';
import { t } from '../i18n';
import { useUsage } from '../stores/usage';
import { failureText, type Failure } from '../ui/failure';
import type { Ingredient } from './assistant';
import { defaults, matchProduct } from './core';
import { newItem } from './shopping';

export const MAX_NAME = 100;

export async function addItem(list: string, item: NewItem): Promise<void> {
  await pora.addItem(list, item);
  useUsage().record('added', { section: item.section });
}

/** Добавляет ингредиенты; `failure` объясняет, почему добавилось не всё. */
export async function addIngredients(list: string, ingredients: Ingredient[]): Promise<{ added: number; failure: Failure | null }> {
  let failed = 0;
  let problem: unknown;
  for (const [i, { name, shopping }] of ingredients.entries()) {
    const title = [...name.trim()].slice(0, MAX_NAME).join('');
    try {
      await addItem(list, newItem({ name: title, section: matchProduct(title).section || defaults.section, ...shopping }));
    } catch (e) {
      failed++;
      problem = e;
      // Связи нет — остальные тоже не дойдут.
      if (e instanceof ApiError && e.status === 0) {
        failed += ingredients.length - i - 1;
        break;
      }
    }
  }
  const added = ingredients.length - failed;
  if (!failed) return { added, failure: null };
  const failure = added ? { title: t('errorRecipePartly'), hint: t('errorRecipePartlyHint') } : failureText(problem, 'quickAddFailed');
  return { added, failure };
}
