<script setup lang="ts">
import { PhEye, PhEyeSlash } from '@phosphor-icons/vue';
import { ref, useId } from 'vue';
import { t } from '../i18n';
import SoftFold from './SoftFold.vue';

defineProps<{ label: string; autocomplete: string; error?: string; hint?: string }>();
const value = defineModel<string>({ required: true });
const shown = ref(false);
const id = useId();
</script>

<template>
  <div class="label folds">
    <label :for="id">{{ label }}</label>
    <div class="box">
      <input :id="id" v-model="value" class="field ym-hide-content" :type="shown ? 'text' : 'password'" maxlength="128" :autocomplete="autocomplete" autocapitalize="none" spellcheck="false" :aria-invalid="!!error" :aria-describedby="`${id}-note`" />
      <button class="icon-btn" type="button" :aria-label="t(shown ? 'passwordHide' : 'passwordShow')" @click="shown = !shown"><component :is="shown ? PhEyeSlash : PhEye" :size="24" /></button>
    </div>
    <SoftFold :open="!!(error || hint)"><p :id="`${id}-note`" class="small" :class="error ? 'danger' : 'muted'" :role="error ? 'alert' : undefined">{{ error || hint }}</p></SoftFold>
  </div>
</template>

<style scoped>
.box { position: relative; }
.field { padding-right: 60px; }
.icon-btn { position: absolute; top: 50%; right: 6px; translate: 0 -50%; }
p { font-weight: 400; }
</style>
