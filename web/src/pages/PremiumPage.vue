<script setup lang="ts">
import { PhCalendarDots, PhCalendarX, PhChartBar, PhChatCircle, PhCheck, PhCookingPot, PhListChecks, PhSparkle, PhUser, PhUserCircle } from '@phosphor-icons/vue';
import { computed, onBeforeUnmount, ref } from 'vue';
import { useRoute } from 'vue-router';
import { track } from '../api/events';
import { pora } from '../api/pora';
import type { Plan, PremiumFeature } from '../api/types';
import { formatDate, locale, t } from '../i18n';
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
const planCryptoDays = (plan: Plan) => plan['cryptobot-days'] ?? cryptoBotDays.value;
const planCryptoBonus = (plan: Plan) => plan['cryptobot-bonus-days'] ?? cryptoBotBonusDays.value;

function daysUnit(n: number): string {
  switch (locale.value) {
    case 'ru': {
      const m100 = n % 100;
      if (m100 >= 11 && m100 <= 14) return 'дней';
      const m10 = n % 10;
      if (m10 === 1) return 'день';
      if (m10 >= 2 && m10 <= 4) return 'дня';
      return 'дней';
    }
    case 'de':
      return n === 1 ? 'Tag' : 'Tage';
    case 'fr':
      return n === 1 ? 'jour' : 'jours';
    case 'zh':
      return '天';
    default:
      return n === 1 ? 'day' : 'days';
  }
}

const activeRenewBonus = computed(() => {
  const code = status.value?.['plan-name']?.toLowerCase();
  const match = plans.value.find((p) => p.code === code);
  return match ? planCryptoBonus(match) : cryptoBotBonusDays.value;
});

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
const included = (plan: Plan) => {
  if ((plan.members ?? 1) > 1 || plan.code === 'family') {
    return [
      t('premiumPerkAllPlus'),
      t('premiumPerkFamilySeats', { count: plan.members ?? 6 }),
      t('premiumPerkMaxAi'),
    ];
  }
  if (plan['week-menu'] || plan.insights || plan.code === 'plus') {
    return [
      t('premiumPerkAllSolo'),
      t('premiumPerkWeekMenu'),
      t('premiumPerkInsights'),
    ];
  }
  return [
    t('premiumPerkUnlimited'),
    t('premiumPerkAiRecipes'),
    t('premiumPerkOnePerson'),
  ];
};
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
  <div class="page premium-page stack folds">
    <PageHeader up="/settings" :title="t('premiumTitle')" />

    <section class="hero">
      <ClipArt clip="premium" :size="156" />
      <div class="stack hero-copy">
        <h2>{{ t('premiumHeadline') }}</h2>
        <section v-if="cryptoBotEnabled && !(status && (status.premium || problem))" class="card promo-card">
          <PhSparkle :size="24" />
          <div>
            <strong>{{ t('premiumCryptoPromoTitle', { bonus: cryptoBotBonusDays }) }}</strong>
            <p class="small muted">{{ t('premiumCryptoPromoBody', { bonus: cryptoBotBonusDays, total: cryptoBotDays, days: starsDays }) }}</p>
          </div>
        </section>
      </div>
    </section>

    <ErrorBlock :failure="failure" :retry="load" />

    <section v-if="status && (status.premium || problem)" class="card status-card">
      <div class="stack">
        <div>
          <h3>{{ problem ? t('premiumPaymentProblem') : status['plan-name'] ? t('premiumActivePlan', { plan: status['plan-name'] }) : t('premiumActive') }}</h3>
          <p class="muted">{{ problem ? t('premiumPaymentProblemSub') : status.shared ? t('premiumShared') : until }}</p>
        </div>
        <p v-if="missing">{{ t('premiumNotInPlan', { feature: featureName(missing) }) }}<template v-if="onlyIn(missing)"><br /><span class="small muted">{{ onlyIn(missing) }}</span></template></p>
        <p v-if="status['ai-budget-left'] !== undefined">{{ t('premiumAiLeft', { percent: status['ai-budget-left'] }) }}<br /><span class="small muted">{{ t('premiumAiLeftSub') }}</span></p>
      </div>
      <div class="status-actions">
        <a v-if="status.provider === 'google_play' && !status.shared" class="btn primary" :href="manage" target="_blank" rel="noopener noreferrer">{{ t('premiumManage') }}</a>
        <button v-if="status.provider === 'cryptobot' && !status.shared && cryptoBotEnabled" class="btn primary" type="button" :disabled="!!openingCrypto" @click="buyCryptoBot(status['plan-name']?.toLowerCase() || 'plus')">{{ t('premiumRenewCrypto', { bonus: activeRenewBonus, unit: daysUnit(activeRenewBonus) }) }}</button>
        <a v-if="status.provider === 'telegram_stars' && !status.shared && telegramRenewUrl" class="btn primary" :href="telegramRenewUrl" target="_blank" rel="noopener noreferrer" @click="startWaiting('stars')">{{ t('premiumRenewTelegram') }}</a>
      </div>
    </section>

    <template v-else>
      <section v-if="waitingKind" class="card waiting-card" role="status">
        <p>{{ t(waitingKind === 'cryptobot' ? 'premiumCryptoWaiting' : 'premiumStarsWaiting') }}</p>
        <button class="btn primary" type="button" :disabled="checking" @click="checkPayment">{{ t('premiumStarsCheck') }}</button>
      </section>

      <ul v-if="plans.length" class="plans-grid">
        <li
          v-for="plan in plans"
          :key="plan.code"
          class="card plan-card"
          :class="{ featured: plan.code === 'plus' }"
        >
          <div class="plan-body">
            <h3 class="plan-name">{{ plan.name }}</h3>
            <div class="plan-prices">
              <div v-if="canPayCrypto(plan)" class="plan-price-row">
                <span class="plan-price-amount">{{ formatEur(plan['price-cents']!) }}</span>
                <span class="plan-badge">{{ t('premiumCryptoBadge', { days: planCryptoDays(plan), bonus: planCryptoBonus(plan) }) }}</span>
              </div>
              <p v-if="canPayStars(plan)" class="small muted">
                {{ t(canPayCrypto(plan) ? 'premiumStarsPrice' : 'premiumStarsPriceOnly', { stars: plan['stars-price']!, days: starsDays }) }}
              </p>
            </div>
            <ul class="plan-perks">
              <li v-for="line in included(plan)" :key="line" class="plan-perk small">
                <PhCheck :size="16" weight="bold" />
                <span>{{ line }}</span>
              </li>
            </ul>
          </div>
          <div v-if="canPayCrypto(plan) || canPayStars(plan)" class="plan-actions">
            <button
              v-if="canPayCrypto(plan)"
              class="btn primary block"
              type="button"
              :disabled="openingCrypto === plan.code"
              :aria-label="`${t('premiumBuyCrypto', { bonus: planCryptoBonus(plan), unit: daysUnit(planCryptoBonus(plan)) })}: ${plan.name}`"
              @click="buyCryptoBot(plan.code)"
            >{{ t('premiumBuyCrypto', { bonus: planCryptoBonus(plan), unit: daysUnit(planCryptoBonus(plan)) }) }}</button>
            <a
              v-if="canPayStars(plan)"
              class="btn block"
              :class="{ primary: !canPayCrypto(plan), secondary: canPayCrypto(plan) }"
              :href="telegramPayUrl(plan)"
              target="_blank"
              rel="noopener noreferrer"
              :aria-label="`${t('premiumBuyTelegram')}: ${plan.name}`"
              @click="startWaiting('stars')"
            >{{ t('premiumBuyTelegram') }}</a>
          </div>
        </li>
      </ul>

      <div class="notes-row">
        <p class="card">{{ t(hasWebPay ? 'premiumStarsNote' : 'premiumInApp') }}</p>
        <p class="small muted">{{ t('premiumFreeKept') }}</p>
      </div>
    </template>

    <ul class="features-grid">
      <li class="card feature-card"><PhChatCircle :size="26" /><span><strong>{{ t('premiumFeatureAi') }}</strong><br /><span class="small muted">{{ t('premiumFeatureAiSub') }}</span></span></li>
      <li class="card feature-card"><PhListChecks :size="26" /><span><strong>{{ t('premiumFeatureLists') }}</strong><template v-if="status && status['lists-limit'] !== null"><br /><span class="small muted">{{ t('premiumListsUsage', { used: status['lists-used'], limit: status['lists-limit'] }) }}</span></template></span></li>
      <li class="card feature-card"><PhCookingPot :size="26" /><span><strong>{{ t('premiumFeatureRecipes') }}</strong><br /><span class="small muted">{{ t('premiumFeatureRecipesSub') }}</span></span></li>
      <li class="card feature-card"><PhCalendarDots :size="26" /><span><strong>{{ t('premiumFeatureWeekMenu') }}</strong><br /><span class="small muted">{{ t('premiumFeatureWeekMenuSub') }}<template v-if="onlyIn('week-menu')"><br />{{ onlyIn('week-menu') }}</template></span></span></li>
      <li class="card feature-card"><PhChartBar :size="26" /><span><strong>{{ t('insightsTitle') }}</strong><br /><span class="small muted">{{ t('insightsEntrySubtitle') }}<template v-if="onlyIn('insights')"><br />{{ onlyIn('insights') }}</template></span></span></li>
    </ul>

    <h2>{{ t('premiumHowTitle') }}</h2>
    <ul class="how-grid">
      <li class="card feature-card"><PhUserCircle :size="26" /><span><strong>{{ t('premiumHowAccount') }}</strong><br /><span class="small muted">{{ t('premiumHowAccountSub') }}</span></span></li>
      <li class="card feature-card"><PhUser :size="26" /><span><strong>{{ t('premiumHowPersonal') }}</strong><br /><span class="small muted">{{ t('premiumHowPersonalSub') }}</span></span></li>
      <li class="card feature-card"><PhCalendarX :size="26" /><span><strong>{{ t('premiumHowCancel') }}</strong><br /><span class="small muted">{{ t('premiumHowCancelSub') }}</span></span></li>
    </ul>

    <div class="footer-link">
      <RouterLink class="btn text" to="/privacy">{{ t('settingsPrivacy') }}</RouterLink>
    </div>
  </div>
</template>

<style scoped>
.premium-page { max-width: 1120px; gap: 24px; }

.hero { display: grid; gap: 20px; align-items: center; }
.hero-copy { gap: 14px; }
@media (min-width: 720px) {
  .hero { grid-template-columns: auto 1fr; gap: 28px; }
}

.promo-card {
  display: flex;
  gap: 12px;
  align-items: flex-start;
  background: var(--primary-tint);
  border: 1px solid color-mix(in srgb, var(--primary) 35%, transparent);
}
.promo-card > svg { flex: none; color: var(--primary); margin-top: 2px; }

.status-card,
.waiting-card {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  justify-content: space-between;
  gap: 16px;
}
.status-actions { display: flex; flex-wrap: wrap; gap: 10px; }

.plans-grid {
  display: grid;
  grid-template-columns: 1fr;
  gap: 16px;
}
@media (min-width: 820px) {
  .plans-grid { grid-template-columns: repeat(3, minmax(0, 1fr)); }
}

.plan-card {
  display: flex;
  flex-direction: column;
  justify-content: space-between;
  gap: 20px;
  padding: 22px;
  border: 1.5px solid var(--border);
}
.plan-card.featured {
  border-color: var(--primary);
  box-shadow: 0 8px 24px color-mix(in srgb, var(--primary) 12%, transparent);
}
.plan-body { display: grid; gap: 12px; }
.plan-name { font-size: 1.35rem; font-weight: 700; }
.plan-prices { display: grid; gap: 6px; }
.plan-price-row { display: flex; flex-wrap: wrap; align-items: center; gap: 8px; }
.plan-price-amount { font-size: 1.5rem; font-weight: 700; line-height: 1.1; }
.plan-badge {
  display: inline-flex;
  align-items: center;
  padding: 3px 9px;
  border-radius: 999px;
  font-size: 0.78rem;
  font-weight: 600;
  background: var(--primary-tint);
  color: var(--primary-dark);
}
.plan-perks { display: grid; gap: 8px; padding-top: 10px; border-top: 1px solid var(--divider); }
.plan-perk { display: flex; align-items: flex-start; gap: 8px; color: var(--ink); }
.plan-perk > svg { flex: none; color: var(--primary); margin-top: 2px; }

.plan-actions { display: grid; gap: 8px; }
.plan-actions .btn.secondary { background: var(--bg); border: 1px solid var(--border); }

.notes-row { display: grid; gap: 10px; }

.features-grid {
  display: grid;
  grid-template-columns: 1fr;
  gap: 14px;
}
@media (min-width: 720px) {
  .features-grid { grid-template-columns: repeat(2, minmax(0, 1fr)); }
}

.how-grid {
  display: grid;
  grid-template-columns: 1fr;
  gap: 14px;
}
@media (min-width: 820px) {
  .how-grid { grid-template-columns: repeat(3, minmax(0, 1fr)); }
}

.feature-card {
  display: flex;
  align-items: flex-start;
  gap: 14px;
}
.feature-card > svg { flex: none; color: var(--primary); margin-top: 2px; }

.footer-link { display: flex; justify-content: flex-start; }
</style>
