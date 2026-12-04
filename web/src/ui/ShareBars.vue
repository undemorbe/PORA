<script setup lang="ts">
/** Строки с полосой: длина — доля от самого большого значения. */
import { computed } from 'vue';

const props = defineProps<{ items: { name: string; count: number; detail?: string }[] }>();
const max = computed(() => Math.max(1, ...props.items.map((i) => i.count)));
</script>

<template>
  <ul class="bars">
    <li v-for="item in items" :key="item.name">
      <span class="row"><span class="grow">{{ item.name }}</span><span class="small muted">{{ item.detail }}</span><b>{{ item.count }}</b></span>
      <span class="track"><span :style="{ width: `${(100 * item.count) / max}%` }" /></span>
    </li>
  </ul>
</template>

<style scoped>
.bars { display: grid; gap: 12px; }
.row { overflow-wrap: anywhere; }
b { font-weight: 500; font-variant-numeric: tabular-nums; }
.track { display: block; height: 8px; margin-top: 4px; border-radius: 4px; background: var(--surface-alt); overflow: hidden; }
.track span { display: block; height: 100%; border-radius: 0 4px 4px 0; background: var(--chart-bought); }
</style>
