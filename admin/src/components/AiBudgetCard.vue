<script setup lang="ts">
import { ref } from 'vue';
import { adminApi } from '../api/endpoints';
import { formatUsd, MICROS } from '../lib/format';
import { useAction, useQuery } from '../query';
import DataCard from './DataCard.vue';
import KpiTile from './KpiTile.vue';

/** Бюджет ИИ пользователя за текущий месяц (UTC) и ручная добавка к нему. */
const props = defineProps<{ userId: string }>();

const query = useQuery(() => adminApi.aiBudget(props.userId));
const dollars = ref<number | ''>('');
const action = useAction();

const add = () =>
  action.run(async () => {
    query.data = await adminApi.addAiBudget(props.userId, Math.round(Number(dollars.value) * MICROS));
    dollars.value = '';
  });
</script>

<template>
  <DataCard v-slot="{ data }" title="Бюджет ИИ" :query="query">
    <div class="kpi-grid">
      <KpiTile
        label="Осталось"
        :value="formatUsd(data['left-micros'])"
        :hint="data.plan ? `тариф ${data.plan}` : 'нет подписки'"
      />
      <KpiTile
        label="Потрачено за месяц"
        :value="formatUsd(data['spent-micros'])"
        :hint="`из ${formatUsd(data['limit-micros'])}`"
      />
      <KpiTile label="Добавлено вручную" :value="formatUsd(data['extra-micros'])" hint="не сгорает" />
    </div>
    <form class="form-row" @submit.prevent="add">
      <label class="field">
        <span>Добавить, $ (минус уменьшает добавленное)</span>
        <input v-model.number="dollars" class="input" type="number" step="0.01" min="-1000" max="1000" required />
      </label>
      <button type="submit" class="btn btn-primary" :disabled="action.busy || !dollars">Изменить бюджет</button>
    </form>
    <p class="muted">В семейном тарифе бюджет общий: изменение увидят все участники.</p>
    <p v-if="!data.plan" class="muted">Добавленный бюджет заработает, когда у пользователя будет Premium.</p>
    <p v-if="action.done" class="success-text" role="status">Бюджет изменён</p>
    <p v-if="action.error" class="error-text" role="alert">{{ action.error }}</p>
  </DataCard>
</template>
