<script setup lang="ts">
import { ref } from 'vue';
import { track } from '../api/events';
import { pora } from '../api/pora';
import { t, type MessageKey } from '../i18n';
import AppSheet from './AppSheet.vue';
import ErrorBlock from './ErrorBlock.vue';
import { failureText, note, type Failure } from './failure';
import { showToast } from './feedback';

const emit = defineEmits<{ close: [] }>();
/** Заголовок — для службы поддержки, поэтому не переводится. */
const kinds: { title: string; label: MessageKey; hint: MessageKey }[] = [
  { title: 'Bug report', label: 'feedbackKindProblem', hint: 'feedbackHintProblem' },
  { title: 'Feature idea', label: 'feedbackKindIdea', hint: 'feedbackHintIdea' },
  { title: 'Feedback', label: 'feedbackKindOther', hint: 'supportSheetHint' },
];
const kind = ref(kinds[0]!);
const text = ref('');
const error = ref<Failure | null>(null);
const busy = ref(false);

async function send(): Promise<void> {
  if (!text.value.trim()) {
    error.value = note('supportEmptyError');
    return;
  }
  busy.value = true;
  error.value = null;
  try {
    await pora.support(kind.value.title, text.value.trim());
    track('support_message_sent');
    showToast(t('supportSent'), 'success');
    emit('close');
  } catch (e) {
    error.value = failureText(e, 'supportFailed');
  } finally {
    busy.value = false;
  }
}
</script>

<template>
  <AppSheet :title="t('supportMessage')" @close="$emit('close')">
    <form class="stack folds" @submit.prevent="send">
      <p class="muted">{{ t('supportMessageBottomSheetTopDescription') }}</p>
      <div class="wrap" role="group" :aria-label="t('supportMessage')">
        <button v-for="option in kinds" :key="option.title" class="chip" type="button" :aria-pressed="option.title === kind.title" @click="kind = option">{{ t(option.label) }}</button>
      </div>
      <textarea v-model="text" class="field" rows="6" maxlength="1000" autofocus :placeholder="t(kind.hint)" :aria-label="t(kind.hint)" />
      <ErrorBlock :failure="error" />
      <button class="btn primary" :disabled="busy">{{ t('supportMessageBottomSheetSendButton') }}</button>
    </form>
  </AppSheet>
</template>
