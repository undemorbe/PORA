<script setup lang="ts">
/** Список, который можно потрогать прямо на лендинге. */
import { computed, ref } from 'vue';
import type { SiteContent } from '../content/types';
import { matchProduct } from '../domain/core';
import { t } from '../i18n';
import ProductArt from '../ui/ProductArt.vue';

defineProps<{ text: SiteContent['landing']['demo'] }>();
/** Картинки к `items` по порядку: названия переведены, а продукты те же. */
const ARTS = ['bread', 'tomato', 'cheese', 'orange', 'onion', 'wine'];
const PRODUCTS = ['Хлеб', 'Помидоры', 'Сыр', 'Апельсины', 'Лук', 'Вино'];
const tints = PRODUCTS.map((name) => matchProduct(name).tint);
const bought = ref<number[]>([]);
const left = computed(() => ARTS.length - bought.value.length);
const toggle = (i: number) => (bought.value = bought.value.includes(i) ? bought.value.filter((x) => x !== i) : [...bought.value, i]);
</script>

<template>
  <div class="paper">
    <header>
      <div><h3>{{ text.list }}</h3><p role="status">{{ left ? t('itemsLeft', { count: left }) : t('allBought') }}</p></div>
      <button v-if="bought.length" class="btn again" type="button" @click="bought = []">{{ text.again }}</button>
    </header>
    <ul>
      <li v-for="(name, i) in text.items" :key="i">
        <button type="button" :aria-pressed="bought.includes(i)" :style="{ '--tile': tints[i], '--i': i }" @click="toggle(i)">
          <ProductArt :art="ARTS[i]" /><span>{{ name }}</span>
        </button>
      </li>
    </ul>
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
li button:active { transform: scale(0.95); }
li img { width: 68%; animation: bob 4.5s ease-in-out calc(var(--i) * -0.8s) infinite alternate; transition: filter 0.35s, opacity 0.35s, scale 0.45s var(--ease-spring); }
li span { max-width: 100%; overflow-wrap: anywhere; text-align: center; line-height: 1.15; }
li button[aria-pressed='true'] { background: #f1f1f1; color: #5e5e5e; }
[aria-pressed='true'] img { filter: grayscale(1); opacity: 0.55; scale: 0.84; animation-play-state: paused; }
[aria-pressed='true'] span { text-decoration: line-through; font-weight: 400; }
@media (hover: hover) { li button[aria-pressed='false']:hover img { scale: 1.12; } }
@media (max-width: 420px) { .paper { padding: 14px; border-radius: 24px; } li button { font-size: 0.875rem; } }
</style>
