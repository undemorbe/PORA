<script setup lang="ts">
import { ref } from 'vue';
import { useRouter } from 'vue-router';
import { parseInviteCode } from '../domain/core';
import { t } from '../i18n';
import { useGroups } from '../stores/groups';
import ErrorBlock from '../ui/ErrorBlock.vue';
import { badInvite, inviteFailure, type Failure } from '../ui/failure';
import { showToast } from '../ui/feedback';
import PageHeader from '../ui/PageHeader.vue';
import { vFocus } from '../ui/focus';

const props = defineProps<{ code?: string }>();
const groups = useGroups();
const router = useRouter();
const text = ref(props.code ?? '');
const error = ref<Failure | null>(null);
const busy = ref(false);

async function join(): Promise<void> {
  const code = parseInviteCode(text.value);
  if (!code) {
    error.value = badInvite();
    return;
  }
  busy.value = true;
  error.value = null;
  try {
    const id = await groups.join(code);
    showToast(t('connectionSuccess'), 'success');
    await router.replace(id ? { name: 'ListRoute', params: { id } } : '/');
  } catch (e) {
    error.value = inviteFailure(e);
  } finally {
    busy.value = false;
  }
}
</script>

<template>
  <div class="page narrow">
    <PageHeader up="/" :title="t('joinListTitle')" />
    <form class="stack folds" @submit.prevent="join">
      <p class="muted">{{ t('joinListHint') }}</p>
      <input v-model="text" class="field" maxlength="200" autocomplete="off" autocapitalize="none" spellcheck="false" v-focus :aria-label="t('joinListTitle')" :aria-invalid="!!error" />
      <ErrorBlock :failure="error" />
      <button class="btn primary" :disabled="busy || !text.trim()">{{ t('familiesConnect') }}</button>
    </form>
  </div>
</template>
