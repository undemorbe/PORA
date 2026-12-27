/** Совет дня: темы и сам совет. */
import { track } from '../api/events';
import type { MessageKey } from '../i18n';
import { locale, t } from '../i18n';
import { useSession } from '../stores/session';
import { useStatistics } from '../stores/statistics';
import { dayKey } from '../stores/usage';
import { generateTips } from './assistant';
import { ACCOUNT_PREFIX, readJson, writeJson } from './storage';

const TOPICS_KEY = `${ACCOUNT_PREFIX}tip-topics`;
const TIP_KEY = `${ACCOUNT_PREFIX}tip`;
const STOCK_KEY = `${ACCOUNT_PREFIX}tip-stock`;
const FALLBACK_COUNT = 10;
/** Осталось столько советов — пора просить новые. */
const REFILL_AT = 1;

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

function activeTopics(): string[] {
  const { off, custom } = readTopics();
  const topics = [...predefinedTopics.filter((key) => !off.includes(key)).map((key) => t(key)), ...custom];
  return topics.length ? topics : [t('aiTipOfDayTopic')];
}

const fallback = () => t(`fallbackTip${1 + Math.floor(Math.random() * FALLBACK_COUNT)}` as MessageKey);

/** Запас советов: следующий показываем сразу, а новые подгружаем заранее. */
interface Stock {
  id: string;
  /** День, язык, темы и аллергены: с другими советы не годятся. */
  settings: string;
  tips: string[];
}

const readStock = () => readJson<Partial<Stock>>(STOCK_KEY, {});

let loading: { id: string; done: Promise<void> } | undefined;

/** Дополняет запас; пока ответ идёт, второй раз не спрашивает. */
function refill(id: string, request: Parameters<typeof generateTips>[0]): Promise<void> {
  if (loading?.id === id) return loading.done;
  const done = generateTips(request)
    .then((tips) => {
      const stock = readStock();
      // Пока ждали, пользователь вышел или сменил темы — советы уже не его.
      if (stock.id === id) writeJson(STOCK_KEY, { ...stock, tips: [...(stock.tips ?? []), ...tips] });
    })
    .finally(() => {
      if (loading?.id === id) loading = undefined;
    });
  loading = { id, done };
  return done;
}

async function nextTip(today: string): Promise<string> {
  const { products, brief } = useStatistics();
  const request = { topics: activeTopics(), language: locale.value, products, brief };
  const settings = JSON.stringify([today, request.topics, brief]);
  let stock = readStock();
  if (stock.settings !== settings) {
    stock = { id: `${Date.now()}-${Math.random()}`, settings, tips: [] };
    writeJson(STOCK_KEY, stock);
  }
  const id = stock.id!;
  if (!stock.tips?.length) {
    await refill(id, request);
    stock = readStock();
  }
  const [tip, ...rest] = stock.id === id ? stock.tips! : [];
  if (!tip) throw new Error('no tips left');
  writeJson(STOCK_KEY, { ...stock, tips: rest });
  if (rest.length <= REFILL_AT) void refill(id, request).catch(() => undefined);
  return tip;
}

/** Совет на сегодня. Без Premium и при сбое — готовый. */
export async function tipOfDay(fresh = false): Promise<string> {
  const today = `${dayKey(new Date())}-${locale.value}`;
  const saved = readJson<{ day?: string; text?: string }>(TIP_KEY, {});
  if (!fresh && saved.day === today && saved.text) return saved.text;
  const session = useSession();
  try {
    if (!(await session.hasPremium())) return fallback();
    const text = await nextTip(today);
    if (session.signedIn) writeJson(TIP_KEY, { day: today, text });
    track('ai_tip_generated');
    return text;
  } catch {
    return fallback();
  }
}
