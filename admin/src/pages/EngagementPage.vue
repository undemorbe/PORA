<script setup lang="ts">
import { ref } from 'vue';
import { adminApi } from '../api/endpoints';
import type { AdminEventSeries } from '../api/types';
import BarList from '../components/BarList.vue';
import DataCard from '../components/DataCard.vue';
import DayChart from '../components/DayChart.vue';
import { daysInRange, formatPercent, ratio } from '../lib/format';
import { EVENT_LABELS, FEATURE_LABELS, FUNNEL_LABELS } from '../lib/labels';
import { usePeriod } from '../period';
import { useQuery } from '../query';

const { period } = usePeriod();
const event = ref('session_start');

const funnel = useQuery(() => adminApi.funnel(period.value));
const features = useQuery(() => adminApi.features(period.value));
const events = useQuery(() => adminApi.eventSeries(period.value, [event.value]));

/** Сервер присылает только дни с событиями — остальные заполняем нулями. */
function allDays(series: AdminEventSeries) {
  const counts = new Map((series.points ?? []).map((point) => [point.date, point.count]));
  return daysInRange(period.value.from, period.value.to).map((date) => ({ date, count: counts.get(date) ?? 0 }));
}
</script>

<template>
  <div class="page">
    <h1>Вовлечённость</h1>

    <div class="grid-2">
      <DataCard v-slot="{ data }" title="Активация новых пользователей" :query="funnel" :is-empty="(f) => !f.steps[0]?.users">
        <BarList
          :items="
            data.steps.map((step) => ({
              name: FUNNEL_LABELS[step.step] ?? step.step,
              value: step.users,
              display: `${step.users} · ${formatPercent(ratio(step.users, data.steps[0].users), 0)}`,
            }))
          "
        />
      </DataCard>
      <DataCard v-slot="{ data }" title="Использование функций (доля MAU)" :query="features" :is-empty="(f) => f.mau === 0">
        <BarList
          :items="
            (data.features ?? []).map((item) => ({
              name: FEATURE_LABELS[item.feature] ?? item.feature,
              value: item.share,
              display: `${formatPercent(item.share)} · ${item.users}`,
            }))
          "
        />
      </DataCard>
    </div>

    <DataCard title="События по дням" :query="events" :is-empty="(e) => !e.points?.length">
      <template #action>
        <select v-model="event" class="input select" aria-label="Событие">
          <option v-for="(label, name) in EVENT_LABELS" :key="name" :value="name">{{ label }}</option>
        </select>
      </template>
      <template #default="{ data }">
        <DayChart :days="allDays(data)" :label="EVENT_LABELS[event]" />
      </template>
    </DataCard>
  </div>
</template>
