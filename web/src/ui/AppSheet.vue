<script setup lang="ts">
/** Окно поверх страницы: снизу на телефоне, по центру на большом экране. */
import { PhX } from '@phosphor-icons/vue';
import { onMounted, ref, useId } from 'vue';
import { t } from '../i18n';

defineProps<{ title: string }>();
const emit = defineEmits<{ close: [] }>();
const dialog = ref<HTMLDialogElement>();
const titleId = useId();
onMounted(() => dialog.value?.showModal());
</script>

<template>
  <dialog ref="dialog" class="sheet" :aria-labelledby="titleId" @cancel.prevent="emit('close')" @mousedown.self="emit('close')">
    <div class="body stack">
      <header class="row">
        <h2 :id="titleId" class="grow">{{ title }}</h2>
        <button class="icon-btn" type="button" :aria-label="t('close')" @click="emit('close')"><PhX :size="22" /></button>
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
@media (min-width: 600px) { .sheet { margin: auto; border-radius: 24px; } }
</style>
