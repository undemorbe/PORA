<script setup lang="ts">
/** Список, который можно потрогать прямо на лендинге. */
import { PhPlus } from '@phosphor-icons/vue';
import { computed, ref } from 'vue';
import type { SiteContent } from '../content/types';
import { matchProduct, parseQuickAdd } from '../domain/core';
import { t } from '../i18n';
import ProductArt from '../ui/ProductArt.vue';

const props = defineProps<{ text: SiteContent['landing']['demo'] }>();
/** Картинки к `items` по порядку: названия переведены, а продукты те же. */
const ARTS = ['bread', 'tomato', 'cheese', 'orange', 'onion', 'wine'];
const PRODUCTS = ['Хлеб', 'Помидоры', 'Сыр', 'Апельсины', 'Лук', 'Вино'];
/** Больше плиток превращают карточку в простыню. */
const MAX_ADDED = 6;
interface Tile { name: string; art: string; tint: string }
const added = ref<Tile[]>([]);
const draft = ref('');
const tiles = computed<Tile[]>(() => [
  ...props.text.items.map((name, i) => ({ name, art: ARTS[i]!, tint: matchProduct(PRODUCTS[i]!).tint })),
  ...added.value,
]);
const bought = ref<number[]>([]);
const left = computed(() => tiles.value.length - bought.value.length);
const toggle = (i: number) => (bought.value = bought.value.includes(i) ? bought.value.filter((x) => x !== i) : [...bought.value, i]);

/** Разбирает строку так же, как настоящий список. */
function add(): void {
  const items = parseQuickAdd(draft.value).map(({ name }) => {
    const { art, tint } = matchProduct(name);
    return { name: name[0]!.toLocaleUpperCase() + name.slice(1), art, tint };
  });
  added.value = [...added.value, ...items].slice(0, MAX_ADDED);
  draft.value = '';
}
function reset(): void {
  bought.value = [];
  added.value = [];
}
</script>

<template>
  <div class="paper">
    <header>
      <div><h3>{{ text.list }}</h3><p role="status">{{ left ? t('itemsLeft', { count: left }) : t('allBought') }}</p></div>
      <button v-if="bought.length || added.length" class="btn again" type="button" @click="reset">{{ text.again }}</button>
    </header>
    <TransitionGroup tag="ul" name="tile">
      <li v-for="(tile, i) in tiles" :key="i">
        <button type="button" :aria-pressed="bought.includes(i)" :style="{ '--tile': tile.tint, '--i': i }" @click="toggle(i)">
          <ProductArt :art="tile.art" /><span>{{ tile.name }}</span>
        </button>
      </li>
    </TransitionGroup>
    <form v-if="added.length < MAX_ADDED" @submit.prevent="add">
      <input v-model="draft" class="field" type="text" maxlength="100" autocomplete="off" enterkeyhint="done" :placeholder="t('quickAddHint')" :aria-label="t('quickAddHint')" />
      <button class="icon-btn filled" type="submit" :disabled="!draft.trim()" :aria-label="t('listAdd')"><PhPlus :size="22" weight="bold" aria-hidden="true" /></button>
    </form>
  </div>
</template>

<style scoped>
.paper { width: 100%; padding: 20px; border-radius: 28px; background: #fff; color: #191919; }
header { display: flex; align-items: center; justify-content: space-between; gap: 12px; min-height: 48px; margin-bottom: 16px; }
h3 { font-size: 1.375rem; font-weight: 700; line-height: 1.2; }
header p { color: #5e5e5e; }
.again { min-height: 44px; padding: 8px 14px; border-radius: 14px; background: #f4f4f4; font-size: 0.9375rem; animation: pop-in 0.35s var(--ease-spring); }
.again:hover { background: #e9e9e9 !important; }
ul { display: grid; grid-template-columns: repeat(3, 1fr); gap: 10px; }
li button { display: grid; justify-items: center; align-content: center; gap: 6px; width: 100%; aspect-ratio: 0.88; padding: 8px 4px; border-radius: 20px; background: var(--tile); font-weight: 500; transition: background-color 0.35s, color 0.35s, transform 0.3s var(--ease-out); }
form { display: flex; align-items: center; gap: 10px; margin-top: 14px; }
.field { min-height: 52px; background: #f4f4f4; }
.field::placeholder { color: #6b6b6b; }
.field:focus { border-color: #d43d1f; }
.icon-btn { width: 52px; height: 52px; border-radius: 16px; background: #d43d1f; color: #fff; }
.tile-enter-active { transition: opacity 0.3s, transform 0.5s var(--ease-spring); }
.tile-enter-from { opacity: 0; transform: scale(0.6); }
li button:active { transform: scale(0.95); }
li img { width: 68%; animation: bob 4.5s ease-in-out calc(var(--i) * -0.8s) infinite alternate; transition: filter 0.35s, opacity 0.35s, scale 0.45s var(--ease-spring); }
li span { max-width: 100%; overflow-wrap: anywhere; text-align: center; line-height: 1.15; }
li button[aria-pressed='true'] { background: #f1f1f1; color: #5e5e5e; }
[aria-pressed='true'] img { filter: grayscale(1); opacity: 0.55; scale: 0.84; animation-play-state: paused; }
[aria-pressed='true'] span { text-decoration: line-through; font-weight: 400; }
@media (hover: hover) { li button[aria-pressed='false']:hover img { scale: 1.12; } }
@media (max-width: 420px) { .paper { padding: 14px; border-radius: 24px; } li button { font-size: 0.875rem; } }
</style>
