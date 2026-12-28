<script setup lang="ts">
import { PhCheckCircle, PhInfo, PhWarningCircle } from '@phosphor-icons/vue';
import { ref, useTemplateRef, watch } from 'vue';
import { t } from '../i18n';
import AppSheet from './AppSheet.vue';
import { question, toast, type ToastAction } from './feedback';

const skip = ref(false);
watch(question, () => (skip.value = false));

const icons = { info: PhInfo, success: PhCheckCircle, error: PhWarningCircle };
const box = useTemplateRef('box');
/** Открытое окно закрывает собой всю страницу, поэтому сообщение каждый раз поднимаем поверх него. */
watch(toast, (shown) => {
  if (!shown || !box.value?.showPopover) return;
  box.value.hidePopover();
  box.value.showPopover();
});

function act(action: ToastAction): void {
  toast.value = null;
  if ('run' in action) action.run();
}
</script>

<template>
  <AppSheet v-if="question" :title="question.title" @close="question.resolve({ ok: false, skip: false })">
    <p v-if="question.body" class="muted">{{ question.body }}</p>
    <label v-if="question.canSkip" class="row"><input v-model="skip" class="switch" type="checkbox" role="switch" />{{ t('dontAskAgain') }}</label>
    <div class="row">
      <button class="btn grow" type="button" @click="question.resolve({ ok: false, skip: false })">{{ t('cancel') }}</button>
      <button class="btn grow danger" type="button" @click="question.resolve({ ok: true, skip })">{{ question.action }}</button>
    </div>
  </AppSheet>
  <div ref="box" class="toasts" role="status" popover="manual">
    <Transition name="toast">
      <div v-if="toast" :key="toast.id" class="toast" :data-type="toast.type">
        <component :is="icons[toast.type]" class="icon" :size="22" weight="fill" aria-hidden="true" />
        <p>{{ toast.text }}</p>
        <template v-if="toast.action">
          <RouterLink v-if="'to' in toast.action" class="action" :to="toast.action.to" @click="act(toast.action)">{{ toast.action.label }}</RouterLink>
          <button v-else class="action" type="button" @click="act(toast.action)">{{ toast.action.label }}</button>
        </template>
      </div>
    </Transition>
  </div>
</template>

<style scoped>
.toasts { width: auto; height: auto; margin: 0; padding: 0; border: 0; background: none; color: inherit; overflow: visible; position: fixed; z-index: 100; inset: calc(16px + env(safe-area-inset-top)) 16px auto; white-space: pre-line; display: grid; justify-items: center; pointer-events: none; }
/* Фон сообщения обратный теме, поэтому и цвета значков взяты из другой темы. */
.toast { --accent: #ff9f88; --alarm: #ff7d99; display: flex; align-items: center; gap: 12px; max-width: 480px; padding: 6px 18px; border-radius: 14px; background: var(--ink); color: var(--ink-inverse); grid-area: 1 / 1; pointer-events: auto; }
:root[data-theme='dark'] .toast { --accent: #a82c12; --alarm: #b0123c; }
.toast p { min-width: 0; padding: 8px 0; overflow-wrap: anywhere; }
.icon { flex: none; }
.toast[data-type='success'] .icon { color: var(--accent); }
.toast[data-type='error'] .icon { color: var(--alarm); }
.action { flex: none; display: inline-flex; align-items: center; min-height: 44px; margin-right: -10px; padding: 0 10px; border-radius: 10px; color: var(--accent); font-weight: 500; }
.action:focus-visible { outline-color: var(--accent); }
.toast-enter-active { transition: opacity 0.25s, transform 0.4s var(--ease-spring); }
.toast-leave-active { transition: opacity 0.2s, transform 0.2s ease-in; }
.toast-enter-from, .toast-leave-to { opacity: 0; transform: translateY(-24px); }
</style>
