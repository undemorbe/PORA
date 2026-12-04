<script setup lang="ts">
/** Сколько добавили и купили по дням или неделям. */
import { computed, ref } from 'vue';
import type { UsageSummary } from '../domain/assistant';
import { formatDate, t } from '../i18n';

const props = defineProps<{ series: UsageSummary['series'] }>();
const active = ref<number | null>(null);
const max = computed(() => Math.max(0, ...props.series.flatMap((p) => [p.added, p.bought])));
const date = (value: string) => formatDate(`${value}T00:00`, { day: 'numeric', month: 'short' });
const height = (value: number) => ({ height: value ? `max(4px, ${(100 * value) / max.value}%)` : '0' });
const text = (i: number) => {
  const point = props.series[i]!;
  return `${date(point.start)}: ${t('insightsKpiAdded')} ${point.added}, ${t('insightsKpiBought')} ${point.bought}`;
};
</script>

<template>
  <section class="card stack">
    <h2>{{ t('insightsActivityTitle') }}</h2>
    <p v-if="!max" class="muted">{{ t('insightsActivityEmpty') }}</p>
    <template v-else>
      <div class="plot" @pointerleave="active = null">
        <button v-for="(point, i) in series" :key="point.start" type="button" :class="{ active: i === active }" :aria-label="text(i)" @pointerenter="active = i" @focus="active = i" @blur="active = null" @click="active = i">
          <span class="added" :style="height(point.added)" /><span class="bought" :style="height(point.bought)" />
        </button>
      </div>
      <p class="row small muted ends"><span class="grow">{{ date(series[0]!.start) }}</span><span>{{ date(series.at(-1)!.start) }}</span></p>
      <p class="small legend">
        <template v-if="active !== null">{{ text(active) }}</template>
        <template v-else><span><i class="added" />{{ t('insightsKpiAdded') }}</span><span><i class="bought" />{{ t('insightsKpiBought') }}</span></template>
      </p>
    </template>
  </section>
</template>

<style scoped>
.plot { display: flex; height: 140px; border-bottom: 1px solid var(--border); }
.plot button { flex: 1; min-width: 0; display: flex; align-items: flex-end; justify-content: center; gap: 2px; padding: 0 2px; border-radius: 6px 6px 0 0; }
.plot button.active { background: var(--surface-alt); }
.plot span { flex: 1; max-width: 14px; border-radius: 4px 4px 0 0; }
.added { background: var(--chart-added); }
.bought { background: var(--chart-bought); }
.ends { margin-top: -8px; }
.legend { display: flex; gap: 16px; min-height: 20px; }
i { display: inline-block; width: 10px; height: 10px; margin-right: 6px; border-radius: 3px; }
</style>
