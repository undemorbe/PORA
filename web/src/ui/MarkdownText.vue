<script setup lang="ts">
import { parseMarkdown } from '../domain/markdown';

defineProps<{ text: string }>();
</script>

<template>
  <div class="text">
    <p v-for="(block, i) in parseMarkdown(text)" :key="i" :class="block.type">
      <span v-if="block.marker" class="marker">{{ block.marker }}</span>
      <span><component :is="span.tag" v-for="(span, j) in block.spans" :key="j">{{ span.text }}</component></span>
    </p>
  </div>
</template>

<style scoped>
.text { display: grid; gap: 8px; overflow-wrap: anywhere; white-space: pre-line; }
.h { font-weight: 700; }
.li { display: flex; gap: 8px; }
.marker { flex: none; }
</style>
