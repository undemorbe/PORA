/** Логика приложения, собранная из Dart (engine/core.dart). */
import { shallowReactive } from 'vue';
import '../generated/core.js';

interface RawCore {
  matchProduct(name: string): string;
  productKey(name: string): string;
  knowsProduct(name: string): boolean;
  learnProduct(key: string, art: string, section: string): boolean;
  quickAdd(input: string): string;
  inviteCode(input: string): string | null | undefined;
  checkLogin(login: string): boolean;
  checkPassword(password: string, login: string): PasswordIssue | null | undefined;
  defaults: string;
}

export type PasswordIssue = 'tooShort' | 'tooLong' | 'sameAsLogin';

export interface ProductKind {
  art: string;
  tint: string;
  section: string;
  /** false — товар незнакомый, показываем пакет. */
  known: boolean;
}

export interface QuickItem {
  /** Исходный текст — возвращаем его в поле, если добавить не вышло. */
  source: string;
  name: string;
  quantity: number;
  unit: string;
  section: string;
}

const raw = (globalThis as unknown as { poraCore: RawCore }).poraCore;
const kinds = new Map<string, ProductKind>();
/** Растёт, когда каталог узнаёт новые товары: показанные картинки обновляются. */
const learned = shallowReactive({ count: 0 });

export function matchProduct(name: string): ProductKind {
  void learned.count;
  let kind = kinds.get(name);
  if (!kind) {
    kind = JSON.parse(raw.matchProduct(name)) as ProductKind;
    kinds.set(name, kind);
  }
  return kind;
}

/** Название без регистра и знаков: по нему запоминаются картинки. */
export const productKey = (name: string): string => raw.productKey(name);
/** Товар есть в самом каталоге, а не только запомнен. */
export const knowsProduct = (name: string): boolean => raw.knowsProduct(name);

/** Запоминает картинку и раздел; false — такой картинки на сайте нет. */
export function learnProduct(name: string, art: string, section: string): boolean {
  if (!raw.learnProduct(raw.productKey(name), art, section)) return false;
  kinds.clear();
  learned.count++;
  return true;
}

export const checkLogin = (login: string): boolean => raw.checkLogin(login);
/** null — пароль подходит. */
export const checkPassword = (password: string, login: string): PasswordIssue | null => raw.checkPassword(password, login) ?? null;

export const parseQuickAdd = (input: string): QuickItem[] => JSON.parse(raw.quickAdd(input));

export const parseInviteCode = (input: string): string | null => raw.inviteCode(input) ?? null;

export const defaults: {
  units: string[];
  sections: string[];
  section: string;
  remindDaysMin: number;
  remindDaysMax: number;
} = JSON.parse(raw.defaults);
