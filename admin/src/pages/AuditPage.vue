<script setup lang="ts">
import { adminApi } from '../api/endpoints';
import DataCard from '../components/DataCard.vue';
import { formatDateTime } from '../lib/format';
import { AUDIT_LABELS } from '../lib/labels';
import { useQuery } from '../query';

const query = useQuery(adminApi.audit);
</script>

<template>
  <div class="page">
    <h1>Журнал</h1>
    <DataCard
      v-slot="{ data }"
      title="Последние 100 действий"
      :query="query"
      :is-empty="(a) => a.entries.length === 0"
      empty-text="Действий пока нет"
    >
      <div class="table-wrap">
        <table>
          <thead>
            <tr>
              <th>Время</th>
              <th>Администратор</th>
              <th>Действие</th>
              <th>Подробности</th>
              <th>IP</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="(entry, index) in data.entries" :key="index">
              <td>{{ formatDateTime(entry['created-at']) }}</td>
              <td>{{ entry.email || '—' }}</td>
              <td :class="{ 'error-text': !entry.success }">
                {{ AUDIT_LABELS[entry.action] ?? entry.action }}
                <template v-if="!entry.success && entry.action.includes(' ')">(не выполнено)</template>
              </td>
              <td class="mono props-cell" :title="entry.details">{{ entry.details }}</td>
              <td class="mono">{{ entry.ip }}</td>
            </tr>
          </tbody>
        </table>
      </div>
    </DataCard>
  </div>
</template>
