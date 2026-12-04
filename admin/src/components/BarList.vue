<script setup lang="ts">
import { computed } from 'vue';

/** Горизонтальные доли: ширина полосы — доля от максимума. */
const props = defineProps<{ items: { name: string; value: number; display?: string }[] }>();
const max = computed(() => Math.max(1e-9, ...props.items.map((item) => item.value)));
</script>

<template>
  <ul class="bars">
    <li v-for="item in items" :key="item.name" class="bar-row">
      <span class="bar-name" :title="item.name">{{ item.name }}</span>
      <span class="bar-track" aria-hidden="true">
        <span class="bar-fill" :style="{ width: `${(item.value / max) * 100}%` }" />
      </span>
      <span class="bar-value">{{ item.display ?? item.value }}</span>
    </li>
  </ul>
</template>
