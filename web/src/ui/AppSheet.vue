<script setup lang="ts">
/** Окно поверх страницы: снизу на телефоне, по центру на большом экране. */
import { PhX } from '@phosphor-icons/vue';
import { nextTick, onMounted, ref, useId } from 'vue';
import { t } from '../i18n';

defineProps<{ title: string }>();
const emit = defineEmits<{ close: [] }>();
const dialog = ref<HTMLDialogElement>();
const titleId = useId();
onMounted(() => dialog.value?.showModal());

const EXIT = { duration: 200, easing: 'ease-in', fill: 'forwards' } as const;
let closing = false;
/** Сначала окно уезжает, потом о закрытии узнаёт страница. */
async function close(): Promise<void> {
  if (closing) return;
  closing = true;
  const sheet = dialog.value;
  let animations: Animation[] = [];
  if (typeof sheet?.animate === 'function' && !matchMedia('(prefers-reduced-motion: reduce)').matches) {
    animations = [
      sheet.animate({ opacity: 0, transform: 'translateY(48px)' }, EXIT),
      sheet.animate({ opacity: 0 }, { ...EXIT, pseudoElement: '::backdrop' }),
    ];
    // Отмена (окно убрали раньше) — тоже конец.
    await Promise.allSettled(animations.map((animation) => animation.finished));
  }
  emit('close');
  // Страница оставила окно открытым — возвращаем его на место.
  await nextTick();
  animations.forEach((animation) => animation.cancel());
  closing = false;
}
</script>

<template>
  <dialog ref="dialog" class="sheet" :aria-labelledby="titleId" @cancel.prevent="close" @mousedown.self="close">
    <div class="body stack">
      <header class="row">
        <h2 :id="titleId" class="grow">{{ title }}</h2>
        <button class="icon-btn" type="button" :aria-label="t('close')" @click="close"><PhX :size="22" /></button>
      </header>
      <slot />
    </div>
  </dialog>
</template>

<style scoped>
.sheet { width: min(100%, 520px); max-width: none; max-height: 92dvh; margin: auto auto 0; padding: 0; border: 0; border-radius: 24px 24px 0 0; background: var(--bg); color: var(--ink); }
.sheet { animation: sheet-in 0.4s var(--ease-out); }
.sheet::backdrop { background: rgb(0 0 0 / 50%); animation: fade-in 0.25s ease-out; }
@keyframes sheet-in { from { opacity: 0; transform: translateY(48px); } }
.body { padding: 16px 20px calc(20px + env(safe-area-inset-bottom)); }
@media (min-width: 600px) { .sheet { margin: auto; border-radius: 24px; animation-timing-function: var(--ease-spring); } }
</style>
