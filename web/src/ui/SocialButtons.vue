<script setup lang="ts">
/** Вход через Telegram, Google и Apple. Выключенные на сервере способы не показываются. */
import { PhAppleLogo, PhGoogleLogo, PhTelegramLogo } from '@phosphor-icons/vue';
import { ref, type Component } from 'vue';
import { useRoute, useRouter } from 'vue-router';
import type { SocialProvider } from '../api/types';
import { beginSocial, browser, providerNames, socialError } from '../domain/socialAuth';
import { t } from '../i18n';
import { nextPath } from '../router';

defineProps<{ providers: SocialProvider[] }>();

const icons: Record<SocialProvider, Component> = { telegram: PhTelegramLogo, google: PhGoogleLogo, apple: PhAppleLogo };
const route = useRoute();
const router = useRouter();
const busy = ref(false);
const error = ref('');

const label = (provider: SocialProvider): string => t('socialSignInWith', { provider: providerNames[provider] });

async function signIn(provider: SocialProvider): Promise<void> {
  if (busy.value) return;
  busy.value = true;
  error.value = '';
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
  <div v-if="providers.length" class="stack">
    <p class="small muted center">{{ t('socialDivider') }}</p>
    <div class="icons">
      <button
        v-for="provider in providers" :key="provider" class="icon-btn" type="button" :disabled="busy" :data-provider="provider"
        :aria-label="label(provider)" :title="label(provider)" @click="signIn(provider)"
      ><component :is="icons[provider]" :size="28" weight="fill" /></button>
    </div>
    <p v-if="error" class="danger center" role="alert">{{ error }}</p>
  </div>
</template>

<style scoped>
.icons { display: flex; justify-content: center; gap: 16px; }
.icon-btn { width: 56px; height: 56px; border: 1px solid var(--border); }
</style>
