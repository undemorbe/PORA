<script setup lang="ts" generic="T">
import { errorText, type Query } from '../query';

/** Карточка с состояниями: загрузка, ошибка, пусто, данные. */
defineProps<{
  title: string;
  query: Query<T>;
  isEmpty?: (data: T) => boolean;
  emptyText?: string;
}>();
defineSlots<{ default(props: { data: T }): unknown; action?(): unknown }>();
</script>

<template>
  <section class="card">
    <header class="card-head">
      <h2>{{ title }}</h2>
      <slot name="action" />
    </header>
    <div v-if="query.error" class="state state-error" role="status">
      <p>{{ errorText(query.error) }}</p>
      <button type="button" class="btn" :disabled="query.loading" @click="query.refresh()">Повторить</button>
    </div>
    <div v-else-if="query.data === undefined" class="state" aria-busy="true">Загрузка…</div>
    <div v-else-if="isEmpty?.(query.data)" class="state">{{ emptyText ?? 'Нет данных за период' }}</div>
    <div v-else :class="{ 'is-stale': query.loading }" :aria-busy="query.loading">
      <slot :data="query.data" />
    </div>
  </section>
</template>
