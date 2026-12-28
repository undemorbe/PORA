<script setup lang="ts">
import { PhCalendarDots, PhCalendarX, PhChartBar, PhChatCircle, PhCookingPot, PhListChecks, PhUser, PhUserCircle } from '@phosphor-icons/vue';
import { computed, ref } from 'vue';
import { useRoute } from 'vue-router';
import { track } from '../api/events';
import { pora } from '../api/pora';
import type { Plan, PremiumFeature } from '../api/types';
import { formatDate, t } from '../i18n';
import { useSession } from '../stores/session';
import ClipArt from '../ui/ClipArt.vue';
import ErrorBlock from '../ui/ErrorBlock.vue';
import { loadFailure, type Failure } from '../ui/failure';
import PageHeader from '../ui/PageHeader.vue';

const SOURCES = ['settings', 'list_limit', 'ai_chat', 'ai_config', 'week_menu', 'insights', 'recipe_import'];
const session = useSession();
const route = useRoute();
const from = String(route.query.from ?? '');
track('paywall_viewed', { source: SOURCES.includes(from) ? from : 'settings' });

const plans = ref<Plan[]>([]);
const failure = ref<Failure | null>(null);
/** Без ответа страница остаётся полезной, но человек должен знать, что показано не всё. */
async function load(): Promise<void> {
  failure.value = null;
  const [subscription, offers] = await Promise.allSettled([session.loadSubscription(), pora.plans()]);
  if (offers.status === 'fulfilled') plans.value = offers.value.plans ?? [];
  const failed = [subscription, offers].find((r) => r.status === 'rejected');
  if (failed) failure.value = loadFailure(failed.reason);
}
void load();

const status = computed(() => session.subscription);
/** Возможность, за которой пришли, если тариф её не включает. */
const missing = computed(() => {
  const feature = ({ week_menu: 'week-menu', insights: 'insights' } as Record<string, PremiumFeature>)[from];
  return feature && status.value?.premium && status.value[feature] === false ? feature : null;
});
const featureName = (feature: PremiumFeature) => t(feature === 'insights' ? 'insightsTitle' : 'premiumFeatureWeekMenu');
/** «Только в тарифах: …», если возможность есть не во всех. */
function onlyIn(feature: PremiumFeature): string {
  const names = plans.value.filter((p) => p[feature] !== false).map((p) => p.name);
  return names.length && names.length < plans.value.length ? t('premiumOnlyInPlans', { plans: names.join(', ') }) : '';
}
const included = (plan: Plan) => [
  t('premiumPlanAi', { count: plan['ai-requests'] }),
  ...(['week-menu', 'insights'] as const).filter((f) => plan[f]).map(featureName),
  ...((plan.members ?? 1) > 1 ? [t('premiumPlanFamily', { count: plan.members! })] : []),
];
const problem = computed(() => ['grace_period', 'on_hold'].includes(status.value?.state ?? ''));
const until = computed(() => {
  const s = status.value;
  if (!s?.['expires-at']) return '';
  const date = formatDate(s['expires-at'], { day: 'numeric', month: 'long', year: 'numeric' });
  return t(s['auto-renewing'] ? 'premiumRenewsOn' : 'premiumActiveUntil', { date });
});
const manage = computed(() => `https://play.google.com/store/account/subscriptions?sku=${encodeURIComponent(status.value?.['product-id'] ?? '')}&package=com.boris.pora`);
</script>

<template>
  <div class="page narrow stack folds">
    <PageHeader up="/settings" :title="t('premiumTitle')" />
    <ClipArt clip="premium" :size="184" />
    <h2>{{ t('premiumHeadline') }}</h2>
    <ul class="rows">
      <li class="line"><PhChatCircle :size="26" /><span>{{ t('premiumFeatureAi') }}<br /><span class="small muted">{{ t('premiumFeatureAiSub') }}</span></span></li>
      <li class="line"><PhListChecks :size="26" /><span>{{ t('premiumFeatureLists') }}<template v-if="status && status['lists-limit'] !== null"><br /><span class="small muted">{{ t('premiumListsUsage', { used: status['lists-used'], limit: status['lists-limit'] }) }}</span></template></span></li>
      <li class="line"><PhCookingPot :size="26" /><span>{{ t('premiumFeatureRecipes') }}<br /><span class="small muted">{{ t('premiumFeatureRecipesSub') }}</span></span></li>
      <li class="line"><PhCalendarDots :size="26" /><span>{{ t('premiumFeatureWeekMenu') }}<br /><span class="small muted">{{ t('premiumFeatureWeekMenuSub') }}<template v-if="onlyIn('week-menu')"><br />{{ onlyIn('week-menu') }}</template></span></span></li>
      <li class="line"><PhChartBar :size="26" /><span>{{ t('insightsTitle') }}<br /><span class="small muted">{{ t('insightsEntrySubtitle') }}<template v-if="onlyIn('insights')"><br />{{ onlyIn('insights') }}</template></span></span></li>
    </ul>
    <ErrorBlock :failure="failure" :retry="load" />
    <section v-if="status && (status.premium || problem)" class="card stack">
      <div>
        <h3>{{ problem ? t('premiumPaymentProblem') : status['plan-name'] ? t('premiumActivePlan', { plan: status['plan-name'] }) : t('premiumActive') }}</h3>
        <p class="muted">{{ problem ? t('premiumPaymentProblemSub') : status.shared ? t('premiumShared') : until }}</p>
      </div>
      <p v-if="missing">{{ t('premiumNotInPlan', { feature: featureName(missing) }) }}<template v-if="onlyIn(missing)"><br /><span class="small muted">{{ onlyIn(missing) }}</span></template></p>
      <p v-if="status['ai-budget-left'] !== undefined">{{ t('premiumAiLeft', { percent: status['ai-budget-left'] }) }}<br /><span class="small muted">{{ t('premiumAiLeftSub') }}</span></p>
      <a v-if="status.provider === 'google_play' && !status.shared" class="btn primary" :href="manage" target="_blank" rel="noopener noreferrer">{{ t('premiumManage') }}</a>
    </section>
    <template v-else>
      <ul v-if="plans.length" class="rows">
        <li v-for="plan in plans" :key="plan.code" class="line"><span>{{ plan.name }}<template v-for="line in included(plan)" :key="line"><br /><span class="small muted">{{ line }}</span></template></span></li>
      </ul>
      <p class="card">{{ t('premiumInApp') }}</p>
      <p class="small muted">{{ t('premiumFreeKept') }}</p>
    </template>
    <h2>{{ t('premiumHowTitle') }}</h2>
    <ul class="rows">
      <li class="line"><PhUserCircle :size="26" /><span>{{ t('premiumHowAccount') }}<br /><span class="small muted">{{ t('premiumHowAccountSub') }}</span></span></li>
      <li class="line"><PhUser :size="26" /><span>{{ t('premiumHowPersonal') }}<br /><span class="small muted">{{ t('premiumHowPersonalSub') }}</span></span></li>
      <li class="line"><PhCalendarX :size="26" /><span>{{ t('premiumHowCancel') }}<br /><span class="small muted">{{ t('premiumHowCancelSub') }}</span></span></li>
    </ul>
    <RouterLink class="btn text" to="/privacy">{{ t('settingsPrivacy') }}</RouterLink>
  </div>
</template>

<style scoped>.line > svg { flex: none; }</style>
