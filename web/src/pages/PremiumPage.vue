<script setup lang="ts">
import { PhCalendarDots, PhCalendarX, PhChartBar, PhChatCircle, PhCookingPot, PhListChecks, PhSparkle, PhUser, PhUserCircle } from '@phosphor-icons/vue';
import { computed, onBeforeUnmount, ref } from 'vue';
import { useRoute } from 'vue-router';
import { track } from '../api/events';
import { pora } from '../api/pora';
import type { Plan, PremiumFeature } from '../api/types';
import { formatDate, t } from '../i18n';
import { useSession } from '../stores/session';
import ClipArt from '../ui/ClipArt.vue';
import ErrorBlock from '../ui/ErrorBlock.vue';
import { loadFailure, type Failure } from '../ui/failure';
import { showError } from '../ui/feedback';
import PageHeader from '../ui/PageHeader.vue';

const SOURCES = ['settings', 'list_limit', 'ai_chat', 'ai_config', 'week_menu', 'insights', 'recipe_import'];
const session = useSession();
const route = useRoute();
const from = String(route.query.from ?? '');
track('paywall_viewed', { source: SOURCES.includes(from) ? from : 'settings' });

const plans = ref<Plan[]>([]);
const telegramBot = ref('');
const starsDays = ref(30);
const cryptoBotEnabled = ref(false);
const cryptoBotDays = ref(31);
const cryptoBotBonusDays = ref(1);
const failure = ref<Failure | null>(null);

const waitingKind = ref<'stars' | 'cryptobot' | null>(null);
const pendingInvoiceId = ref<number | null>(null);
const openingCrypto = ref<string | null>(null);
const checking = ref(false);

/** Без ответа страница остаётся полезной, но человек должен знать, что показано не всё. */
async function load(): Promise<void> {
  failure.value = null;
  const [subscription, offers] = await Promise.allSettled([session.loadSubscription(), pora.plans()]);
  if (offers.status === 'fulfilled') {
    plans.value = offers.value.plans ?? [];
    telegramBot.value = offers.value['telegram-bot'] ?? '';
    starsDays.value = offers.value['stars-days'] ?? 30;
    cryptoBotEnabled.value = offers.value.cryptobot ?? false;
    cryptoBotDays.value = offers.value['cryptobot-days'] ?? 31;
    cryptoBotBonusDays.value = offers.value['cryptobot-bonus-days'] ?? 1;
  }
  const failed = [subscription, offers].find((r) => r.status === 'rejected');
  if (failed) failure.value = loadFailure(failed.reason);
}
void load();

const status = computed(() => session.subscription);

const canPayStars = (plan: Plan) => !!telegramBot.value && !!plan['stars-price'];
const canPayCrypto = (plan: Plan) => cryptoBotEnabled.value && !!plan['price-cents'];
const hasWebPay = computed(() => plans.value.some((p) => canPayCrypto(p) || canPayStars(p)));

const formatEur = (cents: number) => `${(cents / 100).toFixed(2).replace('.', ',')} €`;
const telegramPayUrl = (plan: Plan) =>
  `https://t.me/${encodeURIComponent(telegramBot.value)}?start=buy_${encodeURIComponent(plan.code)}`;
const telegramRenewUrl = computed(() =>
  telegramBot.value ? `https://t.me/${encodeURIComponent(telegramBot.value)}?start=buy` : '',
);

async function buyCryptoBot(planCode: string): Promise<void> {
  if (openingCrypto.value) return;
  openingCrypto.value = planCode;
  try {
    const checkout = await pora.cryptoBotCheckout(planCode);
    pendingInvoiceId.value = checkout['invoice-id'];
    startWaiting('cryptobot');
    window.open(checkout.url, '_blank', 'noopener,noreferrer');
  } catch (e) {
    showError(e, 'premiumCryptoOpenFailed', () => buyCryptoBot(planCode));
  } finally {
    openingCrypto.value = null;
  }
}

async function checkPayment(): Promise<void> {
  if (checking.value) return;
  checking.value = true;
  try {
    if (pendingInvoiceId.value) {
      const updated = await pora.cryptoBotVerify(pendingInvoiceId.value);
      session.subscription = updated;
      if (updated.premium) {
        waitingKind.value = null;
        pendingInvoiceId.value = null;
      }
      return;
    }
    await session.loadSubscription();
    if (status.value?.premium) waitingKind.value = null;
  } catch {
    // Пользователь может нажать кнопку повторно.
  } finally {
    checking.value = false;
  }
}

function onReturnToTab(): void {
  if (waitingKind.value && document.visibilityState === 'visible') void checkPayment();
}
function onWindowFocus(): void {
  if (waitingKind.value) void checkPayment();
}

function startWaiting(kind: 'stars' | 'cryptobot'): void {
  if (!waitingKind.value) {
    window.addEventListener('focus', onWindowFocus);
    document.addEventListener('visibilitychange', onReturnToTab);
  }
  waitingKind.value = kind;
}

onBeforeUnmount(() => {
  window.removeEventListener('focus', onWindowFocus);
  document.removeEventListener('visibilitychange', onReturnToTab);
});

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
      <button v-if="status.provider === 'cryptobot' && !status.shared && cryptoBotEnabled" class="btn primary" type="button" :disabled="!!openingCrypto" @click="buyCryptoBot(status['plan-name']?.toLowerCase() || 'plus')">{{ t('premiumRenewCrypto', { bonus: cryptoBotBonusDays }) }}</button>
      <a v-if="status.provider === 'telegram_stars' && !status.shared && telegramRenewUrl" class="btn primary" :href="telegramRenewUrl" target="_blank" rel="noopener noreferrer" @click="startWaiting('stars')">{{ t('premiumRenewTelegram') }}</a>
    </section>
    <template v-else>
      <section v-if="waitingKind" class="card stack" role="status">
        <p>{{ t(waitingKind === 'cryptobot' ? 'premiumCryptoWaiting' : 'premiumStarsWaiting') }}</p>
        <button class="btn primary" type="button" :disabled="checking" @click="checkPayment">{{ t('premiumStarsCheck') }}</button>
      </section>
      <section v-if="cryptoBotEnabled" class="card promo-card">
        <PhSparkle :size="24" />
        <div>
          <strong>{{ t('premiumCryptoPromoTitle', { bonus: cryptoBotBonusDays }) }}</strong>
          <p class="small muted">{{ t('premiumCryptoPromoBody', { bonus: cryptoBotBonusDays, total: cryptoBotDays, days: starsDays }) }}</p>
        </div>
      </section>
      <ul v-if="plans.length" class="rows">
        <li v-for="plan in plans" :key="plan.code" class="line plan">
          <span class="grow">
            <strong>{{ plan.name }}</strong>
            <template v-if="canPayCrypto(plan)"><br />{{ t('premiumCryptoPrice', { price: formatEur(plan['price-cents']!), days: cryptoBotDays, bonus: cryptoBotBonusDays }) }}</template>
            <template v-if="canPayStars(plan)"><br /><span class="small muted">{{ t('premiumStarsPrice', { stars: plan['stars-price']!, days: starsDays }) }}</span></template>
            <template v-for="line in included(plan)" :key="line"><br /><span class="small muted">{{ line }}</span></template>
          </span>
          <div v-if="canPayCrypto(plan) || canPayStars(plan)" class="plan-actions">
            <button
              v-if="canPayCrypto(plan)"
              class="btn primary"
              type="button"
              :disabled="openingCrypto === plan.code"
              :aria-label="`${t('premiumBuyCrypto', { bonus: cryptoBotBonusDays })}: ${plan.name}`"
              @click="buyCryptoBot(plan.code)"
            >{{ t('premiumBuyCrypto', { bonus: cryptoBotBonusDays }) }}</button>
            <a
              v-if="canPayStars(plan)"
              class="btn"
              :class="{ primary: !canPayCrypto(plan) }"
              :href="telegramPayUrl(plan)"
              target="_blank"
              rel="noopener noreferrer"
              :aria-label="`${t('premiumBuyTelegram')}: ${plan.name}`"
              @click="startWaiting('stars')"
            >{{ t('premiumBuyTelegram') }}</a>
          </div>
        </li>
      </ul>
      <p class="card">{{ t(hasWebPay ? 'premiumStarsNote' : 'premiumInApp') }}</p>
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

<style scoped>
.line > svg { flex: none; }
.plan { flex-wrap: wrap; gap: 12px; }
.plan > .grow { flex: 999 1 180px; }
.plan-actions { display: flex; flex-direction: column; gap: 8px; flex: 1 0 auto; }
.promo-card { display: flex; gap: 12px; align-items: flex-start; border: 1px solid var(--accent, #e86b42); }
.promo-card > svg { flex: none; color: var(--accent, #e86b42); margin-top: 2px; }
</style>
