<script setup lang="ts">
/** Живописный фон секции. Пока полотна нет (или без WebGL) виден ровный цвет сцены. */
import { onBeforeUnmount, onMounted, ref } from 'vue';
import { startPainting, type PaintedScene } from './painter';

const props = defineProps<{ scene: PaintedScene; winter?: boolean }>();
const canvas = ref<HTMLCanvasElement>();
const painted = ref(false);
let stop: (() => void) | undefined;
let near: IntersectionObserver | undefined;

onMounted(() => {
  if (!('IntersectionObserver' in window)) return;
  // Шейдеры собираем заранее, за полтора экрана до секции.
  near = new IntersectionObserver(([entry]) => {
    if (!entry!.isIntersecting) return;
    near!.disconnect();
    stop = startPainting(canvas.value!, props.scene, { winter: props.winter, onChange: (ready) => (painted.value = ready) });
  }, { rootMargin: '150% 0px' });
  near.observe(canvas.value!);
});
onBeforeUnmount(() => {
  near?.disconnect();
  stop?.();
});
</script>

<template><div class="painted" :class="scene" aria-hidden="true"><canvas ref="canvas" :class="{ ready: painted }" /></div></template>

<style scoped>
.painted { position: absolute; inset: 0; }
canvas { display: block; width: 100%; height: 100%; opacity: 0; transition: opacity 0.5s; }
canvas.ready { opacity: 1; }
.night { background: #1a3591; }
.wheat { background: linear-gradient(#b9dbe3 58%, #eebc45 58%); }
.cafe { background: #14286b; }
.portrait { background: #8fc9bd; }
.almond { background: #7fc6cb; }
</style>
