/** Правила списка: порядок товаров, режим «В магазине», правка товара. */
import type { Item, ListInfo, NewItem, Person } from '../api/types';
import { defaults, type QuickItem } from './core';

/** Товары списка одним массивом: сначала то, что осталось купить. */
export function flattenList(list: ListInfo): Item[] {
  const all = (list.sections ?? []).flatMap((s) => (s.items ?? []).map((i) => ({ ...i, section: i.section || s.name })));
  return [...all.filter((i) => !i.checked), ...all.filter((i) => i.checked)];
}

/** Порядок в магазине: отложенные товары уходят в конец. */
export function shopOrder<T extends { id: string }>(toBuy: T[], later: string[]): T[] {
  const byId = new Map(toBuy.map((i) => [i.id, i]));
  return [...toBuy.filter((i) => !later.includes(i.id)), ...later.flatMap((id) => byId.get(id) ?? [])];
}

export const postpone = (later: string[], id: string): string[] => [...later.filter((x) => x !== id), id];

/** Граммы и миллилитры меняем сотнями, остальное — по одному. */
export const quantityStep = (unit: string): number => (unit === 'г' || unit === 'мл' ? 100 : 1);

/** Запрос на изменение: PUT перезаписывает все поля, поэтому шлём все. */
export function itemBody(item: Omit<Item, 'id'>): NewItem {
  return {
    name: item.name,
    section: item.section,
    quantity: Math.max(1, item.quantity),
    unit: item.unit || defaults.units[0]!,
    priority: item.priority,
    urgent: item.urgent,
    checked: item.checked,
    'remind-every-days': item['remind-every-days'] || null,
  };
}

export const newItem = (item: Pick<QuickItem, 'name' | 'quantity' | 'unit' | 'section'>): NewItem =>
  itemBody({ ...item, priority: 1, urgent: false, checked: false, 'remind-every-days': null });

export const personName = (p: Person): string =>
  [p.name, p.surname].filter(Boolean).join(' ') || p.email || p.phone || '';
