<script setup lang="ts">
import type { Delta } from '../lib/format';

defineProps<{ label: string; value: string | number; delta?: Delta | null; hint?: string }>();
</script>

<template>
  <div class="kpi">
    <div class="kpi-label">{{ label }}</div>
    <div class="kpi-value">{{ value }}</div>
    <div v-if="delta || hint" class="kpi-foot">
      <span v-if="delta" :class="`delta-${delta.trend}`">{{ delta.text }}</span>
      <span v-if="hint">{{ hint }}</span>
    </div>
  </div>
</template>
