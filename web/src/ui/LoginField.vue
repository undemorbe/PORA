<script setup lang="ts">
import { useId } from 'vue';
import { t } from '../i18n';
import SoftFold from './SoftFold.vue';

defineProps<{ error?: string }>();
const value = defineModel<string>({ required: true });
const id = useId();

function onInput(event: Event): void {
  const field = event.target as HTMLInputElement;
  value.value = field.value = field.value.replace(/\s/g, '');
}
</script>

<template>
  <div class="label folds">
    <label :for="id">{{ t('passwordLoginLabel') }}</label>
    <input :id="id" class="field ym-hide-content" :value="value" type="text" maxlength="64" name="username" autocomplete="username" autocapitalize="none" spellcheck="false" :aria-invalid="!!error" :aria-describedby="`${id}-note`" @input="onInput" />
    <SoftFold :open="!!error"><p :id="`${id}-note`" class="small danger" role="alert">{{ error }}</p></SoftFold>
  </div>
</template>

<style scoped>
p { font-weight: 400; }
</style>
