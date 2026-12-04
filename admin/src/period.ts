import { computed } from 'vue';
import { useRoute, useRouter } from 'vue-router';
import type { Period } from './api/endpoints';
import { periodRange, TZ } from './lib/format';

export const PERIODS = [7, 30, 90];

/** Период из `?days=` (7/30/90), таймзона — браузерная. */
export function usePeriod() {
  const route = useRoute();
  const router = useRouter();

  const days = computed(() => {
    const raw = Number(route.query.days);
    return PERIODS.includes(raw) ? raw : 30;
  });
  const period = computed<Period>(() => ({ ...periodRange(days.value, new Date(), TZ), tz: TZ }));
  const setDays = (next: number) => router.replace({ query: { ...route.query, days: next } });

  return { days, period, setDays };
}
