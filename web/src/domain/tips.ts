/** Совет дня: темы и сам совет. */
import { track } from '../api/events';
import type { MessageKey } from '../i18n';
import { locale, t } from '../i18n';
import { useSession } from '../stores/session';
import { useStatistics } from '../stores/statistics';
import { dayKey } from '../stores/usage';
import { generateTip } from './assistant';
import { ACCOUNT_PREFIX, readJson, writeJson } from './storage';

const TOPICS_KEY = `${ACCOUNT_PREFIX}tip-topics`;
const TIP_KEY = `${ACCOUNT_PREFIX}tip`;
const FALLBACK_COUNT = 10;

export const predefinedTopics = [
  'tipTopicHerbs', 'tipTopicBaking', 'tipTopicSoups', 'tipTopicMeat', 'tipTopicFish', 'tipTopicVegetables',
  'tipTopicStorage', 'tipTopicKitchenHacks', 'tipTopicSpices', 'tipTopicDough', 'tipTopicBreakfast', 'tipTopicDinner',
] as const satisfies readonly MessageKey[];

export interface Topics {
  off: string[];
  custom: string[];
}

export const readTopics = (): Topics => ({ off: [], custom: [], ...readJson<Partial<Topics>>(TOPICS_KEY, {}) });
export const saveTopics = (topics: Topics) => writeJson(TOPICS_KEY, topics);

const pick = <T>(list: readonly T[]): T | undefined => list[Math.floor(Math.random() * list.length)];

export function randomTopic(): string {
  const { off, custom } = readTopics();
  return pick([...predefinedTopics.filter((key) => !off.includes(key)).map((key) => t(key)), ...custom]) ?? t('aiTipOfDayTopic');
}

const fallback = () => t(`fallbackTip${1 + Math.floor(Math.random() * FALLBACK_COUNT)}` as MessageKey);

/** Совет на сегодня. Без Premium и при сбое — готовый. */
export async function tipOfDay(fresh = false): Promise<string> {
  const today = `${dayKey(new Date())}-${locale.value}`;
  const saved = readJson<{ day?: string; text?: string }>(TIP_KEY, {});
  if (!fresh && saved.day === today && saved.text) return saved.text;
  const session = useSession();
  try {
    if (!(await session.hasPremium())) return fallback();
    const { products, brief } = useStatistics();
    const text = await generateTip({ topic: randomTopic(), language: locale.value, products, brief });
    if (session.signedIn) writeJson(TIP_KEY, { day: today, text });
    track('ai_tip_generated');
    return text;
  } catch {
    return fallback();
  }
}
