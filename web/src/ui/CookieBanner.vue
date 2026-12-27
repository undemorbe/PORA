<script setup lang="ts">
import { useRoute } from 'vue-router';
import { initMetrika, trackMetrikaHit } from '../analytics/metrika';
import { useContent } from '../content';
import { cookieConsent, setCookieConsent } from '../domain/consent';

const content = useContent();
const route = useRoute();

function accept(): void {
  setCookieConsent('accepted');
  if (initMetrika()) {
    trackMetrikaHit(route.fullPath, { title: document.title, referer: document.referrer });
  }
}

function necessaryOnly(): void {
  setCookieConsent('necessary');
}
</script>

<template>
  <aside
    v-if="cookieConsent === null && content"
    class="cookie-banner"
    :class="{ lifted: !route.meta.bare && route.name }"
    role="region"
    :aria-label="content.cookies.title"
  >
    <p class="cookie-text">
      {{ content.cookies.text }}
      <RouterLink class="cookie-link" to="/privacy">{{ content.cookies.policy }}</RouterLink>.
    </p>
    <div class="cookie-actions">
      <button type="button" class="btn cookie-btn" @click="necessaryOnly">{{ content.cookies.necessary }}</button>
      <button type="button" class="btn primary cookie-btn" @click="accept">{{ content.cookies.accept }}</button>
    </div>
  </aside>
</template>

<style scoped>
.cookie-banner {
  position: fixed;
  z-index: 40;
  left: 16px;
  right: 16px;
  bottom: calc(16px + env(safe-area-inset-bottom));
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  justify-content: space-between;
  gap: 12px 20px;
  max-width: 760px;
  margin: 0 auto;
  padding: 16px 20px;
  border: 1px solid var(--border);
  border-radius: 20px;
  background: var(--bg);
  color: var(--ink);
  box-shadow: 0 12px 32px rgb(0 0 0 / 0.14);
}
.cookie-banner.lifted { bottom: calc(84px + env(safe-area-inset-bottom)); }
.cookie-text { flex: 1 1 280px; font-size: 0.9375rem; line-height: 1.45; color: var(--muted); }
.cookie-link { color: var(--ink); text-decoration: underline; text-underline-offset: 3px; }
.cookie-actions { display: flex; flex-wrap: wrap; gap: 8px; }
.cookie-btn { min-height: 44px; padding: 8px 16px; border-radius: 12px; font-size: 0.9375rem; }
@media (min-width: 900px) {
  .cookie-banner.lifted { bottom: 20px; }
}
</style>
