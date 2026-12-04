<script setup lang="ts">
/** Выбор из готовых вариантов или свой вариант. */
import { computed, nextTick, ref } from 'vue';
import { t } from '../i18n';

const props = defineProps<{ label: string; options: string[]; format: (value: string) => string; max: number }>();
const value = defineModel<string>({ required: true });
const typing = ref(false);
const draft = ref('');
const field = ref<HTMLInputElement>();
const all = computed(() => (!value.value || props.options.includes(value.value) ? props.options : [...props.options, value.value]));

async function open(): Promise<void> {
  draft.value = '';
  typing.value = true;
  await nextTick();
  field.value?.focus();
}
function apply(): void {
  if (typing.value && draft.value.trim()) value.value = draft.value.trim();
  typing.value = false;
}
</script>

<template>
  <fieldset>
    <legend>{{ label }}</legend>
    <div class="wrap">
      <button v-for="option in all" :key="option" class="chip" type="button" :aria-pressed="option === value" @click="value = option">{{ format(option) }}</button>
      <input v-if="typing" ref="field" v-model="draft" class="field" :maxlength="max" :aria-label="label" @keydown.enter.prevent="apply" @keydown.esc="typing = false" @blur="apply" />
      <button v-else class="chip" type="button" aria-pressed="false" @click="open">{{ t('customValue') }}</button>
    </div>
  </fieldset>
</template>

<style scoped>
fieldset { min-width: 0; margin: 0; padding: 0; border: 0; }
legend { margin-bottom: 8px; padding: 0; font-weight: 500; }
.field { width: 150px; min-height: 44px; padding: 6px 14px; border-radius: 11px; }
</style>
