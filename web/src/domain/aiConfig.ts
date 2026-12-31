/** Кому уходят запросы к AI: серверу Pora или OpenRouter со своим ключом. */
import { ApiError } from '../api/client';
import { pora } from '../api/pora';
import { useSession } from '../stores/session';
import { cleanAnswer } from './aiAnswer';
import { ACCOUNT_PREFIX, readJson, writeJson } from './storage';

const KEY = `${ACCOUNT_PREFIX}ai`;
const DEFAULT_MODEL = 'openai/gpt-4o-mini';

export interface OwnAi {
  key: string;
  chat: string;
  tips: string;
}

const empty: OwnAi = { key: '', chat: '', tips: '' };

interface Completion {
  choices?: { message?: { content?: string } }[];
}

export const aiConfig = {
  read: (): OwnAi => ({ ...empty, ...readJson<Partial<OwnAi>>(KEY, {}) }),
  save(value: OwnAi): void {
    writeJson(KEY, { key: value.key.trim(), chat: value.chat.trim(), tips: value.tips.trim() });
  },
  reset: () => localStorage.removeItem(KEY),

  async complete(purpose: 'chat' | 'tips', { feature, 'cache-key': cacheKey, ...body }: { feature?: string; 'cache-key'?: string }): Promise<string> {
    const own = this.read();
    // `feature` и `cache-key` понимает только сервер Pora, OpenRouter эти поля не знает.
    // Как в приложении: AI входит в Premium и со своим ключом. Запросы через сервер он проверяет сам.
    if (own.key && !(await useSession().hasPremium())) throw new ApiError(403, 'PREMIUM_REQUIRED', 'premium');
    const result: Completion = own.key
      ? await openRouter(own.key, { ...body, model: own[purpose] || own.chat || DEFAULT_MODEL })
      : await pora.aiChat({ ...body, ...(feature && { feature }), ...(cacheKey && { 'cache-key': cacheKey }), model: purpose === 'chat' ? 'pora-chat' : 'pora-tips' });
    return cleanAnswer(result.choices?.[0]?.message?.content ?? '');
  },
};

/** Ключ неверный, без денег или без доступа к выбранной модели. */
const REFUSED = [401, 402, 403, 404];

async function openRouter(key: string, body: object): Promise<Completion> {
  let res: Response;
  try {
    res = await fetch('https://openrouter.ai/api/v1/chat/completions', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${key}` },
      body: JSON.stringify(body),
    });
  } catch {
    throw new ApiError(0, 'NETWORK', 'network');
  }
  if (!res.ok) throw new ApiError(res.status, REFUSED.includes(res.status) ? 'AI_KEY' : res.status === 429 ? 'TOO_MANY_REQUESTS' : 'AI_UNAVAILABLE', res.statusText);
  return res.json();
}
