<script setup lang="ts">
import { computed, ref } from 'vue';
import { adminApi } from '../api/endpoints';
import { formatDateTime, periodRange, TZ } from '../lib/format';
import { SUBSCRIPTION_LABELS } from '../lib/labels';
import { useAction, useQuery } from '../query';
import DataCard from './DataCard.vue';

/** Подписка пользователя; выданный вручную Premium можно отозвать, купленный — нет. */
const props = defineProps<{ userId: string }>();
const emit = defineEmits<{ changed: [] }>();

const query = useQuery(() => adminApi.subscription(props.userId));
const finance = useQuery(() => adminApi.finance({ ...periodRange(1, new Date(), TZ), tz: TZ }));

const amount = ref<number | ''>(30);
const hoursInUnit = ref(24);
/** Пустой — оставить нынешний тариф или взять тариф по умолчанию. */
const plan = ref('');
const hours = computed(() => Number(amount.value) * hoursInUnit.value);
const action = useAction();

const change = (request: () => ReturnType<typeof adminApi.subscription>) =>
  action.run(async () => {
    query.data = await request();
    emit('changed');
  });
const grant = () => change(() => adminApi.grantPremium(props.userId, hours.value, plan.value));
const revoke = () => change(() => adminApi.revokePremium(props.userId));
</script>

<template>
  <DataCard v-slot="{ data }" title="Premium" :query="query">
    <p>
      Подписка: {{ SUBSCRIPTION_LABELS[data.state] ?? data.state
      }}<template v-if="data.premium && data['plan-name']">, тариф {{ data['plan-name'] }}</template
      ><template v-if="data.premium && data['expires-at']">, до {{ formatDateTime(data['expires-at']) }}</template>
    </p>
    <p class="muted">
      Создано списков: {{ data['lists-used']
      }}<template v-if="data['lists-limit'] !== null"> из {{ data['lists-limit'] }}</template>
    </p>
    <form class="form-row" @submit.prevent="grant">
      <label class="field">
        <span>Срок от текущего момента</span>
        <input v-model.number="amount" class="input" type="number" min="1" step="1" required />
      </label>
      <label class="field">
        <span>Единица</span>
        <select v-model.number="hoursInUnit" class="input">
          <option :value="1">часы</option>
          <option :value="24">дни</option>
        </select>
      </label>
      <label class="field">
        <span>Тариф</span>
        <select v-model="plan" class="input">
          <option value="">не менять</option>
          <option v-for="item in finance.data?.plans" :key="item.code" :value="item.code">{{ item.name }}</option>
        </select>
      </label>
      <button type="submit" class="btn btn-primary" :disabled="action.busy">Выдать Premium</button>
      <button
        v-if="data.premium && data.provider === 'manual'"
        type="button"
        class="btn btn-danger"
        :disabled="action.busy"
        @click="revoke"
      >
        Отозвать Premium
      </button>
    </form>
    <p class="muted">Выдача не сокращает уже выданный срок: чтобы сделать его короче, сначала отзовите Premium.</p>
    <p v-if="action.error" class="error-text" role="alert">{{ action.error }}</p>
  </DataCard>
</template>
