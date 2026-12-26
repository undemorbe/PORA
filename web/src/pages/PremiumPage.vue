<script setup lang="ts">
import { PhChatCircle, PhCookingPot, PhListChecks } from '@phosphor-icons/vue';
import { computed } from 'vue';
import { useRoute } from 'vue-router';
import { track } from '../api/events';
import { formatDate, t } from '../i18n';
import { useSession } from '../stores/session';
import ClipArt from '../ui/ClipArt.vue';
import PageHeader from '../ui/PageHeader.vue';

const SOURCES = ['settings', 'list_limit', 'ai_chat', 'ai_config'];
const session = useSession();
const route = useRoute();
const from = String(route.query.from ?? '');
track('paywall_viewed', { source: SOURCES.includes(from) ? from : 'settings' });
void session.loadSubscription().catch(() => undefined);

const status = computed(() => session.subscription);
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
  <div class="page narrow stack">
    <PageHeader up="/settings" :title="t('premiumTitle')" />
    <ClipArt clip="premium" :size="184" />
    <h2>{{ t('premiumHeadline') }}</h2>
    <ul class="rows">
      <li class="line"><PhChatCircle :size="26" /><span>{{ t('premiumFeatureAi') }}<br /><span class="small muted">{{ t('premiumFeatureAiSub') }}</span></span></li>
      <li class="line"><PhListChecks :size="26" /><span>{{ t('premiumFeatureLists') }}<template v-if="status && status['lists-limit'] !== null"><br /><span class="small muted">{{ t('premiumListsUsage', { used: status['lists-used'], limit: status['lists-limit'] }) }}</span></template></span></li>
      <li class="line"><PhCookingPot :size="26" /><span>{{ t('premiumFeatureRecipes') }}<br /><span class="small muted">{{ t('premiumFeatureRecipesSub') }}</span></span></li>
    </ul>
    <section v-if="status && (status.premium || problem)" class="card stack">
      <div>
        <h3>{{ t(problem ? 'premiumPaymentProblem' : 'premiumActive') }}</h3>
        <p class="muted">{{ problem ? t('premiumPaymentProblemSub') : until }}</p>
      </div>
      <a v-if="status.provider === 'google_play'" class="btn primary" :href="manage" target="_blank" rel="noopener noreferrer">{{ t('premiumManage') }}</a>
    </section>
    <p v-else class="card">{{ t('premiumInApp') }}</p>
    <RouterLink class="btn text" to="/privacy">{{ t('settingsPrivacy') }}</RouterLink>
  </div>
</template>

<style scoped>.line > svg { flex: none; }</style>
