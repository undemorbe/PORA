<script setup lang="ts">
import { adminApi } from '../api/endpoints';
import BarList from '../components/BarList.vue';
import DataCard from '../components/DataCard.vue';
import { PLATFORM_LABELS } from '../lib/labels';
import { usePeriod } from '../period';
import { useQuery } from '../query';

const { period } = usePeriod();
const query = useQuery(() => adminApi.platforms(period.value));
</script>

<template>
  <div class="page">
    <h1>Платформы</h1>
    <div class="grid-2">
      <DataCard v-slot="{ data }" title="Устройства за всё время" :query="query" :is-empty="(p) => !p.platforms?.length">
        <BarList
          :items="(data.platforms ?? []).map((row) => ({ name: PLATFORM_LABELS[row.name] ?? row.name, value: row.count }))"
        />
      </DataCard>
      <DataCard v-slot="{ data }" title="Версии у активных за период" :query="query" :is-empty="(p) => !p.versions?.length">
        <BarList :items="(data.versions ?? []).map((row) => ({ name: row.name, value: row.count }))" />
      </DataCard>
    </div>
  </div>
</template>
