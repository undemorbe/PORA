<script setup lang="ts">
/** Подсказки по очереди: затемняет экран и подсвечивает то, о чём речь. Показываются один раз. */
import { nextTick, onBeforeUnmount, onMounted, ref, shallowRef } from 'vue';
import { isSeen, markSeen, tours as hints, type Hint, type Tour } from '../domain/hints';
import { t } from '../i18n';

const props = defineProps<{ tours: Tour[] }>();
/** Экран сначала появляется: подсвечивать движущееся рано. */
const START_DELAY = 900;
const PADDING = 6;
const GAP = 16;

const dialog = ref<HTMLDialogElement>();
const main = ref<HTMLButtonElement>();
const steps = shallowRef<Hint[]>([]);
const current = ref(0);
const hole = ref<Record<string, string>>({});
const card = ref<Record<string, string>>({});

const find = (hint: Hint) => document.querySelector<HTMLElement>(`[data-hint='${hint.target}']`);

function measure(): void {
  const step = steps.value[current.value];
  const target = step && find(step);
  if (!target) return;
  const { top, bottom, left, width, height } = target.getBoundingClientRect();
  hole.value = { top: `${top - PADDING}px`, left: `${left - PADDING}px`, width: `${width + PADDING * 2}px`, height: `${height + PADDING * 2}px` };
  const below = window.innerHeight - bottom;
  card.value = below >= top ? { top: `${bottom + PADDING + GAP}px` } : { bottom: `${window.innerHeight - top + PADDING + GAP}px` };
}

async function show(index: number): Promise<void> {
  current.value = index;
  find(steps.value[index]!)?.scrollIntoView({ block: 'center' });
  measure();
  await nextTick();
  main.value?.focus();
}

function close(): void {
  dialog.value?.close();
  steps.value = [];
}
const next = () => (current.value + 1 < steps.value.length ? show(current.value + 1) : close());

async function start(): Promise<void> {
  // Человек уже занят другим окном — подскажем в следующий раз.
  if (document.querySelector('dialog[open]')) return;
  // Новый тур увидит и тот, кто остальные подсказки экрана уже смотрел.
  const shown = props.tours.filter((tour) => !isSeen(tour) && hints[tour].some(find));
  if (!shown.length) return;
  steps.value = shown.flatMap((tour) => hints[tour].filter(find));
  shown.forEach(markSeen);
  await nextTick();
  dialog.value?.showModal();
  await show(0);
}

let timer: ReturnType<typeof setTimeout> | undefined;
/** Страница под подсказкой живая: что-то догрузилось — рамка едет за целью. */
const resized = new ResizeObserver(measure);
onMounted(() => {
  if (props.tours.every(isSeen)) return;
  timer = setTimeout(start, START_DELAY);
  resized.observe(document.body);
  window.addEventListener('resize', measure);
  window.addEventListener('scroll', measure, { passive: true });
});
onBeforeUnmount(() => {
  clearTimeout(timer);
  resized.disconnect();
  window.removeEventListener('resize', measure);
  window.removeEventListener('scroll', measure);
});
</script>

<template>
  <dialog v-if="steps.length" ref="dialog" class="tour" aria-labelledby="hint-title" aria-describedby="hint-body" @cancel.prevent="close">
    <div class="hole" :style="hole" />
    <div class="card box stack" :style="card">
      <h2 id="hint-title">{{ t(steps[current]!.title) }}</h2>
      <p id="hint-body">{{ t(steps[current]!.body) }}</p>
      <div class="row">
        <span class="grow small muted">{{ t('hintsStep', { current: current + 1, total: steps.length }) }}</span>
        <button v-if="current + 1 < steps.length" class="btn text" type="button" @click="close">{{ t('hintsSkip') }}</button>
        <button ref="main" class="btn primary" type="button" @click="next">{{ t(current + 1 < steps.length ? 'hintsNext' : 'hintsDone') }}</button>
      </div>
    </div>
  </dialog>
</template>

<style scoped>
.tour { position: fixed; inset: 0; width: 100%; max-width: none; height: 100%; max-height: none; margin: 0; padding: 0; border: 0; overflow: hidden; background: none; color: var(--ink); animation: fade-in 0.25s ease-out; }
.tour::backdrop { background: none; }
/* Затемнение вокруг: одна большая рамка вместо четырёх блоков. */
.hole { position: absolute; border-radius: 16px; box-shadow: 0 0 0 2px var(--primary), 0 0 0 200vmax rgb(0 0 0 / 62%); transition: top 0.35s var(--ease-out), left 0.35s var(--ease-out), width 0.35s var(--ease-out), height 0.35s var(--ease-out); }
.box { position: absolute; left: 50%; width: min(400px, calc(100% - 32px)); gap: 8px; transform: translateX(-50%); }
h2 { font-size: 1.25rem; }
.btn { min-height: 44px; padding: 8px 16px; border-radius: 12px; font-size: 1rem; }
</style>
