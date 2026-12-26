<script setup lang="ts">
import { ref } from 'vue';
import { adminApi } from '../api/endpoints';
import AiBudgetCard from '../components/AiBudgetCard.vue';
import DataCard from '../components/DataCard.vue';
import KpiTile from '../components/KpiTile.vue';
import PremiumCard from '../components/PremiumCard.vue';
import { formatDateTime } from '../lib/format';
import { EVENT_LABELS } from '../lib/labels';
import { contactLine, displayName } from '../lib/users';
import { useQuery } from '../query';

const props = defineProps<{ id: string }>();
const query = useQuery(() => adminApi.user(props.id));

/** Меняется вместе с подпиской: бюджет зависит от тарифа. */
const budgetVersion = ref(0);

const propsText = (value: Record<string, unknown> | null) =>
  value && Object.keys(value).length > 0 ? JSON.stringify(value) : '';
</script>

<template>
  <div class="page">
    <RouterLink to="/users">← Все пользователи</RouterLink>
    <h1>
      {{ query.data ? displayName(query.data.user) : 'Пользователь' }}
      <span v-if="query.data?.user['is-admin']" class="badge">админ</span>
    </h1>

    <DataCard v-slot="{ data: { user } }" title="Профиль" :query="query">
      <p class="muted">{{ contactLine(user) }}</p>
      <div class="kpi-grid">
        <KpiTile label="Регистрация" :value="formatDateTime(user['created-at'])" />
        <KpiTile
          label="Последняя активность"
          :value="user['last-active-at'] ? formatDateTime(user['last-active-at']) : '—'"
        />
        <KpiTile label="Списки" :value="user.lists" />
        <KpiTile label="Товары" :value="user.items" />
        <KpiTile label="Семьи" :value="user.families" />
      </div>
    </DataCard>

    <div class="grid-2">
      <PremiumCard :user-id="id" @changed="budgetVersion++" />
      <AiBudgetCard :key="budgetVersion" :user-id="id" />
    </div>

    <DataCard
      v-slot="{ data }"
      title="Последние 100 событий"
      :query="query"
      :is-empty="(d) => !d.events?.length"
      empty-text="Событий пока нет"
    >
      <div class="table-wrap">
        <table>
          <thead>
            <tr>
              <th>Время</th>
              <th>Событие</th>
              <th>Параметры</th>
              <th>Источник</th>
              <th>Платформа</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="event in data.events" :key="event.id">
              <td>{{ formatDateTime(event['occurred-at']) }}</td>
              <td>{{ EVENT_LABELS[event.name] ?? event.name }}</td>
              <td class="mono props-cell" :title="propsText(event.props)">{{ propsText(event.props) }}</td>
              <td>{{ event.source === 'server' ? 'сервер' : 'клиент' }}</td>
              <td class="muted">{{ event.platform }} {{ event['app-version'] }}</td>
            </tr>
          </tbody>
        </table>
      </div>
    </DataCard>
  </div>
</template>
