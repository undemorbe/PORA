<script setup lang="ts">
/** Ошибка внутри страницы: что случилось, что делать и кнопка, если она поможет. Родителю нужен класс `folds` (см. SoftFold). */
import { PhWarningCircle } from '@phosphor-icons/vue';
import { t } from '../i18n';
import ClipArt from './ClipArt.vue';
import type { Failure } from './failure';
import SoftFold from './SoftFold.vue';

defineOptions({ inheritAttrs: false });
defineProps<{
  failure: Failure | null;
  /** Без него кнопки «Повторить» нет: рядом уже есть кнопка отправки. */
  retry?: () => unknown;
  /** Ошибка вместо всей страницы. */
  page?: boolean;
}>();
</script>

<template>
  <component :is="page ? 'div' : SoftFold" v-bind="page ? {} : { open: !!failure }">
    <div v-if="failure" v-bind="$attrs" class="error" :class="page ? 'page-error' : 'card'" role="alert">
      <ClipArt v-if="page" :clip="failure.clip ?? 'error'" />
      <PhWarningCircle v-else class="icon" :size="22" weight="fill" aria-hidden="true" />
      <div class="text">
        <p class="title">{{ failure.title }}</p>
        <p v-if="failure.hint" class="small muted">{{ failure.hint }}</p>
        <button v-if="failure.remedy === 'retry' && retry" class="btn" :class="{ text: !page }" type="button" @click="retry()">{{ t('retry') }}</button>
        <RouterLink v-else-if="failure.remedy === 'plans'" class="btn" :class="{ text: !page }" to="/premium">{{ t('errorSeePlans') }}</RouterLink>
      </div>
    </div>
  </component>
</template>

<style scoped>
.card { display: flex; gap: 12px; border: 1px solid var(--border); text-align: left; }
.icon { flex: none; color: var(--danger); }
.text { min-width: 0; overflow-wrap: anywhere; }
.title { font-weight: 500; }
.small { margin-top: 4px; }
.btn.text { justify-content: start; margin: 4px 0 -10px; padding-inline: 0; }
.btn.text:hover { background: none; }
.page-error { padding: 24px 0; text-align: center; }
.page-error .title { margin-top: 16px; font-size: 1.25rem; }
.page-error .btn { margin-top: 16px; }
</style>
