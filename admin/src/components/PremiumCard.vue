<script setup lang="ts">
import { ref } from 'vue';
import { adminApi } from '../api/endpoints';
import { formatDateTime } from '../lib/format';
import { SUBSCRIPTION_LABELS } from '../lib/labels';
import { errorText, useQuery } from '../query';
import DataCard from './DataCard.vue';

/** Подписка пользователя; выданный вручную Premium можно отозвать, купленный — нет. */
const props = defineProps<{ userId: string }>();
const GRANT_DAYS = 30;

const query = useQuery(() => adminApi.subscription(props.userId));
const busy = ref(false);
const error = ref('');

async function change(days: number) {
  busy.value = true;
  error.value = '';
  try {
    query.data = days > 0 ? await adminApi.grantPremium(props.userId, days) : await adminApi.revokePremium(props.userId);
  } catch (e) {
    error.value = errorText(e);
  } finally {
    busy.value = false;
  }
}
</script>

<template>
  <DataCard v-slot="{ data }" title="Premium" :query="query">
    <p>
      Подписка: {{ SUBSCRIPTION_LABELS[data.state] ?? data.state
      }}<template v-if="data.premium && data['expires-at']">, до {{ formatDateTime(data['expires-at']) }}</template>
    </p>
    <p class="muted">
      Создано списков: {{ data['lists-used']
      }}<template v-if="data['lists-limit'] !== null"> из {{ data['lists-limit'] }}</template>
    </p>
    <button v-if="!data.premium" type="button" class="btn" :disabled="busy" @click="change(GRANT_DAYS)">
      Выдать Premium на {{ GRANT_DAYS }} дней
    </button>
    <button
      v-else-if="data.provider === 'manual'"
      type="button"
      class="btn btn-danger"
      :disabled="busy"
      @click="change(0)"
    >
      Отозвать Premium
    </button>
    <p v-if="error" class="error-text" role="alert">{{ error }}</p>
  </DataCard>
</template>
