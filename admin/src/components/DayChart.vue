<script setup lang="ts">
import { computed, ref } from 'vue';
import type { DayCount } from '../api/types';
import { formatDay, formatNumber } from '../lib/format';

/** Столбцы по дням. Наведение показывает значение, для скринридера есть таблица. */
const props = defineProps<{ days: DayCount[]; label: string; decimal?: boolean }>();

const active = ref<number | null>(null);

/** Верх шкалы — ближайшее круглое число; для целых значений ещё и делится пополам. */
const top = computed(() => {
  const max = Math.max(props.decimal ? 0.01 : 2, ...props.days.map((day) => day.count));
  const power = 10 ** Math.floor(Math.log10(max));
  return [1, 2, 4, 6, 8, 10].map((n) => n * power).find((n) => n >= max && (props.decimal || n % 2 === 0)) ?? max;
});
const middle = computed(() => props.days[Math.floor(props.days.length / 2)]);
const shown = computed(() => (active.value === null ? undefined : props.days[active.value]));
/** Подсказка не выходит за края карточки. */
const tipLeft = computed(() => {
  const share = ((active.value ?? 0) + 0.5) / props.days.length;
  return `${Math.min(88, Math.max(12, share * 100))}%`;
});
</script>

<template>
  <figure class="chart">
    <div class="chart-plot" aria-hidden="true" @pointerleave="active = null">
      <span class="chart-line chart-line-top">{{ formatNumber(top) }}</span>
      <span class="chart-line chart-line-mid">{{ formatNumber(top / 2) }}</span>
      <div class="chart-columns">
        <div
          v-for="(day, index) in days"
          :key="day.date"
          class="chart-column"
          :class="{ dim: active !== null && active !== index }"
          @pointerenter="active = index"
        >
          <span class="chart-bar" :style="{ height: `${(day.count / top) * 100}%` }" />
        </div>
      </div>
      <div v-if="shown" class="chart-tip" :style="{ left: tipLeft }">
        <strong>{{ formatNumber(shown.count) }}</strong> {{ formatDay(shown.date) }}
      </div>
    </div>
    <div v-if="days.length" class="chart-axis" aria-hidden="true">
      <span>{{ formatDay(days[0].date) }}</span>
      <span>{{ formatDay(middle.date) }}</span>
      <span>{{ formatDay(days[days.length - 1].date) }}</span>
    </div>
    <table class="sr-only">
      <caption>{{ label }}</caption>
      <tbody>
        <tr v-for="day in days" :key="day.date">
          <th scope="row">{{ day.date }}</th>
          <td>{{ day.count }}</td>
        </tr>
      </tbody>
    </table>
  </figure>
</template>
