/** Импорт рецептов, Pora AI и сводка статистики: логика приложения из Dart. */
import { ApiError } from '../api/client';
import { pora } from '../api/pora';
import type { BriefItem, Item } from '../api/types';
import type { UsageDay } from '../stores/usage';
import { aiConfig } from './aiConfig';

type Ask = (request: string) => Promise<string>;

interface RawAssistant {
  scrapeRecipe(url: string, language: string, loadPage: Ask, ask: Ask): Promise<string>;
  extractRecipe(text: string): string;
  chat(request: string, ask: Ask): Promise<string>;
  tips(request: string, ask: Ask): Promise<string>;
  weekMenu(request: string, ask: Ask, onProgress: (meals: string) => void): Promise<string>;
  parseMenu(request: string): string;
  menuPurchases(request: string): string;
  usageSummary(request: string): string;
}

export interface Ingredient {
  name: string;
  quantity: string | null;
  unit: string | null;
  note: string | null;
  /** Количество в единицах списка покупок. */
  shopping: { quantity: number; unit: string };
}

export interface Recipe {
  title: string;
  servings: string | null;
  ingredients: Ingredient[];
}

export interface Meal {
  /** Запись блюда для хранения и следующих запросов. */
  line: string;
  /** 1 — понедельник. */
  day: number;
  type: 'breakfast' | 'lunch' | 'dinner';
  title: string;
  /** Вес порции, граммы. */
  portion: number;
  /** Продукты на одну порцию. */
  ingredients: { name: string; amount: number; unit: string }[];
}

/** Строка покупок на неделю. */
export interface MenuPurchase {
  key: string;
  name: string;
  quantity: number;
  unit: string;
  /** В скольких блюдах используется. */
  dishes: number;
  /** Уже куплено или есть в списке. */
  available: boolean;
}

/** Завтрак, обед и ужин на семь дней. */
export const MENU_SIZE = 21;

export interface ChatMessage {
  role: 'user' | 'assistant';
  content: string;
}

export interface Count {
  name: string;
  count: number;
}

export interface UsageSummary {
  periodDays: number;
  opens: number;
  minutes: number;
  avgSessionMinutes: number | null;
  added: number;
  bought: number;
  deleted: number;
  listsOpened: number;
  listsCreated: number;
  recipes: number;
  aiMessages: number;
  activeDays: number;
  completionRate: number | null;
  addedDelta: number | null;
  boughtDelta: number | null;
  activeDaysDelta: number | null;
  currentStreak: number;
  bestStreak: number;
  series: { start: string; added: number; bought: number }[];
  dayParts: Record<'morning' | 'afternoon' | 'evening' | 'night', number>;
  peakDayPart: 'morning' | 'afternoon' | 'evening' | 'night' | null;
  peakWeekday: number | null;
  topBought: Count[];
  topSections: Count[];
  heatmap: Record<string, number>;
}

export type RecipeError = 'invalidUrl' | 'http' | 'noIngredients' | 'youtube' | 'ai';

let raw: Promise<RawAssistant> | undefined;

function assistant(): Promise<RawAssistant> {
  raw ??= import('../generated/assistant.js').then(
    () => (globalThis as unknown as { poraAssistant: RawAssistant }).poraAssistant,
    (e) => {
      raw = undefined;
      throw e;
    },
  );
  return raw;
}

const pageLoader = (onError: (e: unknown) => void): Ask => async (request) => {
  try {
    return JSON.stringify(await pora.recipePage(JSON.parse(request)));
  } catch (e) {
    onError(e);
    return JSON.stringify({ status: 502 });
  }
};

const sleep = (ms: number) => new Promise((resolve) => setTimeout(resolve, ms));
const RETRIES = 2;

/** Запрос к AI с повтором временных сбоев; ошибку отдаёт через onError. */
function asker(model: 'chat' | 'tips', onError: (e: unknown) => void = () => undefined): Ask {
  return async (request) => {
    const body = JSON.parse(request) as { feature?: string };
    for (let attempt = 0; ; attempt++) {
      try {
        return JSON.stringify({ content: await aiConfig.complete(model, body) });
      } catch (e) {
        const status = e instanceof ApiError ? e.status : 0;
        if (attempt >= RETRIES || status < 500) {
          onError(e);
          return '{}';
        }
        await sleep(700 * 2 ** attempt);
      }
    }
  };
}

export interface AiContext {
  products: Item[];
  brief: BriefItem[];
}

export async function askPora(request: AiContext & { history: ChatMessage[]; language: string; summary?: string }): Promise<string> {
  let error: unknown;
  const engine = await assistant();
  const result = JSON.parse(await engine.chat(JSON.stringify(request), asker('chat', (e) => (error = e)))) as { content: string | null };
  const content = result.content?.trim();
  if (!content) throw error ?? new ApiError(502, 'AI_UNAVAILABLE', 'empty');
  return content;
}

/** Сразу несколько советов дня. */
export async function generateTips(request: AiContext & { topics: string[]; language: string }): Promise<string[]> {
  let error: unknown;
  const engine = await assistant();
  const { tips } = JSON.parse(await engine.tips(JSON.stringify(request), asker('tips', (e) => (error = e)))) as { tips: string[] };
  if (!tips.length) throw error ?? new ApiError(502, 'AI_UNAVAILABLE', 'empty');
  return tips;
}

/** Составляет меню или дополняет `meals`; готовое после каждой части — в onProgress. */
export async function generateWeekMenu(
  request: AiContext & { language: string; cuisine: string; wishes: string; meals: string[] },
  onProgress: (meals: Meal[]) => void,
): Promise<void> {
  let error: unknown;
  const engine = await assistant();
  const ask = asker('chat', (e) => (error = e));
  const result = JSON.parse(await engine.weekMenu(JSON.stringify(request), ask, (meals) => onProgress(JSON.parse(meals)))) as { complete: boolean };
  if (!result.complete) throw error ?? new ApiError(502, 'MENU_INCOMPLETE', 'incomplete');
}

export async function parseMenu(meals: string[]): Promise<Meal[]> {
  return JSON.parse((await assistant()).parseMenu(JSON.stringify({ meals })));
}

export async function menuPurchases(meals: string[], servings: number, products: Item[]): Promise<MenuPurchase[]> {
  return JSON.parse((await assistant()).menuPurchases(JSON.stringify({ meals, servings, products })));
}

/** `cause` — ответ сервера, который помешал: по нему видно, что дело в связи или в лимите AI. */
export async function scrapeRecipe(url: string, language: string): Promise<{ recipe?: Recipe; error?: RecipeError; cause?: unknown }> {
  const causes: { page?: unknown; ai?: unknown } = {};
  const engine = await assistant();
  const result = JSON.parse(
    await engine.scrapeRecipe(url, language, pageLoader((e) => (causes.page = e)), asker('chat', (e) => (causes.ai = e))),
  ) as { recipe?: Recipe; error?: RecipeError };
  const cause = result.error === 'ai' ? causes.ai : result.error === 'http' ? causes.page : undefined;
  return cause ? { ...result, cause } : result;
}

export async function extractRecipe(text: string): Promise<{ text: string; recipe: Recipe | null }> {
  return JSON.parse((await assistant()).extractRecipe(text));
}

export async function usageSummary(request: { days: UsageDay[]; period: number; now: string; logins: string[] }): Promise<UsageSummary> {
  return JSON.parse((await assistant()).usageSummary(JSON.stringify(request)));
}
