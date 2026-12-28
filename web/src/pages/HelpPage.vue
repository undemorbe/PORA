<script setup lang="ts">
import { PhArrowClockwise, PhCaretDown } from '@phosphor-icons/vue';
import { replayTours } from '../domain/hints';
import { t, type MessageKey } from '../i18n';
import { showToast } from '../ui/feedback';
import PageHeader from '../ui/PageHeader.vue';

const questions: [MessageKey, MessageKey][] = [
  ['helpFaqAddManyQ', 'helpFaqAddManyA'],
  ['helpFaqBoughtQ', 'helpFaqBoughtA'],
  ['helpFaqShareQ', 'helpFaqShareA'],
  ['helpFaqShopModeQ', 'helpFaqShopModeA'],
  ['helpFaqPoraQ', 'helpFaqPoraA'],
  ['helpFaqRecipeQ', 'helpFaqRecipeA'],
  ['helpFaqBoughtGoneQ', 'helpFaqBoughtGoneA'],
  ['helpFaqPremiumQ', 'helpFaqPremiumA'],
  ['helpFaqDeleteAccountQ', 'helpFaqDeleteAccountA'],
];

function replay(): void {
  replayTours();
  showToast(t('helpReplayHintsDone'), 'success');
}
</script>

<template>
  <div class="page narrow stack">
    <PageHeader up="/settings" :title="t('helpTitle')" />
    <div class="rows">
      <button class="line" type="button" @click="replay"><PhArrowClockwise :size="24" /><span>{{ t('helpReplayHints') }}<br /><span class="small muted">{{ t('helpReplayHintsSubtitle') }}</span></span></button>
    </div>
    <h2>{{ t('helpFaqTitle') }}</h2>
    <div class="rows">
      <details v-for="[question, answer] in questions" :key="question">
        <summary class="line"><span class="grow">{{ t(question) }}</span><PhCaretDown :size="18" /></summary>
        <p>{{ t(answer) }}</p>
      </details>
    </div>
  </div>
</template>

<style scoped>
.line > svg { flex: none; }
summary { cursor: pointer; list-style: none; }
summary::-webkit-details-marker { display: none; }
summary > svg { transition: transform 0.3s var(--ease-out); }
details[open] summary > svg { transform: rotate(180deg); }
details p { padding: 0 16px 16px; }
</style>
