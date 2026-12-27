<script setup lang="ts">
import { computed, ref, useTemplateRef, watch } from 'vue';
import { adminApi } from '../api/endpoints';
import type { ProductDecision } from '../api/types';
import { formatDateTime, formatNumber } from '../lib/format';
import { PRODUCT_ICON_LABELS } from '../lib/labels';
import { useAction, useQuery } from '../query';
import DataCard from './DataCard.vue';

/** Картинки и разделы товаров, которые не узнало приложение: журнал и правка. */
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

const query = useQuery(() => adminApi.productDecisions(applied.value, page.value));
const pages = computed(() => Math.max(1, Math.ceil((query.data?.total ?? 0) / (query.data?.['page-size'] || 1))));

// Список сжался, а мы за его концом.
watch(pages, (last) => {
  if (page.value > last) page.value = last;
});

const empty = () => ({ name: '', icon: '', section: '' });
const form = ref(empty());
const nameInput = useTemplateRef<HTMLInputElement>('nameInput');
const confirming = ref('');
const saving = useAction();
const resetting = useAction();

const SAFE_ICON_RE = /^[a-z0-9_-]+$/i;
const iconLabel = (icon: string) => PRODUCT_ICON_LABELS[icon] ?? icon;
const iconUrl = (icon: string) => (SAFE_ICON_RE.test(icon) ? `${import.meta.env.BASE_URL}products/${icon}.webp` : '');
const icons = computed(() =>
  [...(query.data?.icons ?? [])].sort((a, b) => iconLabel(a).localeCompare(iconLabel(b), 'ru')),
);

function edit({ name, icon, section }: ProductDecision) {
  form.value = { name, icon, section };
  saving.done = false;
  nameInput.value?.focus();
}

const save = () =>
  saving.run(async () => {
    await adminApi.setProductDecision({ ...form.value, name: form.value.name.trim() });
    form.value = empty();
    await query.refresh();
  });

const reset = (name: string) =>
  resetting.run(async () => {
    await adminApi.resetProductDecision(name);
    confirming.value = '';
    await query.refresh();
  });
</script>

<template>
  <section class="card">
    <header class="card-head">
      <h2>Задать картинку и раздел вручную</h2>
    </header>
    <form class="decision-form" @submit.prevent="save" @input="saving.done = false">
      <div class="form-row">
        <label class="field">
          <span>Товар</span>
          <input ref="nameInput" v-model="form.name" class="input" name="name" maxlength="100" required />
        </label>
        <label class="field">
          <span>Картинка</span>
          <select v-model="form.icon" class="input" name="icon" required>
            <option value="" disabled>Выберите</option>
            <option v-for="icon in icons" :key="icon" :value="icon">{{ iconLabel(icon) }}</option>
          </select>
        </label>
        <img v-if="form.icon" class="product-icon" :src="iconUrl(form.icon)" alt="" />
        <label class="field">
          <span>Раздел</span>
          <select v-model="form.section" class="input" name="section" required>
            <option value="" disabled>Выберите</option>
            <option v-for="section in query.data?.sections" :key="section" :value="section">{{ section }}</option>
          </select>
        </label>
        <button type="submit" class="btn btn-primary" :disabled="saving.busy">Сохранить</button>
      </div>
      <p class="muted">
        Ручной выбор ИИ не меняет. Действует для товаров, которых приложение не знает: новые товары попадают в раздел
        сразу, картинка на телефонах, где товар уже встречался, обновится в течение недели.
      </p>
      <p v-if="saving.done" class="success-text" role="status">Сохранено</p>
      <p v-if="saving.error" class="error-text" role="alert">{{ saving.error }}</p>
    </form>
  </section>

  <DataCard
    :title="query.data ? `Решения о товарах: ${formatNumber(query.data.total)}` : 'Решения о товарах'"
    :query="query"
    :is-empty="(d) => d.total === 0"
    :empty-text="applied ? 'Ничего не нашли' : 'Незнакомых товаров ещё не было'"
  >
    <template #action>
      <input v-model="search" class="input select" type="search" maxlength="100" placeholder="Поиск" aria-label="Поиск по товару" />
    </template>
    <template #default="{ data }">
      <p v-if="resetting.error" class="error-text" role="alert">{{ resetting.error }}</p>
      <div class="table-wrap">
        <table>
          <thead>
            <tr>
              <th>Товар</th>
              <th>Картинка</th>
              <th>Раздел</th>
              <th>Кто выбрал</th>
              <th>Когда</th>
              <th><span class="sr-only">Действия</span></th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="item in data.decisions" :key="item.name">
              <td class="props-cell" :title="item.name">{{ item.name }}</td>
              <td>
                <span class="product-cell">
                  <img class="product-icon" :src="iconUrl(item.icon)" alt="" loading="lazy" />
                  {{ iconLabel(item.icon) }}
                </span>
              </td>
              <td>
                <template v-if="item.section">{{ item.section }}</template>
                <span v-else class="muted">не выбран</span>
              </td>
              <td>
                <span v-if="item.manual" class="badge">вручную</span>
                <span v-else class="muted">{{ item.model || 'ИИ' }}</span>
              </td>
              <td>{{ formatDateTime(item['updated-at']) }}</td>
              <td>
                <span class="product-cell">
                  <template v-if="confirming === item.name">
                    <button type="button" class="btn btn-danger" :disabled="resetting.busy" @click="reset(item.name)">
                      Да, сбросить
                    </button>
                    <button type="button" class="btn" @click="confirming = ''">Отмена</button>
                  </template>
                  <template v-else>
                    <button type="button" class="btn" @click="edit(item)">Изменить</button>
                    <button type="button" class="btn" @click="confirming = item.name">Сбросить</button>
                  </template>
                </span>
              </td>
            </tr>
          </tbody>
        </table>
      </div>
      <div v-if="pages > 1" class="pager">
        <span class="muted">Страница {{ data.page }} из {{ pages }}</span>
        <button type="button" class="btn" :disabled="page <= 1" @click="page--">Назад</button>
        <button type="button" class="btn" :disabled="page >= pages" @click="page++">Вперёд</button>
      </div>
      <p class="muted">После сброса ИИ выберет заново, когда товар снова встретится.</p>
    </template>
  </DataCard>
</template>
