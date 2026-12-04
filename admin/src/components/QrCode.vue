<script setup lang="ts">
import { encode } from 'uqr';
import { computed } from 'vue';

const props = defineProps<{ text: string }>();
const qr = computed(() => encode(props.text, { border: 2 }));
const path = computed(() =>
  qr.value.data.flatMap((row, y) => row.map((on, x) => (on ? `M${x} ${y}h1v1h-1z` : ''))).join(''),
);
</script>

<template>
  <svg class="qr" :viewBox="`0 0 ${qr.size} ${qr.size}`" role="img" aria-label="QR-код для приложения-аутентификатора">
    <path :d="path" shape-rendering="crispEdges" />
  </svg>
</template>
