<script setup lang="ts">
import { ref, watch } from 'vue';
import { t } from '../i18n';
import AppSheet from './AppSheet.vue';
import { question, toast } from './feedback';

const skip = ref(false);
watch(question, () => (skip.value = false));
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
  <div class="toasts" role="status"><Transition name="toast"><p v-if="toast" :key="toast.id">{{ toast.text }}</p></Transition></div>
</template>

<style scoped>
.toasts { position: fixed; z-index: 100; inset: calc(16px + env(safe-area-inset-top)) 16px auto; white-space: pre-line; display: grid; justify-items: center; pointer-events: none; }
p { max-width: 480px; padding: 14px 18px; border-radius: 14px; background: var(--ink); color: var(--ink-inverse); grid-area: 1 / 1; }
.toast-enter-active { transition: opacity 0.25s, transform 0.4s var(--ease-spring); }
.toast-leave-active { transition: opacity 0.2s, transform 0.2s ease-in; }
.toast-enter-from, .toast-leave-to { opacity: 0; transform: translateY(-24px); }
</style>
