<script setup lang="ts">
import { adminApi } from '../api/endpoints';
import DataCard from '../components/DataCard.vue';
import DayChart from '../components/DayChart.vue';
import KpiTile from '../components/KpiTile.vue';
import { formatDelta, formatNumber, formatPercent, ratio } from '../lib/format';
import { usePeriod } from '../period';
import { useQuery } from '../query';

const { period } = usePeriod();
const overview = useQuery(() => adminApi.overview(period.value));
const subscriptions = useQuery(() => adminApi.subscriptions(period.value));
const ai = useQuery(() => adminApi.aiUsage(period.value));
const active = useQuery(() => adminApi.activeUsers(period.value));
const signups = useQuery(() => adminApi.signups(period.value));
</script>

<template>
  <div class="page">
    <h1>Обзор</h1>

    <DataCard v-slot="{ data }" title="Пользователи" :query="overview">
      <div class="kpi-grid">
        <KpiTile label="Всего" :value="formatNumber(data['total-users'])" />
        <KpiTile
          label="Новые за период"
          :value="formatNumber(data['new-users'])"
          :delta="formatDelta(data['new-users'], data['new-users-prev'])"
        />
        <KpiTile label="DAU" :value="formatNumber(data.dau)" hint="последний день" />
        <KpiTile label="WAU" :value="formatNumber(data.wau)" />
        <KpiTile label="MAU" :value="formatNumber(data.mau)" />
        <KpiTile label="DAU / MAU" :value="formatPercent(ratio(data.dau, data.mau))" />
        <KpiTile
          label="Добавлено товаров"
          :value="formatNumber(data['items-added'])"
          :delta="formatDelta(data['items-added'], data['items-added-prev'])"
        />
        <KpiTile
          label="Куплено товаров"
          :value="formatNumber(data['items-bought'])"
          :delta="formatDelta(data['items-bought'], data['items-bought-prev'])"
        />
      </div>
    </DataCard>

    <div class="grid-2">
      <DataCard v-slot="{ data }" title="Подписка" :query="subscriptions">
        <div class="kpi-grid">
          <KpiTile label="Купили за всё время" :value="formatNumber(data.buyers)" />
          <KpiTile label="Платят сейчас" :value="formatNumber(data.paying)" />
        </div>
      </DataCard>
      <DataCard v-slot="{ data }" title="AI за период" :query="ai">
        <div class="kpi-grid">
          <KpiTile label="Запросы" :value="formatNumber(data.requests)" />
          <KpiTile label="Пользователи" :value="formatNumber(data.users)" />
        </div>
      </DataCard>
      <DataCard
        v-slot="{ data }"
        title="Активные пользователи по дням"
        :query="active"
        :is-empty="(a) => a.days.every((day) => day.count === 0)"
      >
        <DayChart :days="data.days" label="Активные пользователи" />
      </DataCard>
      <DataCard
        v-slot="{ data }"
        title="Регистрации по дням"
        :query="signups"
        :is-empty="(s) => s.days.every((day) => day.count === 0)"
      >
        <DayChart :days="data.days" label="Регистрации" />
      </DataCard>
    </div>
  </div>
</template>
