<script setup lang="ts">
import { ref } from 'vue';
import { useRouter } from 'vue-router';
import { ApiError } from '../api/client';
import { t } from '../i18n';
import { useGroups } from '../stores/groups';
import AppSheet from './AppSheet.vue';
import ErrorBlock from './ErrorBlock.vue';
import { failureText, type Failure } from './failure';

const emit = defineEmits<{ close: []; created: [id: string] }>();
const groups = useGroups();
const router = useRouter();
const name = ref('');
const shared = ref(true);
const busy = ref(false);
const error = ref<Failure | null>(null);

async function submit(): Promise<void> {
  const title = name.value.trim();
  if (!title || busy.value) return;
  busy.value = true;
  error.value = null;
  try {
    emit('created', await groups.create(title, shared.value));
    emit('close');
  } catch (e) {
    if (e instanceof ApiError && e.code === 'LIST_LIMIT_REACHED') void router.push({ name: 'PremiumRoute', query: { from: 'list_limit' } });
    else error.value = failureText(e);
  } finally {
    busy.value = false;
  }
}
</script>

<template>
  <AppSheet :title="t('newList')" @close="$emit('close')">
    <form class="stack folds" @submit.prevent="submit">
      <input v-model="name" class="field" :placeholder="t('listNamePlaceholder')" :aria-label="t('listNamePlaceholder')" maxlength="60" autofocus />
      <label class="row">
        <span class="grow"><b>{{ t('sharedList') }}</b><br /><span class="small muted">{{ t('sharedListHint') }}</span></span>
        <input v-model="shared" class="switch" type="checkbox" role="switch" />
      </label>
      <ErrorBlock :failure="error" />
      <button class="btn primary" :disabled="busy || !name.trim()">{{ t('familiesCreate') }}</button>
      <RouterLink class="btn text" to="/join">{{ t('haveInviteCode') }}</RouterLink>
    </form>
  </AppSheet>
</template>

<style scoped>b { font-weight: 500; }</style>
