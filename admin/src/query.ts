import { reactive, shallowRef, watchEffect } from 'vue';
import { ApiError } from './api/client';

export interface Query<T> {
  data: T | undefined;
  error: unknown;
  loading: boolean;
  refresh: () => Promise<void>;
}

/**
 * Загружает данные и повторяет запрос, когда меняется то, что читает `load`.
 * Прежние данные остаются на экране до ответа; опоздавшие ответы отбрасываются.
 */
export function useQuery<T>(load: () => Promise<T>): Query<T> {
  const data = shallowRef<T>();
  const error = shallowRef<unknown>();
  const loading = shallowRef(false);
  let latest = 0;

  async function refresh(): Promise<void> {
    const id = ++latest;
    loading.value = true;
    try {
      const result = await load();
      if (id !== latest) return;
      data.value = result;
      error.value = undefined;
    } catch (e) {
      if (id === latest) error.value = e;
    } finally {
      if (id === latest) loading.value = false;
    }
  }

  watchEffect(() => void refresh());
  return reactive({ data, error, loading, refresh }) as Query<T>;
}

export function errorText(error: unknown): string {
  if (!(error instanceof ApiError) || error.status === 0) return 'Нет связи с сервером';
  if (error.code === 'AI_UNAVAILABLE') return 'OpenRouter не отвечает или ключ не настроен';
  return error.status >= 500 ? 'Сервер недоступен' : error.message;
}
