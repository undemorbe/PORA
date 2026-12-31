<script setup lang="ts">
import { computed } from 'vue';
import { PhDotsThree } from '@phosphor-icons/vue';
import type { Item } from '../api/types';
import { matchProduct } from '../domain/core';
import { quantityText, t } from '../i18n';
import ProductArt from './ProductArt.vue';

const props = defineProps<{ item: Item; list: string }>();
defineEmits<{ toggle: [] }>();
const kind = computed(() => matchProduct(props.item.name));
/** «1 шт» ничего не сообщает. */
const amount = computed(() => (props.item.quantity === 1 && props.item.unit === 'шт' ? '' : quantityText(props.item.quantity, props.item.unit)));
</script>

<template>
  <li class="tile" :class="{ bought: item.checked, urgent: item.urgent && !item.checked }" :style="{ '--tile': kind.tint }">
    <button class="main" type="button" :aria-pressed="item.checked" @click="$emit('toggle')">
      <ProductArt :name="item.name" />
      <span class="name">{{ item.name }}</span>
      <span v-if="amount && !item.checked" class="small">{{ amount }}</span>
      <span v-if="item.urgent && !item.checked" class="sr-only">{{ t('urgent') }}</span>
    </button>
    <RouterLink class="icon-btn more" :to="{ name: 'ItemDetailRoute', params: { list, id: item.id } }" :aria-label="t('editItem', { name: item.name })">
      <PhDotsThree :size="22" weight="bold" />
    </RouterLink>
  </li>
</template>

<style scoped>
.tile { position: relative; border-radius: 16px; background: color-mix(in srgb, var(--tile) var(--tint-share), #000); color: #191919; transition: background-color 0.35s, color 0.35s; }
.main { display: grid; justify-items: center; align-content: center; gap: 2px; width: 100%; height: 100%; min-height: 156px; padding: 34px 6px 12px; border-radius: inherit; }
.main img { width: 64px; height: 64px; margin: -4px 0 2px; transition: transform 0.4s var(--ease-spring), filter 0.35s, opacity 0.35s; }
.main:active img { transform: scale(0.88); transition-duration: 0.12s; }
.name { display: -webkit-box; max-width: 100%; overflow: hidden; -webkit-box-orient: vertical; -webkit-line-clamp: 2; font-weight: 500; line-height: 1.2; overflow-wrap: anywhere; }
.more { position: absolute; top: 0; right: 0; height: 40px; }
.urgent { outline: 3px solid var(--primary); outline-offset: -3px; }
.bought { background: var(--surface); color: var(--muted); }
.bought img { filter: grayscale(1); opacity: 0.6; }
.bought .name { text-decoration: line-through; font-weight: 400; }
@media (hover: hover) {
  .more:hover { background: rgb(0 0 0 / 8%) !important; }
  .main:hover:not(:active) img { transform: translateY(-4px) rotate(-4deg) scale(1.06); }
}
</style>
