/** Логика приложения, собранная из Dart (engine/core.dart). */
import '../generated/core.js';

interface RawCore {
  matchProduct(name: string): string;
  quickAdd(input: string): string;
  inviteCode(input: string): string | null | undefined;
  defaults: string;
}

export interface ProductKind {
  art: string;
  tint: string;
  section: string;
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

export function matchProduct(name: string): ProductKind {
  let kind = kinds.get(name);
  if (!kind) {
    kind = JSON.parse(raw.matchProduct(name)) as ProductKind;
    kinds.set(name, kind);
  }
  return kind;
}

export const parseQuickAdd = (input: string): QuickItem[] => JSON.parse(raw.quickAdd(input));

export const parseInviteCode = (input: string): string | null => raw.inviteCode(input) ?? null;

export const defaults: {
  units: string[];
  sections: string[];
  section: string;
  remindDaysMin: number;
  remindDaysMax: number;
} = JSON.parse(raw.defaults);
