<script setup lang="ts">
/** Режим «В магазине» в миниатюре: кнопка работает. */
import { computed, ref } from 'vue';
import type { SiteContent } from '../content/types';
import { postpone, shopOrder } from '../domain/shopping';
import { t } from '../i18n';
import ClipArt from '../ui/ClipArt.vue';
import ProductArt from '../ui/ProductArt.vue';

const props = defineProps<{ text: SiteContent['landing']['shop']; /** Названия из пробного списка. */ items: string[] }>();
/** Лук — с количеством, дальше сыр и апельсины из пробного списка. */
const goods = computed(() => [
  { id: 'onion', name: props.text.product, amount: props.text.amount },
  { id: 'cheese', name: props.items[2]!, amount: '' },
  { id: 'orange', name: props.items[3]!, amount: '' },
]);
const taken = ref<string[]>([]);
const later = ref<string[]>([]);
const order = computed(() => shopOrder(goods.value.filter(({ id }) => !taken.value.includes(id)), later.value));
const current = computed(() => order.value[0]);
const last = computed(() => goods.value.find(({ id }) => id === taken.value.at(-1)));
</script>

<template>
  <div class="card3">
    <p class="left">{{ current ? t('itemsLeft', { count: order.length }) : '' }}</p>
    <div class="stage" aria-live="polite">
      <Transition name="next">
        <div v-if="current" :key="current.id" class="item"><ProductArt :art="current.id" /><b>{{ current.name }}</b><span>{{ current.amount }}</span></div>
        <div v-else class="item"><ClipArt clip="done" :size="200" /><b>{{ t('allBought') }}</b></div>
      </Transition>
    </div>
    <button v-if="current" class="btn take" type="button" @click="taken.push(current.id)">{{ t('shopTaken') }}</button>
    <button v-if="order[1]" class="btn later" type="button" @click="later = postpone(later, current!.id)">{{ t('shopLater', { name: order[1].name }) }}</button>
    <button v-else-if="last" class="btn undo" type="button" @click="taken.pop()">{{ t('shopUndo', { name: last.name }) }}</button>
  </div>
</template>

<style scoped>
.card3 { display: grid; gap: 16px; width: min(100%, 340px); padding: 20px; border-radius: 36px; background: #1d3fbb; color: #fff; }
.stage { display: grid; place-items: center; min-height: 320px; overflow: hidden; }
.item { grid-area: 1 / 1; display: grid; justify-items: center; gap: 4px; text-align: center; }
.item > img { width: 200px; margin-bottom: 8px; }
b { font-size: 2.25rem; line-height: 1.1; }
span { font-size: 1.375rem; font-weight: 500; }
.btn { min-height: 76px; border-radius: 38px; }
.take { background: #ffd03b !important; color: #111; font-size: 1.625rem; font-weight: 700; }
.undo, .later { min-height: 52px; background: #16319a !important; }
.left { min-height: 1.35em; font-weight: 500; }
.next-enter-active { transition: opacity 0.3s, transform 0.5s var(--ease-spring); }
.next-leave-active { transition: opacity 0.2s, transform 0.3s ease-in; }
.next-enter-from { opacity: 0; transform: translateX(72px) rotate(3deg); }
.next-leave-to { opacity: 0; transform: translateY(56px) scale(0.5); }
</style>
