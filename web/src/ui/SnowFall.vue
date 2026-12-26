<script setup lang="ts">
/** Редкий снег короткими мазками поверх картин. Нажатий не перехватывает; без анимаций его нет. */
import { onBeforeUnmount, onMounted, ref } from 'vue';

interface Flake { x: number; y: number; size: number; speed: number; phase: number; tone: string }

const TONES = ['#ffffff', '#eaf3ff', '#d5e6fb', '#fff6dc'];
/** Одна снежинка на столько пикселей экрана. */
const AREA_PER_FLAKE = 26_000;
const MAX_FLAKES = 54;
const FRAME_MS = 1000 / 40;

const canvas = ref<HTMLCanvasElement>();
const stop = new AbortController();
let sized: ResizeObserver | undefined;
let frame = 0;

const random = (from: number, to: number) => from + Math.random() * (to - from);
const flake = (width: number, y: number): Flake => ({
  x: random(0, width), y, size: random(3, 8), speed: random(18, 46), phase: random(0, 6.28), tone: TONES[Math.floor(random(0, TONES.length))]!,
});

onMounted(() => {
  const still = matchMedia('(prefers-reduced-motion: reduce)');
  const node = canvas.value!;
  if (still.matches) return;
  const brush = node.getContext('2d');
  if (!brush) return;
  let flakes: Flake[] = [];
  let width = 0;
  let height = 0;
  /** Ветер от указателя: снег слегка сдувает вслед за ним. */
  let wind = 0;
  let last = 0;

  const resize = () => {
    const scale = Math.min(devicePixelRatio, 2);
    ({ clientWidth: width, clientHeight: height } = node);
    node.width = width * scale;
    node.height = height * scale;
    brush.scale(scale, scale);
    const count = Math.min(MAX_FLAKES, Math.round((width * height) / AREA_PER_FLAKE));
    flakes = Array.from({ length: count }, (_, i) => flakes[i] ?? flake(width, random(0, height)));
  };
  const draw = (now: number) => {
    frame = requestAnimationFrame(draw);
    if (now - last < FRAME_MS - 2) return;
    const dt = Math.min(0.1, (now - last) / 1000);
    last = now;
    wind *= 0.97;
    brush.clearRect(0, 0, width, height);
    brush.lineCap = 'round';
    flakes.forEach((f, i) => {
      const sway = Math.sin(now / 1400 + f.phase);
      f.y += f.speed * dt;
      f.x += (sway * 14 + wind * f.size) * dt;
      if (f.y > height + 12 || f.x < -20 || f.x > width + 20) flakes[i] = f = flake(width, -10);
      const angle = sway * 0.7 + f.phase;
      const dx = Math.cos(angle) * f.size * 0.5;
      const dy = Math.sin(angle) * f.size * 0.5;
      brush.globalAlpha = 0.86;
      brush.strokeStyle = f.tone;
      brush.lineWidth = f.size * 0.62;
      brush.beginPath();
      brush.moveTo(f.x - dx, f.y - dy);
      brush.lineTo(f.x + dx, f.y + dy);
      brush.stroke();
    });
  };
  const sync = () => {
    cancelAnimationFrame(frame);
    if (!document.hidden && !still.matches) frame = requestAnimationFrame(draw);
    else brush.clearRect(0, 0, width, height);
  };
  sized = new ResizeObserver(resize);
  sized.observe(node);
  const { signal } = stop;
  document.addEventListener('visibilitychange', sync, { signal });
  still.addEventListener('change', sync, { signal });
  window.addEventListener('pointermove', (e) => (wind = Math.max(-16, Math.min(16, wind + e.movementX * 0.12))), { signal, passive: true });
  sync();
});
onBeforeUnmount(() => {
  stop.abort();
  sized?.disconnect();
  cancelAnimationFrame(frame);
});
</script>

<template><canvas ref="canvas" class="snow" aria-hidden="true" /></template>

<style scoped>.snow { position: fixed; z-index: 4; inset: 0; width: 100%; height: 100%; pointer-events: none; }</style>
