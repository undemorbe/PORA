<script setup lang="ts">
import { adminApi } from '../api/endpoints';
import type { AdminRetention } from '../api/types';
import DataCard from '../components/DataCard.vue';
import KpiTile from '../components/KpiTile.vue';
import { formatDay, formatPercent, ratio } from '../lib/format';
import { usePeriod } from '../period';
import { useQuery } from '../query';

const WEEKS = 8;

const { period } = usePeriod();
const query = useQuery(() => adminApi.retention(period.value, WEEKS));

const columns = (data: AdminRetention) =>
  Math.max(0, ...(data.cohorts ?? []).map((cohort) => (cohort.retained ?? []).length));

/** Заливка не плотнее 55% акцента: текст читается в обеих темах. */
const heat = (value: number) => ({
  background: `color-mix(in srgb, var(--accent) ${Math.round(Math.min(value, 100) * 0.55)}%, transparent)`,
});
</script>

<template>
  <div class="page">
    <h1>Удержание</h1>

    <DataCard v-slot="{ data }" title="Возврат на день N" :query="query" :is-empty="(r) => !r['day-n']?.length">
      <div class="kpi-grid">
        <KpiTile
          v-for="day in data['day-n']"
          :key="day.day"
          :label="`День ${day.day}`"
          :value="day.eligible === 0 ? '—' : formatPercent(ratio(day.retained, day.eligible))"
          :hint="`${day.retained} из ${day.eligible}`"
        />
      </div>
    </DataCard>

    <DataCard v-slot="{ data }" title="Недельные когорты" :query="query" :is-empty="(r) => !r.cohorts?.length">
      <div class="table-wrap">
        <table>
          <thead>
            <tr>
              <th>Неделя регистрации</th>
              <th>Пользователи</th>
              <th v-for="n in columns(data)" :key="n">Нед. {{ n - 1 }}</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="cohort in data.cohorts" :key="cohort.week">
              <td>с {{ formatDay(cohort.week) }}</td>
              <td>{{ cohort.size }}</td>
              <template v-for="n in columns(data)" :key="n">
                <td v-if="cohort.retained?.[n - 1] == null" class="heat muted" aria-label="нет данных">·</td>
                <td v-else class="heat" :style="heat(cohort.retained[n - 1]!)">
                  {{ formatPercent(cohort.retained[n - 1]!, 0) }}
                </td>
              </template>
            </tr>
          </tbody>
        </table>
      </div>
    </DataCard>
    <p class="muted">Активность — вход в приложение или любое событие. Неделя 0 — неделя регистрации.</p>
  </div>
</template>
