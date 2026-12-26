<script setup lang="ts">
/** Шапка страниц, открытых всем: логотип и вход. */
import { useContent } from '../content';
import { useSession } from '../stores/session';

defineProps<{ over?: boolean }>();
const content = useContent();
const session = useSession();
</script>

<template>
  <header class="site" :class="{ over }">
    <RouterLink class="logo" to="/about"><img src="/icon.png" width="44" height="44" alt="" />Pora</RouterLink>
    <RouterLink v-if="content" class="btn enter" :to="session.signedIn ? '/' : '/login'">{{ session.signedIn ? content.landing.open : content.landing.signIn }}</RouterLink>
  </header>
</template>

<style scoped>
.site { display: flex; align-items: center; justify-content: space-between; gap: 16px; width: 100%; max-width: 1240px; margin: 0 auto; padding: 16px 20px; }
.logo { display: flex; align-items: center; gap: 8px; font-size: 1.5rem; font-weight: 700; }
.logo img { transition: transform 0.45s var(--ease-spring); }
.enter { min-height: 44px; padding: 8px 18px; border-radius: 14px; font-size: 1rem; }
.over { position: absolute; z-index: 3; inset: 0 0 auto; color: #fff; }
.over .enter { background: #fff; color: #191919; }
@media (hover: hover) {
  .logo:hover img { transform: rotate(-8deg) scale(1.08); }
  .over .enter:hover { background: #fff3c4 !important; }
}
@media (min-width: 900px) { .site { padding: 20px 40px; } }
</style>
