<script setup lang="ts">
/** Живописный фон секции. Без WebGL остаётся ровный цвет сцены. */
import { onBeforeUnmount, onMounted, ref } from 'vue';
import { startPainting, type PaintedScene } from './painter';

const props = defineProps<{ scene: PaintedScene }>();
const canvas = ref<HTMLCanvasElement>();
let stop: (() => void) | undefined;
let near: IntersectionObserver | undefined;

onMounted(() => {
  if (!('IntersectionObserver' in window)) return;
  // Шейдеры собираем, только когда до секции почти долистали.
  near = new IntersectionObserver(([entry]) => {
    if (!entry!.isIntersecting) return;
    near!.disconnect();
    stop = startPainting(canvas.value!, props.scene);
  }, { rootMargin: '400px' });
  near.observe(canvas.value!);
});
onBeforeUnmount(() => {
  near?.disconnect();
  stop?.();
});
</script>

<template><canvas ref="canvas" class="painted" :class="scene" aria-hidden="true" /></template>

<style scoped>
.painted { position: absolute; inset: 0; width: 100%; height: 100%; }
.night { background: #1a3591; }
.wheat { background: linear-gradient(#b9dbe3 58%, #eebc45 58%); }
.cafe { background: #14286b; }
.portrait { background: #8fc9bd; }
.almond { background: #7fc6cb; }
</style>
