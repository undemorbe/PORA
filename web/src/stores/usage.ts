/** Статистика пользования на этом устройстве. Формат дня — как UsageDay в приложении. */
import { defineStore } from 'pinia';
import { ref } from 'vue';
import { ACCOUNT_PREFIX, readJson, writeJson } from '../domain/storage';

const KEY = `${ACCOUNT_PREFIX}usage`;
const RETENTION_DAYS = 180;

type Counter = 'opens' | 'seconds' | 'added' | 'bought' | 'deleted' | 'lists-opened' | 'lists-created' | 'recipes' | 'ai-messages';

export type UsageDay = { date: string; hours?: number[] } & Partial<Record<Counter, number>> & {
    'bought-names'?: Record<string, number>;
    'added-sections'?: Record<string, number>;
  };

export function dayKey(date: Date): string {
  const pad = (n: number) => String(n).padStart(2, '0');
  return `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())}`;
}

export const useUsage = defineStore('usage', () => {
  const days = ref<UsageDay[]>(readJson<UsageDay[]>(KEY, []));
  let visibleSince: number | null = null;

  function record(counter: Counter, options: { by?: number; bought?: string; section?: string } = {}): void {
    const now = new Date();
    // Другая вкладка могла записать своё.
    const next = readJson<UsageDay[]>(KEY, []);
    let day = next.find((d) => d.date === dayKey(now));
    if (!day) next.push((day = { date: dayKey(now) }));
    day[counter] = (day[counter] ?? 0) + (options.by ?? 1);
    if (counter !== 'opens' && counter !== 'seconds') {
      const hours = day.hours ?? new Array<number>(24).fill(0);
      hours[now.getHours()]!++;
      day.hours = hours;
    }
    if (options.bought) day['bought-names'] = { ...day['bought-names'], [options.bought]: (day['bought-names']?.[options.bought] ?? 0) + 1 };
    if (options.section) day['added-sections'] = { ...day['added-sections'], [options.section]: (day['added-sections']?.[options.section] ?? 0) + 1 };
    days.value = next.slice(-RETENTION_DAYS);
    writeJson(KEY, days.value);
  }

  function visible(isVisible: boolean): void {
    if (isVisible && visibleSince === null) {
      visibleSince = Date.now();
      record('opens');
    } else if (!isVisible && visibleSince !== null) {
      const seconds = Math.round((Date.now() - visibleSince) / 1000);
      visibleSince = null;
      if (seconds > 0) record('seconds', { by: seconds });
    }
  }

  function reset(): void {
    days.value = [];
    visibleSince = null;
  }

  return { days, record, visible, reset };
});
