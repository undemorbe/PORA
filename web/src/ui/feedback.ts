/** Короткие сообщения внизу экрана и вопросы «точно?». */
import { ref } from 'vue';
import { ApiError } from '../api/client';
import { t, type MessageKey } from '../i18n';

export const toast = ref<{ text: string; id: number } | null>(null);
let timer: ReturnType<typeof setTimeout> | undefined;

export function showToast(text: string): void {
  toast.value = { text, id: Date.now() };
  clearTimeout(timer);
  timer = setTimeout(() => (toast.value = null), 4000);
}

/** Понятный текст ошибки: сбой связи, известный код или то, что не вышло. */
export function errorText(error: unknown, fallback: MessageKey = 'commonError'): string {
  if (!(error instanceof ApiError)) return t(fallback);
  if (error.status === 0) return t('noInternet');
  if (error.code === 'AI_LIMIT_REACHED') return t('aiLimitReached');
  if (error.code === 'PREMIUM_REQUIRED') return t('aiPremiumRequired');
  // Сервер отказывает так только меню на неделю.
  if (error.code === 'PLAN_UPGRADE_REQUIRED') return t('premiumNotInPlan', { feature: t('premiumFeatureWeekMenu') });
  return t(fallback);
}

export const showError = (error: unknown, fallback?: MessageKey) => showToast(errorText(error, fallback));

export interface Question {
  title: string;
  body?: string;
  action: string;
  /** Показать «Не спрашивать снова». */
  canSkip?: boolean;
  resolve: (answer: { ok: boolean; skip: boolean }) => void;
}

export const question = ref<Question | null>(null);

export function ask(options: Omit<Question, 'resolve'>): Promise<{ ok: boolean; skip: boolean }> {
  question.value?.resolve({ ok: false, skip: false });
  return new Promise((resolve) => {
    question.value = {
      ...options,
      resolve: (answer) => {
        question.value = null;
        resolve(answer);
      },
    };
  });
}
