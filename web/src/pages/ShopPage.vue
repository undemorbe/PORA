<script setup lang="ts">
import { PhArrowCounterClockwise, PhX } from '@phosphor-icons/vue';
import { computed, onBeforeUnmount, onMounted, ref, watch } from 'vue';
import type { Item } from '../api/types';
import { postpone, shopOrder } from '../domain/shopping';
import { useList } from '../domain/useList';
import { quantityText, t } from '../i18n';
import ClipArt from '../ui/ClipArt.vue';
import ErrorBlock from '../ui/ErrorBlock.vue';
import { loadFailure } from '../ui/failure';
import HintTour from '../ui/HintTour.vue';
import ProductArt from '../ui/ProductArt.vue';

const props = defineProps<{ id: string }>();
const { items, toBuy, loaded, error, load, setBought } = useList(props.id);
const failure = computed(() => (error.value && !loaded.value ? loadFailure(error.value) : null));
const later = ref<string[]>([]);
const last = ref<Item | null>(null);
const queue = computed(() => shopOrder(toBuy.value, later.value));
const current = computed(() => queue.value[0]);
const next = computed(() => queue.value[1]);

// Что добавили другие, пока человек в магазине.
const added = ref<string[]>([]);
const addedNames = computed(() => items.value.filter((i) => !i.checked && added.value.includes(i.id)).map((i) => i.name).join(', '));
let known: Set<string> | undefined;
watch(items, (all) => {
  const seen = known;
  const ids = all.map((i) => i.id);
  if (seen) added.value = [...added.value, ...ids.filter((id) => !seen.has(id))];
  known = new Set([...(seen ?? []), ...ids]);
});

// Экран не гаснет, пока человек в магазине.
let lock: WakeLockSentinel | undefined;
onMounted(async () => {
  lock = await navigator.wakeLock?.request('screen').catch(() => undefined);
});
onBeforeUnmount(() => void lock?.release());

async function take(item: Item): Promise<void> {
  last.value = item;
  added.value = [];
  if (!(await setBought(item, true)) && last.value?.id === item.id) last.value = null;
}
function putOff(item: Item): void {
  later.value = postpone(later.value, item.id);
  added.value = [];
}
async function undo(): Promise<void> {
  const item = last.value!;
  last.value = null;
  await setBought(item, false);
}
</script>

<template>
  <div class="shop">
    <header class="row">
      <b class="grow">{{ queue.length ? t('itemsLeft', { count: queue.length }) : '' }}</b>
      <RouterLink class="icon-btn" :to="{ name: 'ListRoute', params: { id } }" replace :aria-label="t('shopBack')"><PhX :size="28" /></RouterLink>
    </header>
    <p class="added" role="status">{{ addedNames && t('shopAdded', { names: addedNames }) }}</p>
    <div v-if="!loaded" class="body">
      <ErrorBlock v-if="failure" page class="failure" :failure="failure" :retry="load" />
      <div v-else class="spinner" role="status" />
    </div>
    <div v-else class="body" aria-live="polite">
      <Transition name="next">
        <div v-if="current" :key="current.id" class="item">
          <ProductArt :name="current.name" />
          <h1>{{ current.name }}</h1>
          <p class="amount">{{ quantityText(current.quantity, current.unit) }}</p>
        </div>
        <div v-else class="item"><ClipArt clip="done" :size="260" /><h1>{{ t('allBought') }}</h1></div>
      </Transition>
    </div>
    <footer class="stack">
      <button v-if="last" class="btn undo" type="button" @click="undo"><PhArrowCounterClockwise :size="20" /><span class="ellipsis">{{ t('shopUndo', { name: last.name }) }}</span></button>
      <button v-if="current" class="btn take" data-hint="shop-take" type="button" @click="take(current)">{{ t('shopTaken') }}</button>
      <button v-if="current && next" class="btn later" data-hint="shop-later" type="button" @click="putOff(current)"><span class="ellipsis">{{ t('shopLater', { name: next.name }) }}</span></button>
      <RouterLink v-if="loaded && !current" class="btn take" :to="{ name: 'ListRoute', params: { id } }" replace>{{ t('shopBack') }}</RouterLink>
    </footer>
  </div>
  <HintTour v-if="loaded && current" :tours="['shop']" />
</template>

<style scoped>
.shop { display: flex; flex-direction: column; height: 100dvh; padding: 16px 20px calc(16px + env(safe-area-inset-bottom)); overflow-y: auto; background: var(--shop); color: #fff; }
.shop :focus-visible { outline-color: #fff; }
header { font-size: 1.125rem; }
.added { display: -webkit-box; flex: none; overflow: hidden; -webkit-box-orient: vertical; -webkit-line-clamp: 2; color: var(--shop-action); font-weight: 500; overflow-wrap: anywhere; }
.body { flex: 1; display: grid; align-content: center; justify-items: center; gap: 8px; padding: 16px 0; overflow: hidden; text-align: center; }
.item { grid-area: 1 / 1; display: grid; justify-items: center; gap: 8px; max-width: 100%; }
.item > img { width: min(38vh, 240px); margin-bottom: 16px; }
.next-enter-active { transition: opacity 0.3s, transform 0.5s var(--ease-spring); }
.next-leave-active { transition: opacity 0.2s, transform 0.3s ease-in; }
.next-enter-from { opacity: 0; transform: translateX(72px) rotate(3deg); }
.next-leave-to { opacity: 0; transform: translateY(56px) scale(0.5); }
h1 { font-size: 2.5rem; }
.amount { font-size: 1.75rem; font-weight: 500; }
footer { width: min(100%, 560px); margin: 0 auto; gap: 10px; }
/* Режим всегда тёмный, при любой теме сайта. */
:deep(.failure) { --muted: rgb(255 255 255 / 0.8); --surface: var(--shop-dark); }
.btn { border-radius: 40px; color: #fff; background: var(--shop-dark); }
.btn.take { min-height: 80px; font-size: 1.75rem; font-weight: 700; background: var(--shop-action); color: #111; }
.btn.undo { background: none; }
@media (hover: hover) {
  .btn:hover, .icon-btn:hover { background: var(--shop-dark) !important; }
  .btn.take:hover { background: #ffdc6b !important; }
}
</style>
