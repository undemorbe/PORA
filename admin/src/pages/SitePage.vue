<script setup lang="ts">
import { adminApi } from '../api/endpoints';
import type { SiteSource } from '../api/types';
import BarList from '../components/BarList.vue';
import DataCard from '../components/DataCard.vue';
import DayChart from '../components/DayChart.vue';
import KpiTile from '../components/KpiTile.vue';
import { formatNumber, formatPercent, ratio } from '../lib/format';
import { SITE_PAGE_LABELS } from '../lib/labels';
import { usePeriod } from '../period';
import { useQuery } from '../query';

const { period } = usePeriod();
const query = useQuery(() => adminApi.site(period.value));
const sourceKey = (row: SiteSource) => JSON.stringify([row.source, row.medium, row.campaign]);
</script>

<template>
  <div class="page">
    <h1>Сайт</h1>

    <DataCard v-slot="{ data }" title="Посетители без входа" :query="query">
      <div class="kpi-grid">
        <KpiTile label="Визиты" :value="formatNumber(data.visits)" hint="одна вкладка — один визит" />
        <KpiTile label="Впервые на сайте" :value="formatNumber(data['new-visitors'])" hint="визиты с нового браузера" />
        <KpiTile
          label="Регистрации на сайте"
          :value="formatNumber(data.signups)"
          :hint="data.visits ? `${formatPercent(ratio(data.signups, data.visits))} от визитов` : undefined"
        />
      </div>
    </DataCard>

    <div class="grid-2">
      <DataCard v-slot="{ data }" title="Визиты по дням" :query="query" :is-empty="(s) => s.visits === 0">
        <DayChart :days="data.days" label="Визиты" />
      </DataCard>
      <DataCard v-slot="{ data }" title="Просмотры страниц" :query="query" :is-empty="(s) => s.pages.length === 0">
        <BarList :items="data.pages.map((row) => ({ name: SITE_PAGE_LABELS[row.name] ?? row.name, value: row.count }))" />
      </DataCard>
    </div>

    <DataCard
      v-slot="{ data }"
      title="Откуда приходят"
      :query="query"
      :is-empty="(s) => s.sources.length === 0"
      empty-text="Визитов пока нет"
    >
      <div class="table-wrap">
        <table>
          <thead>
            <tr>
              <th>Источник</th>
              <th>Канал</th>
              <th>Кампания</th>
              <th>Визиты</th>
              <th>Регистрации</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="row in data.sources" :key="sourceKey(row)">
              <td>{{ row.source || 'Прямой заход' }}</td>
              <td>{{ row.medium || '—' }}</td>
              <td>{{ row.campaign || '—' }}</td>
              <td>{{ formatNumber(row.visits) }}</td>
              <td>{{ formatNumber(row.signups) }}</td>
            </tr>
          </tbody>
        </table>
      </div>
    </DataCard>
  </div>
</template>
