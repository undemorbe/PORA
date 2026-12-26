<script setup lang="ts">
/** Режим «В магазине» в миниатюре: кнопка работает. */
import { ref } from 'vue';
import type { SiteContent } from '../content/types';
import { t } from '../i18n';
import ClipArt from '../ui/ClipArt.vue';
import ProductArt from '../ui/ProductArt.vue';

defineProps<{ text: SiteContent['landing']['shop'] }>();
const taken = ref(false);
</script>

<template>
  <div class="card3">
    <div class="stage" aria-live="polite">
      <Transition name="next">
        <div v-if="!taken" class="item"><ProductArt art="onion" /><b>{{ text.product }}</b><span>{{ text.amount }}</span></div>
        <div v-else class="item"><ClipArt clip="done" :size="200" /><b>{{ t('allBought') }}</b></div>
      </Transition>
    </div>
    <button class="btn" :class="taken ? 'undo' : 'take'" type="button" @click="taken = !taken">{{ taken ? t('shopUndo', { name: text.product }) : t('shopTaken') }}</button>
  </div>
</template>

<style scoped>
.card3 { display: grid; gap: 16px; width: min(100%, 340px); padding: 20px; border-radius: 36px; background: #1d3fbb; color: #fff; }
.stage { display: grid; place-items: center; min-height: 340px; overflow: hidden; }
.item { grid-area: 1 / 1; display: grid; justify-items: center; gap: 4px; text-align: center; }
.item > img { width: 200px; margin-bottom: 8px; }
b { font-size: 2.25rem; line-height: 1.1; }
span { font-size: 1.375rem; font-weight: 500; }
.btn { min-height: 76px; border-radius: 38px; }
.take { background: #ffd03b !important; color: #111; font-size: 1.625rem; font-weight: 700; }
.undo { background: #16319a !important; }
.next-enter-active { transition: opacity 0.3s, transform 0.5s var(--ease-spring); }
.next-leave-active { transition: opacity 0.2s, transform 0.3s ease-in; }
.next-enter-from { opacity: 0; transform: translateX(72px) rotate(3deg); }
.next-leave-to { opacity: 0; transform: translateY(56px) scale(0.5); }
</style>
