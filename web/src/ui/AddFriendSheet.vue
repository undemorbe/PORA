<script setup lang="ts">
/** Добавить друга: ввести его код или отправить свой. */
import { ref } from 'vue';
import { parseInviteCode } from '../domain/core';
import { t } from '../i18n';
import { useFriends } from '../stores/friends';
import AppSheet from './AppSheet.vue';
import ErrorBlock from './ErrorBlock.vue';
import { badFriendCode, friendCodeFailure, type Failure } from './failure';
import { showToast } from './feedback';
import { requestResult } from './friendActions';
import { copyText, shareOrCopy } from './share';

const emit = defineEmits<{ close: [] }>();
const friends = useFriends();
const text = ref('');
const error = ref<Failure | null>(null);

async function submit(): Promise<void> {
  const code = parseInviteCode(text.value);
  if (!code) {
    error.value = badFriendCode();
    return;
  }
  error.value = null;
  try {
    const result = await friends.add({ code });
    if (!result) return;
    showToast(t(requestResult(result)), 'success');
    emit('close');
  } catch (e) {
    error.value = friendCodeFailure(e);
  }
}

const share = (code: string) => {
  const message = t('friendsShareText', { code });
  return shareOrCopy({ text: message }, message);
};
</script>

<template>
  <AppSheet :title="t('friendsAddTitle')" @close="emit('close')">
    <form class="stack folds" @submit.prevent="submit">
      <input v-model="text" class="field" maxlength="200" autofocus autocomplete="off" autocapitalize="none" spellcheck="false" :placeholder="t('friendsCodePlaceholder')" :aria-label="t('friendsCodePlaceholder')" :aria-invalid="!!error" />
      <ErrorBlock :failure="error" />
      <button class="btn primary" :disabled="friends.busy.has('code') || !text.trim()">{{ t('friendsAdd') }}</button>
    </form>
    <section v-if="friends.overview" class="stack mine">
      <div>
        <h3>{{ t('friendsMyCode') }}</h3>
        <p class="small muted">{{ t('friendsMyCodeHint') }}</p>
      </div>
      <div class="card row">
        <b class="grow code">{{ friends.overview.code }}</b>
        <button class="btn text" type="button" @click="copyText(friends.overview.code)">{{ t('householdCopyPill') }}</button>
      </div>
      <button class="btn" type="button" @click="share(friends.overview.code)">{{ t('friendsShareCode') }}</button>
    </section>
  </AppSheet>
</template>

<style scoped>
.mine { margin-top: 8px; }
.code { font-size: 1.125rem; overflow-wrap: anywhere; user-select: all; }
</style>
