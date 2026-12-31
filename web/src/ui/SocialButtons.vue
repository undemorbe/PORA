<script setup lang="ts">
/** Вход через Telegram, Google и Apple. Выключенные на сервере способы не показываются; пока ответа нет (null), место занято. */
import { PhAppleLogo, PhGoogleLogo, PhTelegramLogo } from '@phosphor-icons/vue';
import { ref, type Component } from 'vue';
import { useRoute, useRouter } from 'vue-router';
import type { SocialProvider } from '../api/types';
import { beginSocial, browser, providerNames, socialError } from '../domain/socialAuth';
import { t } from '../i18n';
import { nextPath } from '../router';
import ErrorBlock from './ErrorBlock.vue';
import type { Failure } from './failure';
import SoftFold from './SoftFold.vue';

defineProps<{ providers: SocialProvider[] | null }>();

const icons: Record<SocialProvider, Component> = { telegram: PhTelegramLogo, google: PhGoogleLogo, apple: PhAppleLogo };
const route = useRoute();
const router = useRouter();
const busy = ref(false);
const error = ref<Failure | null>(null);

const label = (provider: SocialProvider): string => t('socialSignInWith', { provider: providerNames[provider] });

async function signIn(provider: SocialProvider): Promise<void> {
  if (busy.value) return;
  busy.value = true;
  error.value = null;
  try {
    const attempt = await beginSocial({ provider, purpose: 'sign-in', next: nextPath(route) });
    // Telegram открывается отдельно, а здесь остаётся поле для кода.
    if (provider === 'telegram') await router.push({ name: 'SocialAuthRoute' });
    else browser.leave(attempt.url);
  } catch (e) {
    error.value = socialError(e);
  } finally {
    busy.value = false;
  }
}
</script>

<template>
  <SoftFold :open="!providers || providers.length > 0">
    <div v-if="!providers" class="stack waiting" aria-hidden="true">
      <p class="small center">{{ t('socialDivider') }}</p>
      <div class="icons"><span class="icon-btn" /></div>
    </div>
    <div v-else class="stack folds ready">
      <p class="small muted center">{{ t('socialDivider') }}</p>
      <div class="icons">
        <button
          v-for="provider in providers" :key="provider" class="icon-btn" type="button" :disabled="busy" :data-provider="provider"
          :aria-label="label(provider)" :title="label(provider)" @click="signIn(provider)"
        ><component :is="icons[provider]" :size="28" weight="fill" /></button>
      </div>
      <ErrorBlock :failure="error" />
    </div>
  </SoftFold>
</template>

<style scoped>
.icons { display: flex; justify-content: center; gap: 16px; }
.icon-btn { width: 56px; height: 56px; border: 1px solid var(--border); }
.waiting { visibility: hidden; }
.ready { animation: fade-in 0.35s ease-out; }
</style>
