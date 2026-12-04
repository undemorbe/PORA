<script setup lang="ts">
import { adminApi } from '../api/endpoints';
import type { NameCount } from '../api/types';
import BarList from '../components/BarList.vue';
import DataCard from '../components/DataCard.vue';
import KpiTile from '../components/KpiTile.vue';
import { formatNumber } from '../lib/format';
import { usePeriod } from '../period';
import { useQuery } from '../query';

const { period } = usePeriod();
const added = useQuery(() => adminApi.topProducts(period.value, 'added'));
const bought = useQuery(() => adminApi.topProducts(period.value, 'bought'));
const sections = useQuery(() => adminApi.sections(period.value));

const bars = (rows: NameCount[] | null) =>
  (rows ?? []).map((row) => ({ name: row.name || 'Без секции', value: row.count }));

function formatHours(hours: number | null): string {
  if (hours === null) return '—';
  return hours < 48 ? `${formatNumber(+hours.toFixed(1))} ч` : `${formatNumber(+(hours / 24).toFixed(1))} дн`;
}
</script>

<template>
  <div class="page">
    <h1>Товары</h1>

    <DataCard v-slot="{ data }" title="Скорость покупки" :query="bought">
      <div class="kpi-grid">
        <KpiTile
          label="От добавления до покупки"
          :value="formatHours(data['median-hours-to-buy'])"
          :hint="data['median-hours-to-buy'] === null ? 'появится после новых покупок' : 'медиана'"
        />
      </div>
    </DataCard>

    <div class="grid-2">
      <DataCard v-slot="{ data }" title="Чаще всего добавляют" :query="added" :is-empty="(a) => !a.items?.length">
        <BarList :items="bars(data.items)" />
      </DataCard>
      <DataCard v-slot="{ data }" title="Чаще всего покупают" :query="bought" :is-empty="(b) => !b.items?.length">
        <BarList :items="bars(data.items)" />
      </DataCard>
      <DataCard v-slot="{ data }" title="Секции" :query="sections" :is-empty="(s) => !s.sections?.length">
        <BarList :items="bars(data.sections)" />
      </DataCard>
    </div>
  </div>
</template>
