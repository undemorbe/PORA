<script setup lang="ts">
import { ref } from 'vue';
import { pora } from '../api/pora';
import type { Person } from '../api/types';
import { personName } from '../domain/shopping';
import { t } from '../i18n';
import AppSheet from './AppSheet.vue';
import ErrorBlock from './ErrorBlock.vue';
import { failureText, type Failure } from './failure';
import { showToast } from './feedback';

const props = defineProps<{ item: string; name: string; people: Person[] }>();
const emit = defineEmits<{ close: [] }>();
/** Никого не выбрали — значит, всем. */
const to = ref<string[]>([]);
const message = ref('');
const busy = ref(false);
const error = ref<Failure | null>(null);

const toggle = (id: string) => (to.value = to.value.includes(id) ? to.value.filter((x) => x !== id) : [...to.value, id]);

async function send(): Promise<void> {
  busy.value = true;
  error.value = null;
  try {
    await pora.notify(props.item, to.value, message.value.trim());
    showToast(t('notifySent'), 'success');
    emit('close');
  } catch (e) {
    error.value = failureText(e, 'errorNotify');
  } finally {
    busy.value = false;
  }
}
</script>

<template>
  <AppSheet :title="t('notifyAboutItem')" @close="$emit('close')">
    <p v-if="!people.length" class="muted">{{ t('nooneToNotify') }}</p>
    <form v-else class="stack folds" @submit.prevent="send">
      <div class="wrap" role="group" :aria-label="t('notifyRecipients')">
        <button class="chip" type="button" :aria-pressed="!to.length" @click="to = []">{{ t('notifyEveryone') }}</button>
        <button v-for="person in people" :key="person.id" class="chip" type="button" :aria-pressed="to.includes(person.id)" @click="toggle(person.id)">{{ personName(person) }}</button>
      </div>
      <label class="label">{{ t('notifyMessageLabel') }}
        <textarea v-model="message" class="field" rows="3" maxlength="200" :placeholder="t('notifyHint', { itemName: name })" />
      </label>
      <ErrorBlock :failure="error" />
      <button class="btn primary" :disabled="busy">{{ t('notifySend') }}</button>
    </form>
  </AppSheet>
</template>
