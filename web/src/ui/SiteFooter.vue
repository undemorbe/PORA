<script setup lang="ts">
/** Подвал открытых страниц: документы, поддержка, язык, права и студия. */
import { PhGlobe } from '@phosphor-icons/vue';
import { useContent } from '../content';
import { LICENSE_URL, OWNER, STUDIO_URL } from '../content/contacts';
import { clearCookieConsent } from '../domain/consent';
import { locale, locales, setLocale, type Locale } from '../i18n';

const content = useContent();
const year = new Date().getFullYear();
</script>

<template>
  <footer v-if="content" class="foot">
    <div class="inside">
      <RouterLink class="logo" to="/about"><img src="/icon.png" width="56" height="56" alt="" />Pora</RouterLink>
      <nav :aria-label="content.legal.contents">
        <RouterLink to="/support">{{ content.footer.support }}</RouterLink>
        <RouterLink to="/privacy">{{ content.footer.privacy }}</RouterLink>
        <RouterLink to="/terms">{{ content.footer.terms }}</RouterLink>
        <RouterLink to="/rights">{{ content.footer.rights }}</RouterLink>
        <button type="button" class="cookie-pref" @click="clearCookieConsent">{{ content.footer.cookies }}</button>
        <a :href="LICENSE_URL" target="_blank" rel="noopener noreferrer">{{ content.legal.license }}</a>
      </nav>
      <label class="language"><PhGlobe :size="22" aria-hidden="true" /><span class="sr-only">{{ content.footer.language }}</span>
        <select :value="locale" @change="setLocale(($event.target as HTMLSelectElement).value as Locale)"><option v-for="(name, code) in locales" :key="code" :value="code">{{ name }}</option></select>
      </label>
      <p class="rights">© {{ year }} {{ OWNER }}. {{ content.footer.reserved }}</p>
      <p class="made">{{ content.footer.madeBy }} <a :href="STUDIO_URL" target="_blank" rel="noopener noreferrer">milo-studio.org</a></p>
    </div>
  </footer>
</template>

<style scoped>
.foot { background: #0c1747; color: #fff; }
.foot :focus-visible { outline-color: #ffd84a; }
.inside { display: grid; gap: 28px; max-width: 1240px; margin: 0 auto; padding: 48px 20px calc(32px + env(safe-area-inset-bottom)); }
.logo { display: flex; align-items: center; gap: 10px; justify-self: start; font-size: 1.75rem; font-weight: 700; }
nav { display: flex; flex-wrap: wrap; gap: 4px 28px; }
nav a, nav .cookie-pref { padding: 10px 0; }
.language { display: flex; align-items: center; gap: 8px; justify-self: start; }
select { min-height: 44px; padding: 6px 10px; border: 1px solid #5c6bb0; border-radius: 12px; background: #0c1747; }
.rights { color: #bfc8ee; }
a, .cookie-pref { transition: color 0.2s; }
.made a { color: #ffd84a; text-decoration: underline; text-underline-offset: 4px; }
@media (hover: hover) { nav a:hover, nav .cookie-pref:hover, .made a:hover { color: #ffe88f; } }
@media (min-width: 900px) {
  .inside { grid-template-columns: 1fr auto; align-items: center; padding: 56px 40px 40px; }
  nav { justify-self: end; }
  .language { grid-row: 2; grid-column: 2; justify-self: end; }
  .rights { grid-row: 2; grid-column: 1; }
  .made { grid-column: 1; margin-top: -20px; }
}
</style>
