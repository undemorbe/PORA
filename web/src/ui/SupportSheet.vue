<script setup lang="ts">
import { ref } from 'vue';
import { track } from '../api/events';
import { pora } from '../api/pora';
import { t } from '../i18n';
import AppSheet from './AppSheet.vue';
import { showToast } from './feedback';

const emit = defineEmits<{ close: [] }>();
const text = ref('');
const error = ref('');
const busy = ref(false);

async function send(): Promise<void> {
  if (!text.value.trim()) {
    error.value = t('supportEmptyError');
    return;
  }
  busy.value = true;
  error.value = '';
  try {
    await pora.support('User support request', text.value.trim());
    track('support_message_sent');
    showToast(t('supportSent'));
    emit('close');
  } catch {
    error.value = t('supportFailed');
  } finally {
    busy.value = false;
  }
}
</script>

<template>
  <AppSheet :title="t('supportMessage')" @close="$emit('close')">
    <form class="stack" @submit.prevent="send">
      <p class="muted">{{ t('supportMessageBottomSheetTopDescription') }}</p>
      <textarea v-model="text" class="field" rows="6" maxlength="1000" autofocus :placeholder="t('supportSheetHint')" :aria-label="t('supportSheetHint')" />
      <p v-if="error" class="danger" role="alert">{{ error }}</p>
      <button class="btn primary" :disabled="busy">{{ t('supportMessageBottomSheetSendButton') }}</button>
    </form>
  </AppSheet>
</template>
