/** Подсказки поверх экранов: какие есть и что уже показано. */
import type { MessageKey } from '../i18n';
import { readJson, writeJson } from './storage';

export type Tour = 'home' | 'list';

export interface Hint {
  /** Значение data-hint у того, что подсвечиваем. */
  target: string;
  title: MessageKey;
  body: MessageKey;
}

export const tours: Record<Tour, Hint[]> = {
  home: [
    { target: 'home-list', title: 'hintHomeListTitle', body: 'hintHomeListBody' },
    { target: 'home-new', title: 'hintHomeNewListTitle', body: 'hintHomeNewListBody' },
    { target: 'home-bell', title: 'hintHomeBellTitle', body: 'hintHomeBellBody' },
  ],
  list: [
    { target: 'list-add', title: 'hintListAddTitle', body: 'hintListAddBody' },
    { target: 'list-tile', title: 'hintListTileTitle', body: 'hintListTileBody' },
    { target: 'list-shop', title: 'hintListShopTitle', body: 'hintListShopBody' },
    { target: 'list-more', title: 'hintListMoreTitle', body: 'hintListMoreBody' },
  ],
};

const key = (tour: Tour) => `pora-hint-tour-seen-${tour}`;

export const isSeen = (tour: Tour): boolean => readJson(key(tour), false);
export const markSeen = (tour: Tour): void => writeJson(key(tour), true);
export const replayTours = (): void => (Object.keys(tours) as Tour[]).forEach((tour) => localStorage.removeItem(key(tour)));
