/** Короткие сообщения вверху экрана и вопросы «точно?». */
import { ref } from 'vue';
import { t, type MessageKey } from '../i18n';
import { failureLine, failureText, type Failure } from './failure';

export type ToastType = 'info' | 'success' | 'error';
/** Кнопка сообщения: действие или страница. */
export type ToastAction = { label: string } & ({ run: () => unknown } | { to: string });

export const toast = ref<{ text: string; type: ToastType; action?: ToastAction; id: number } | null>(null);
/** Ошибку и кнопку нужно успеть прочитать. */
const SHORT = 4000;
const LONG = 7000;
let timer: ReturnType<typeof setTimeout> | undefined;
let count = 0;

export function showToast(text: string, type: ToastType = 'info', action?: ToastAction): void {
  toast.value = { text, type, action, id: ++count };
  clearTimeout(timer);
  timer = setTimeout(() => (toast.value = null), action || type === 'error' ? LONG : SHORT);
}

/** `retry` повторяет то же действие; кнопка появится, только если повтор может помочь. */
export function showFailure(failure: Failure, retry?: () => unknown): void {
  const action: ToastAction | undefined =
    failure.remedy === 'plans' ? { label: t('errorSeePlans'), to: '/premium' }
    : failure.remedy === 'retry' && retry ? { label: t('retry'), run: retry }
    : undefined;
  showToast(failureLine(failure), 'error', action);
}

export const showError = (error: unknown, title?: MessageKey, retry?: () => unknown): void => showFailure(failureText(error, title), retry);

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
