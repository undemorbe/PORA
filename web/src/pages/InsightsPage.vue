<script setup lang="ts">
import { computed, ref, watch } from 'vue';
import { useRouter } from 'vue-router';
import { usageSummary, type UsageSummary } from '../domain/assistant';
import { formatDate, sectionName, t, type MessageKey } from '../i18n';
import { useSession } from '../stores/session';
import { useStatistics } from '../stores/statistics';
import { dayKey, useUsage } from '../stores/usage';
import ActivityChart from '../ui/ActivityChart.vue';
import PageHeader from '../ui/PageHeader.vue';
import ProductArt from '../ui/ProductArt.vue';
import ShareBars from '../ui/ShareBars.vue';
import ErrorBlock from '../ui/ErrorBlock.vue';
import { failureText, loadFailure, type Failure } from '../ui/failure';

const PERIODS = [7, 30, 90];
const WEEKS = 4;
const router = useRouter();
const session = useSession();
const statistics = useStatistics();
const usage = useUsage();
const period = ref(7);
const summary = ref<UsageSummary | null>(null);
const error = ref<Failure | null>(null);
const ready = ref(false);
const blocked = ref<Failure | null>(null);

/** Инсайты открываются только с Premium, где они есть. */
async function open(): Promise<void> {
  blocked.value = null;
  try {
    if (!(await session.hasPremium('insights'))) {
      await router.replace({ name: 'PremiumRoute', query: { from: 'insights' } });
      return;
    }
    ready.value = true;
    void statistics.load();
  } catch (e) {
    blocked.value = loadFailure(e);
  }
}
void open();

/** Счётчики на экране свои, а частые покупки приходят с сервера. */
const missed = computed(() => (statistics.failed ? loadFailure(statistics.problem) : null));

async function calculate(): Promise<void> {
  error.value = null;
  try {
    summary.value = await usageSummary({ days: usage.days, period: period.value, now: new Date().toISOString(), logins: statistics.logins });
  } catch (e) {
    error.value = failureText(e, 'errorDuringLoading');
  }
}
watch([period, () => usage.days, () => statistics.logins], calculate, { immediate: true });

const number = (value: number) => String(Math.round(value * 10) / 10);
const kpis = computed(() => {
  const s = summary.value!;
  return [
    { value: s.added, label: t('insightsKpiAdded'), delta: s.addedDelta },
    { value: s.bought, label: t('insightsKpiBought'), delta: s.boughtDelta },
    { value: s.completionRate === null ? '—' : `${Math.round(s.completionRate * 100)}%`, label: t('insightsKpiCompletion') },
    { value: `${s.activeDays}/${s.periodDays}`, label: t('insightsKpiActiveDays'), delta: s.activeDaysDelta },
    { value: s.minutes, label: t('insightsKpiMinutes') },
    { value: s.opens, label: t('insightsKpiSessions'), hint: s.avgSessionMinutes && s.avgSessionMinutes >= 0.1 ? t('insightsAvgSession', { minutes: number(s.avgSessionMinutes) }) : '' },
  ];
});

const parts = { morning: ['insightsPartMorning', 'insightsPeakMorning'], afternoon: ['insightsPartAfternoon', 'insightsPeakAfternoon'], evening: ['insightsPartEvening', 'insightsPeakEvening'], night: ['insightsPartNight', 'insightsPeakNight'] } as const satisfies Record<string, readonly MessageKey[]>;
const rhythm = computed(() => {
  const counts = summary.value!.dayParts;
  return (Object.keys(parts) as (keyof typeof parts)[]).map((part) => ({ name: t(parts[part][0]), count: counts[part] }));
});
/** 1 января 2024 — понедельник. */
const weekday = (day: number, style: 'long' | 'short') => formatDate(new Date(2024, 0, day), { weekday: style });

const heatmap = computed(() => {
  const today = new Date();
  const monday = new Date(today.getFullYear(), today.getMonth(), today.getDate() - ((today.getDay() + 6) % 7) - 7 * (WEEKS - 1));
  const counts = summary.value!.heatmap;
  const max = Math.max(1, ...Object.values(counts));
  return Array.from({ length: WEEKS * 7 }, (_, i) => {
    const date = new Date(monday.getFullYear(), monday.getMonth(), monday.getDate() + i);
    const key = dayKey(date);
    const count = counts[key] ?? 0;
    return { key, count, today: key === dayKey(today), future: date > today, share: count ? 30 + Math.round((70 * count) / max) : 10, label: `${formatDate(date, { day: 'numeric', month: 'long' })}: ${count}` };
  });
});

const champion = computed(() => {
  const top = statistics.popular[0];
  return top?.quantity ? { name: top.name, count: top.quantity } : summary.value?.topBought[0];
});
const categories = computed(() => {
  const counts = new Map<string, number>();
  for (const { section } of statistics.products) if (section?.trim()) counts.set(section.trim(), (counts.get(section.trim()) ?? 0) + 1);
  const list = counts.size ? [...counts].map(([name, count]) => ({ name, count })) : (summary.value?.topSections ?? []);
  return list.sort((a, b) => b.count - a.count).slice(0, 6).map((c) => ({ ...c, name: sectionName(c.name) }));
});
const engagement = computed(() => {
  const s = summary.value!;
  return [
    [s.listsOpened, 'insightsKpiListsOpened'], [s.listsCreated, 'insightsKpiListsCreated'], [s.recipes, 'insightsKpiRecipes'], [s.aiMessages, 'insightsKpiAi'], [s.deleted, 'insightsKpiDeleted'],
  ] as const;
});
const allTime = computed(() => {
  const all = statistics.products;
  return [
    [new Set(all.map((p) => p.name.trim().toLowerCase())).size, 'insightsStatsProducts'],
    [all.filter((p) => p['remind-every-days']).length, 'insightsKpiReminders'],
    [all.filter((p) => p.urgent).length, 'insightsKpiUrgent'],
  ] as const;
});
function dueText(p: { 'how-often-ends': number; 'current-day': number }): string {
  const days = Math.ceil(p['how-often-ends'] * (1 - p['current-day']));
  return days > 0 ? t('insightsDueInDays', { days }) : t('insightsDueNow');
}
const popular = computed(() => statistics.popular.slice(0, 6).map((p) => ({ name: p.name, count: p.quantity, detail: p['how-often-ends'] > 0 ? t('insightsFreqEvery', { days: p['how-often-ends'] }) : undefined })));
</script>

<template>
  <div class="page narrow stack">
    <PageHeader up="/pora" :title="t('insightsTitle')" />
    <div v-if="ready" class="wrap">
      <button v-for="days in PERIODS" :key="days" class="chip" type="button" :aria-pressed="days === period" @click="period = days">{{ t('insightsPeriodDays', { days }) }}</button>
    </div>
    <ErrorBlock v-if="blocked" page :failure="blocked" :retry="open" />
    <ErrorBlock v-else-if="error" page :failure="error" :retry="calculate" />
    <div v-else-if="!ready || !summary" class="spinner" role="status" />
    <template v-else>
      <section class="card">
        <h2>{{ summary.currentStreak ? t('insightsStreakDays', { days: summary.currentStreak }) : t('insightsStreakStart') }}</h2>
        <p v-if="summary.bestStreak" class="muted">{{ t('insightsStreakBest', { days: summary.bestStreak }) }}</p>
      </section>
      <dl class="tiles two">
        <div v-for="kpi in kpis" :key="kpi.label" class="card">
          <dt class="small muted">{{ kpi.label }}</dt>
          <dd class="big">{{ kpi.value }} <span v-if="kpi.delta" class="small muted">{{ kpi.delta > 0 ? '+' : '−' }}{{ Math.abs(kpi.delta) }}%</span></dd>
          <dd v-if="kpi.hint" class="small muted">{{ kpi.hint }}</dd>
        </div>
      </dl>
      <ActivityChart :series="summary.series" />
      <section class="card stack">
        <h2>{{ t('insightsRhythmTitle') }}</h2>
        <template v-if="summary.peakDayPart">
          <ShareBars :items="rhythm" />
          <p class="muted">{{ t(parts[summary.peakDayPart][1]) }}<template v-if="summary.peakWeekday"><br />{{ t('insightsPeakWeekday', { day: weekday(summary.peakWeekday, 'long') }) }}</template></p>
        </template>
        <p v-else class="muted">{{ t('insightsNoUsageYet') }}</p>
      </section>
      <section class="card stack">
        <h2>{{ t('insightsHeatmapTitle') }}</h2>
        <div class="heat">
          <span v-for="day in 7" :key="day" class="small muted" aria-hidden="true">{{ weekday(day, 'short') }}</span>
          <span v-for="cell in heatmap" :key="cell.key" class="cell" :class="{ today: cell.today, future: cell.future }" :style="{ '--share': `${cell.share}%` }" :title="cell.future ? undefined : cell.label"><span v-if="cell.count" class="sr-only">{{ cell.label }}</span></span>
        </div>
      </section>
      <section v-if="statistics.due.length" class="stack">
        <h2>{{ t('insightsDueSoonTitle') }}</h2>
        <ul class="rows"><li v-for="p in statistics.due" :key="p.name" class="line"><span class="grow">{{ p.name }}</span><span class="small muted">{{ dueText(p) }}</span></li></ul>
      </section>
      <section v-if="champion" class="card row champion">
        <ProductArt :name="champion.name" />
        <div class="grow"><p class="small muted">{{ t('insightsChampionKicker') }}</p><h2>{{ champion.name }}</h2><p class="muted">{{ t('insightsChampionSubtitle', { count: champion.count }) }}</p></div>
      </section>
      <section v-if="summary.topBought.length > 1" class="card stack"><h2>{{ t('insightsTopBoughtTitle') }}</h2><ShareBars :items="summary.topBought.slice(0, 5)" /></section>
      <section v-if="categories.length" class="card stack"><h2>{{ t('insightsCategoriesTitle') }}</h2><ShareBars :items="categories" /></section>
      <section v-for="[title, tiles] in [['insightsEngagementTitle', engagement], ['insightsAllTimeTitle', allTime]] as const" :key="title" class="stack">
        <h2>{{ t(title) }}</h2>
        <dl class="tiles"><div v-for="[value, label] in tiles" :key="label" class="card"><dt class="small muted">{{ t(label) }}</dt><dd class="big">{{ value }}</dd></div></dl>
      </section>
      <section class="card stack">
        <h2>{{ t('insightsPopular') }}</h2>
        <ShareBars v-if="popular.length" :items="popular" />
        <ErrorBlock v-else-if="missed" :failure="missed" :retry="statistics.load" />
        <p v-else class="muted">{{ t('insightsEmpty') }}</p>
      </section>
      <p class="small muted center">{{ t('insightsLocalNote') }}</p>
    </template>
  </div>
</template>

<style scoped>
.tiles { display: grid; grid-template-columns: repeat(auto-fill, minmax(130px, 1fr)); gap: 8px; margin: 0; }
.tiles.two { grid-template-columns: 1fr 1fr; }
.tiles .card { display: flex; flex-direction: column-reverse; justify-content: flex-end; }
.tiles.two .card { min-height: 92px; }
dd { margin: 0; }
.big { font-size: 1.625rem; font-weight: 700; }
.heat { display: grid; grid-template-columns: repeat(7, minmax(0, 40px)); gap: 4px; text-align: center; }
.cell { aspect-ratio: 1; border-radius: 8px; background: color-mix(in srgb, var(--chart-bought) var(--share), var(--surface)); }
.cell.today { outline: 2px solid var(--ink); outline-offset: -2px; }
.cell.future { visibility: hidden; }
.champion img { width: 72px; }
</style>
