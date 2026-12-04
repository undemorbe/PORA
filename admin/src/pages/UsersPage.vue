<script setup lang="ts">
import { computed, ref, watch } from 'vue';
import { useRouter } from 'vue-router';
import { adminApi } from '../api/endpoints';
import DataCard from '../components/DataCard.vue';
import { formatDateTime, formatNumber } from '../lib/format';
import { displayName } from '../lib/users';
import { useQuery } from '../query';

const router = useRouter();
const search = ref('');
const applied = ref('');
const page = ref(1);

// Ждём паузу в наборе, новый поиск начинается с первой страницы.
watch(search, (value, _, onCleanup) => {
  const timer = setTimeout(() => {
    applied.value = value.trim();
    page.value = 1;
  }, 300);
  onCleanup(() => clearTimeout(timer));
});

const query = useQuery(() => adminApi.users(applied.value, page.value));
const pages = computed(() => Math.max(1, Math.ceil((query.data?.total ?? 0) / (query.data?.['page-size'] || 1))));

// Список сжался, а мы за его концом.
watch(pages, (last) => {
  if (page.value > last) page.value = last;
});
</script>

<template>
  <div class="page">
    <h1>Пользователи</h1>
    <label class="field">
      <span>Поиск по почте, телефону, имени</span>
      <input v-model="search" class="input" type="search" maxlength="100" />
    </label>

    <DataCard
      v-slot="{ data }"
      :title="query.data ? `Найдено: ${formatNumber(query.data.total)}` : 'Список'"
      :query="query"
      :is-empty="(u) => u.total === 0"
      :empty-text="applied ? 'Никого не нашли' : 'Пользователей пока нет'"
    >
      <div class="table-wrap">
        <table>
          <thead>
            <tr>
              <th>Пользователь</th>
              <th>Контакт</th>
              <th>Регистрация</th>
              <th>Последняя активность</th>
              <th>Списки</th>
              <th>Товары</th>
              <th>Семьи</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="user in data.users ?? []" :key="user.id" class="clickable" @click="router.push(`/users/${user.id}`)">
              <td>
                <RouterLink :to="`/users/${user.id}`" @click.stop>{{ displayName(user) }}</RouterLink>
                <span v-if="user['is-admin']" class="badge">админ</span>
              </td>
              <td class="muted">{{ user.email || user.phone }}</td>
              <td>{{ formatDateTime(user['created-at']) }}</td>
              <td>{{ user['last-active-at'] ? formatDateTime(user['last-active-at']) : '—' }}</td>
              <td>{{ user.lists }}</td>
              <td>{{ user.items }}</td>
              <td>{{ user.families }}</td>
            </tr>
          </tbody>
        </table>
      </div>
      <div v-if="pages > 1" class="pager">
        <span class="muted">Страница {{ data.page }} из {{ pages }}</span>
        <button type="button" class="btn" :disabled="page <= 1" @click="page--">Назад</button>
        <button type="button" class="btn" :disabled="page >= pages" @click="page++">Вперёд</button>
      </div>
    </DataCard>
  </div>
</template>
