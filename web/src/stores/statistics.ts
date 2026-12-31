/** Статистика покупок с сервера. */
import { defineStore } from 'pinia';
import { computed, ref, shallowRef } from 'vue';
import { pora } from '../api/pora';
import type { BriefItem, Item, PopularProduct } from '../api/types';

/** Прошла доля обычного цикла покупки — пора докупать. */
const DUE_SHARE = 0.75;

export function dueSoon(products: PopularProduct[]): PopularProduct[] {
  return products
    .filter((p) => p['how-often-ends'] > 0 && p['current-day'] >= DUE_SHARE)
    .sort((a, b) => b['current-day'] - a['current-day'])
    .slice(0, 5);
}

/** Дней с последней покупки; null — цикл неизвестен. */
export function daysSinceBought(p: PopularProduct): number | null {
  if (p['how-often-ends'] <= 0 || p['current-day'] < 0) return null;
  return Math.floor(p['current-day'] * p['how-often-ends']);
}

export const useStatistics = defineStore('statistics', () => {
  const products = ref<Item[]>([]);
  const popular = ref<PopularProduct[]>([]);
  const logins = ref<string[]>([]);
  const brief = ref<BriefItem[]>([]);
  const loading = ref(false);
  /** Почему не загрузилось. */
  const problem = shallowRef<unknown>(null);
  const failed = computed(() => problem.value !== null);
  const due = computed(() => dueSoon(popular.value));
  let request = 0;

  async function load(): Promise<void> {
    const current = ++request;
    loading.value = true;
    const [items, top, times, wishes] = await Promise.allSettled([pora.products(), pora.popular(), pora.logins(), pora.brief()]);
    if (current !== request) return;
    if (items.status === 'fulfilled') products.value = items.value.items ?? [];
    if (top.status === 'fulfilled') popular.value = (top.value.items ?? []).sort((a, b) => b.quantity - a.quantity);
    if (times.status === 'fulfilled') logins.value = times.value['login-times'] ?? [];
    if (wishes.status === 'fulfilled') brief.value = wishes.value['brief-items'] ?? [];
    problem.value = top.status === 'rejected' && !popular.value.length ? top.reason : null;
    loading.value = false;
  }

  function $reset(): void {
    request++;
    products.value = [];
    popular.value = [];
    logins.value = [];
    brief.value = [];
    loading.value = false;
    problem.value = null;
  }

  return { products, popular, logins, brief, loading, failed, problem, due, load, $reset };
});
