<script setup lang="ts">
/** Зацикленная 3D-сценка из приложения; без анимаций — один кадр. */
export type Clip = 'bag' | 'bell' | 'done' | 'empty' | 'error' | 'helper' | 'offline' | 'premium' | 'search';

withDefaults(defineProps<{ clip: Clip; size?: number }>(), { size: 168 });
const files = import.meta.glob<string>('../generated/motion/*.webp', { eager: true, query: '?url', import: 'default' });
const file = (name: string) => files[`../generated/motion/${name}.webp`];
</script>

<template>
  <picture class="clip" :style="{ width: `${size}px` }">
    <source media="(prefers-reduced-motion: reduce)" :srcset="file(`${clip}_still`)" />
    <img :src="file(clip)" width="360" height="360" alt="" decoding="async" draggable="false" />
  </picture>
</template>

<style scoped>
.clip { display: block; max-width: 100%; margin: 0 auto; animation: pop-in 0.5s var(--ease-spring) backwards; }
img { width: 100%; height: auto; }
</style>
