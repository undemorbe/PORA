<script setup lang="ts">
import { PhArrowClockwise, PhCalendarDots, PhCaretRight, PhChartBar } from '@phosphor-icons/vue';
import { computed, ref } from 'vue';
import type { PopularProduct } from '../api/types';
import { addItem } from '../domain/addItems';
import { defaults, matchProduct } from '../domain/core';
import { newItem } from '../domain/shopping';
import { tipOfDay } from '../domain/tips';
import { t } from '../i18n';
import { daysSinceBought, useStatistics } from '../stores/statistics';
import { showError, showToast } from '../ui/feedback';
import ClipArt from '../ui/ClipArt.vue';
import HintTour from '../ui/HintTour.vue';
import ListPickerSheet from '../ui/ListPickerSheet.vue';
import MarkdownText from '../ui/MarkdownText.vue';
import ProductArt from '../ui/ProductArt.vue';

const SHOWN = 3;
const statistics = useStatistics();
const dismissed = ref<string[]>([]);
const adding = ref<PopularProduct | null>(null);
const tip = ref('');
const soon = computed(() => statistics.due.filter((p) => !dismissed.value.includes(p.name)).slice(0, SHOWN));

async function loadTip(fresh = false): Promise<void> {
  tip.value = '';
  tip.value = await tipOfDay(fresh);
}
void statistics.load().finally(() => loadTip());

function detail(product: PopularProduct): string {
  const days = daysSinceBought(product);
  if (days === null) return t('predictionBoughtRegularly');
  if (days === 0) return t('predictionBoughtToday');
  return days === 1 ? t('predictionBoughtYesterday') : t('predictionBoughtDaysAgo', { days });
}

async function add(list: string): Promise<void> {
  const { name } = adding.value!;
  adding.value = null;
  try {
    await addItem(list, newItem({ name, quantity: 1, unit: defaults.units[0]!, section: matchProduct(name).section || defaults.section }));
    dismissed.value.push(name);
    showToast(t('predictionsAdded'));
  } catch (e) {
    showError(e, 'quickAddFailed');
  }
}
</script>

<template>
  <div class="page narrow stack">
    <header class="row">
      <h1 class="grow" data-hint="pora-soon">{{ t('predictionsSectionSoon') }}</h1>
      <RouterLink class="icon-btn" data-hint="pora-insights" to="/insights" :aria-label="t('insightsTitle')"><PhChartBar :size="26" /></RouterLink>
    </header>
    <div v-if="statistics.loading && !statistics.popular.length" class="soon"><div class="spinner" role="status" /></div>
    <div v-else-if="statistics.failed" class="stack center">
      <ClipArt clip="offline" />
      <p class="muted">{{ t('errorDuringLoading') }}</p>
      <button class="btn" type="button" @click="statistics.load()">{{ t('retry') }}</button>
    </div>
    <p v-else-if="!soon.length" class="soon muted">{{ t('predictionsNothingSoon') }}</p>
    <ul v-else class="stack">
      <li v-for="product in soon" :key="product.name" class="card product">
        <ProductArt :name="product.name" />
        <span class="grow"><b>{{ product.name }}</b><br /><span class="small muted">{{ detail(product) }}</span></span>
        <span class="actions">
          <button class="btn text" type="button" @click="dismissed.push(product.name)">{{ t('predictionsDismiss') }}</button>
          <button class="btn primary" type="button" @click="adding = product">{{ t('predictionsAddToList') }}</button>
        </span>
      </li>
    </ul>
    <section class="card stack tip">
      <header class="row">
        <ClipArt class="face" clip="helper" :size="72" />
        <h2 class="grow">{{ t('aiTipOfDayLabel') }}</h2>
        <button class="icon-btn" type="button" :disabled="!tip" :aria-label="t('refresh')" @click="loadTip(true)"><PhArrowClockwise :size="22" /></button>
      </header>
      <div class="advice"><MarkdownText v-if="tip" class="appear" :text="tip" aria-live="polite" /><div v-else class="spinner" role="status" /></div>
    </section>
    <RouterLink class="rows" data-hint="pora-menu" to="/pora/menu">
      <span class="line"><PhCalendarDots :size="26" /><span class="grow">{{ t('weekMenuTitle') }}<br /><span class="small muted">{{ t('premiumFeatureWeekMenuSub') }}</span></span><PhCaretRight :size="18" /></span>
    </RouterLink>
    <RouterLink class="btn primary" data-hint="pora-chat" to="/pora/chat">{{ t('aiCtaTitle') }}</RouterLink>
  </div>
  <HintTour v-if="!statistics.loading && !statistics.failed" :tours="['pora']" />
  <ListPickerSheet v-if="adding" @close="adding = null" @pick="add" />
</template>

<style scoped>
.product { display: flex; flex-wrap: wrap; align-items: center; gap: 12px; }
.product img { width: 60px; }
.product .grow { flex-basis: 140px; overflow-wrap: anywhere; }
b { font-weight: 500; }
.actions { display: flex; gap: 4px; margin-left: auto; }
.actions .btn { min-height: 44px; padding: 8px 16px; border-radius: 12px; font-size: 1rem; }
.line > svg { flex: none; }
.tip { gap: 4px; }
/* Место под ответ занято заранее: разделы ниже не прыгают. */
.soon, .advice { min-height: 96px; }
.appear { animation: fade-in 0.35s ease-out; }
.face { margin: -8px 0 -4px -8px; }
</style>
