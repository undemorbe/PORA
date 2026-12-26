<script setup lang="ts">
/** Объёмные снежинки поверх картин: кувыркаются, ближние крупнее и быстрее. Нажатий не перехватывает; без анимаций снега нет. */
import { onBeforeUnmount, onMounted, ref } from 'vue';
import sheet from '../assets/art/snow.webp';

interface Flake { x: number; y: number; size: number; speed: number; phase: number; kind: number; spin: number; alpha: number }

/** Лист снежинок: строка — вид, столбец — поворот вокруг вертикали; полный круг кадров — пол-оборота. */
const KINDS = 2;
const TURNS = 16;
const CELL = 96;
/** Одна снежинка на столько пикселей экрана. */
const AREA_PER_FLAKE = 26_000;
const MAX_FLAKES = 54;
const FRAME_MS = 1000 / 40;

const props = defineProps<{ /** Втрое реже: за рабочими экранами. */ sparse?: boolean }>();
const canvas = ref<HTMLCanvasElement>();
const stop = new AbortController();
let sized: ResizeObserver | undefined;
let frame = 0;

const random = (from: number, to: number) => from + Math.random() * (to - from);
/** Глубина 0…1 задаёт всё сразу; квадрат — чтобы крупных ближних было мало. */
const flake = (width: number, y: number): Flake => {
  const near = Math.random() ** 2;
  return {
    x: random(0, width), y, size: 9 + near * 27, speed: 20 + near * 44, phase: random(0, 6.28),
    kind: Math.floor(random(0, KINDS)), spin: random(3, 8) * (Math.random() < 0.5 ? -1 : 1), alpha: 0.72 + near * 0.26,
  };
};

onMounted(() => {
  const still = matchMedia('(prefers-reduced-motion: reduce)');
  const node = canvas.value!;
  if (still.matches) return;
  const brush = node.getContext('2d');
  if (!brush) return;
  const art = new Image();
  art.src = sheet;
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
    const rarity = props.sparse ? 3 : 1;
    const count = Math.round(Math.min(MAX_FLAKES, (width * height) / AREA_PER_FLAKE) / rarity);
    flakes = Array.from({ length: count }, (_, i) => flakes[i] ?? flake(width, random(0, height)));
  };
  const draw = (now: number) => {
    frame = requestAnimationFrame(draw);
    if (now - last < FRAME_MS - 2) return;
    const dt = Math.min(0.1, (now - last) / 1000);
    last = now;
    wind *= 0.97;
    brush.clearRect(0, 0, width, height);
    if (!art.naturalWidth) return;
    flakes.forEach((f, i) => {
      const sway = Math.sin(now / 1400 + f.phase);
      f.y += f.speed * dt;
      f.x += (sway * 14 + wind * f.size * 0.25) * dt;
      if (f.y > height + 40 || f.x < -40 || f.x > width + 40) flakes[i] = f = flake(width, -40);
      const turn = Math.floor((((now / 1000) * f.spin + f.phase * TURNS) % TURNS + TURNS) % TURNS);
      brush.save();
      brush.globalAlpha = f.alpha;
      brush.translate(f.x, f.y);
      brush.rotate(f.phase + sway * 0.5);
      brush.drawImage(art, turn * CELL, f.kind * CELL, CELL, CELL, -f.size / 2, -f.size / 2, f.size, f.size);
      brush.restore();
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
