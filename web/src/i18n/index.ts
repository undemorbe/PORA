/** Переводы приложения (ARB) и несколько строк сайта. */
import { ref, shallowRef } from 'vue';
import type messagesRu from '../generated/locales/ru.json';
import { defaults } from '../domain/core';
import { extra, type ExtraKey } from './extra';
import { formatMessage, type Params } from './icu';

export const locales = { ru: 'Русский', en: 'English', de: 'Deutsch', fr: 'Français', zh: '中文' } as const;
export type Locale = keyof typeof locales;
export type MessageKey = Exclude<keyof typeof messagesRu, '@@locale'> | ExtraKey;

const KEY = 'pora-locale';
const files = import.meta.glob<{ default: Record<string, string> }>('../generated/locales/*.json');

export const locale = ref<Locale>('en');
const messages = shallowRef<Record<string, string>>({});

export const isLocale = (value: string | null | undefined): value is Locale => !!value && value in locales;

/** Сохранённый язык, иначе первый подходящий язык браузера. */
export function preferredLocale(): Locale {
  const saved = localStorage.getItem(KEY);
  if (isLocale(saved)) return saved;
  return navigator.languages.map((l) => l.slice(0, 2)).find(isLocale) ?? 'en';
}

async function load(next: Locale): Promise<void> {
  const file = await files[`../generated/locales/${next}.json`]!();
  messages.value = { ...file.default, ...extra[next] };
  locale.value = next;
  document.documentElement.lang = next;
}

export const initLocale = () => load(preferredLocale());

export async function setLocale(next: Locale): Promise<void> {
  await load(next);
  localStorage.setItem(KEY, next);
}

export function t(key: MessageKey, params: Params = {}): string {
  return formatMessage(messages.value[key] ?? key, params, locale.value);
}

const unitKeys: Record<string, MessageKey> = {
  шт: 'unitPcs', г: 'unitG', кг: 'unitKg', мл: 'unitMl', л: 'unitL', уп: 'unitPack',
};
const sectionKeys: Record<string, MessageKey> = {
  'Овощи и фрукты': 'sectionProduce',
  Молочное: 'sectionDairy',
  'Мясо и рыба': 'sectionMeat',
  Бакалея: 'sectionPantry',
  Напитки: 'sectionDrinks',
  Хлеб: 'sectionBread',
  [defaults.section]: 'sectionMisc',
  Прочее: 'sectionOther',
};

/** В базе единицы и разделы хранятся по-русски; переводится только показ. */
const translated = (keys: Record<string, MessageKey>, value: string) => {
  const key = keys[value.trim()];
  return key ? t(key) : value.trim();
};
export const unitName = (unit: string) => translated(unitKeys, unit);
export const sectionName = (section: string) => translated(sectionKeys, section);
export const quantityText = (quantity: number, unit: string) => `${quantity} ${unitName(unit)}`.trim();

export function formatDate(value: string | Date, options: Intl.DateTimeFormatOptions): string {
  return new Intl.DateTimeFormat(locale.value, options).format(new Date(value));
}
