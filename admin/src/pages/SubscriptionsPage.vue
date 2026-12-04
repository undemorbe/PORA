<script setup lang="ts">
import { adminApi } from '../api/endpoints';
import BarList from '../components/BarList.vue';
import DataCard from '../components/DataCard.vue';
import DayChart from '../components/DayChart.vue';
import KpiTile from '../components/KpiTile.vue';
import { formatDateTime, formatDelta, formatNumber } from '../lib/format';
import { SUBSCRIPTION_LABELS } from '../lib/labels';
import { usePeriod } from '../period';
import { useQuery } from '../query';

const { period } = usePeriod();
const query = useQuery(() => adminApi.subscriptions(period.value));
</script>

<template>
  <div class="page">
    <h1>Подписки</h1>

    <DataCard v-slot="{ data }" title="Pora Premium" :query="query">
      <div class="kpi-grid">
        <KpiTile label="Купили за всё время" :value="formatNumber(data.buyers)" hint="человек" />
        <KpiTile label="Платят сейчас" :value="formatNumber(data.paying)" />
        <KpiTile label="Отключили продление" :value="formatNumber(data.canceling)" hint="доступ ещё действует" />
        <KpiTile label="Покупки за период" :value="formatNumber(data.new)" :delta="formatDelta(data.new, data['new-prev'])" />
        <KpiTile label="Выдано вручную" :value="formatNumber(data.granted)" />
      </div>
    </DataCard>

    <div class="grid-2">
      <DataCard v-slot="{ data }" title="Покупки по дням" :query="query" :is-empty="(s) => s.new === 0">
        <DayChart :days="data.days" label="Покупки" />
      </DataCard>
      <DataCard v-slot="{ data }" title="Тарифы" :query="query" :is-empty="(s) => s.plans.length === 0">
        <BarList :items="data.plans.map((plan) => ({ name: plan.name || 'Без тарифа', value: plan.count }))" />
      </DataCard>
    </div>

    <DataCard
      v-slot="{ data }"
      title="Последние 100"
      :query="query"
      :is-empty="(s) => s.latest.length === 0"
      empty-text="Подписок пока нет"
    >
      <div class="table-wrap">
        <table>
          <thead>
            <tr>
              <th>Пользователь</th>
              <th>Источник</th>
              <th>Тариф</th>
              <th>Состояние</th>
              <th>Куплена</th>
              <th>Действует до</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="(row, index) in data.latest" :key="index">
              <td>
                <RouterLink v-if="row['user-id']" :to="`/users/${row['user-id']}`">{{ row.email || 'Без почты' }}</RouterLink>
                <span v-else class="muted">аккаунт удалён</span>
              </td>
              <td>
                {{ row.provider === 'manual' ? 'выдана вручную' : 'Google Play' }}
                <span v-if="row['is-test']" class="badge">тест</span>
              </td>
              <td>{{ row['plan-id'] || '—' }}</td>
              <td>{{ SUBSCRIPTION_LABELS[row.state] ?? row.state }}</td>
              <td>{{ formatDateTime(row['created-at']) }}</td>
              <td>{{ formatDateTime(row['expires-at']) }}</td>
            </tr>
          </tbody>
        </table>
      </div>
    </DataCard>
  </div>
</template>
