<script setup lang="ts">
import { PhClock, PhSquaresFour, PhUser } from '@phosphor-icons/vue';
import { defineAsyncComponent, onBeforeUnmount, onMounted, watch } from 'vue';
import { useRoute, useRouter } from 'vue-router';
import { isNotice, onSocketMessage } from './api/socket';
import { isWinter } from './domain/season';
import { t } from './i18n';
import { useFriends } from './stores/friends';
import { useGroups } from './stores/groups';
import { useNotices } from './stores/notices';
import { usePrefs } from './stores/prefs';
import { useSession } from './stores/session';
import { useUsage } from './stores/usage';
import CookieBanner from './ui/CookieBanner.vue';
import FeedbackLayer from './ui/FeedbackLayer.vue';
import { showToast } from './ui/feedback';

/** Убранство не грузим, пока не зима. */
const WinterDecor = defineAsyncComponent(() => import('./ui/WinterDecor.vue'));
const winter = isWinter();

usePrefs();
const session = useSession();
const usage = useUsage();
const groups = useGroups();
const friends = useFriends();
const notices = useNotices();
const route = useRoute();
const router = useRouter();

const tabs = [
  { to: '/', label: 'navList', icon: PhSquaresFour, match: /^\/($|lists|join)/ },
  { to: '/pora', label: 'navPora', icon: PhClock, match: /^\/(pora|insights)/ },
  { to: '/settings', label: 'navProfile', icon: PhUser, match: /^\/(settings|premium|friends)/ },
] as const;

if (session.signedIn) session.start();
watch(() => session.signedIn, (signedIn) => {
  if (!signedIn) void router.replace({ name: 'AuthRoute' });
});

const onVisibility = () => {
  if (session.signedIn) usage.visible(!document.hidden);
};
/** Из аккаунта вышли или вошли в другой вкладке. */
const onStorage = (e: StorageEvent) => {
  if (e.key === 'pora-refresh' && (e.newValue === null) === session.signedIn) location.reload();
};
const offSocket = onSocketMessage((message) => {
  if (isNotice(message)) {
    showToast([notices.add(message).title, message.body].filter(Boolean).join('\n'));
    if (message.data?.screen === 'friends') void friends.load();
  } else if (route.name === 'GroupsRoute') void groups.load();
});
onMounted(() => {
  document.addEventListener('visibilitychange', onVisibility);
  window.addEventListener('storage', onStorage);
});
onBeforeUnmount(() => {
  offSocket();
  document.removeEventListener('visibilitychange', onVisibility);
  window.removeEventListener('storage', onStorage);
});
</script>

<template>
  <div class="app" :class="{ bare: route.meta.bare, winter: winter && !route.meta.bare }">
    <WinterDecor v-if="winter && !route.meta.bare && route.name" />
    <nav v-if="!route.meta.bare && route.name" :aria-label="t('mainMenu')">
      <RouterLink v-for="tab in tabs" :key="tab.to" :to="tab.to" :class="{ active: tab.match.test(route.path) }" :aria-current="tab.match.test(route.path) ? 'page' : undefined">
        <component :is="tab.icon" :size="26" :weight="tab.match.test(route.path) ? 'fill' : 'regular'" aria-hidden="true" />
        {{ t(tab.label) }}
      </RouterLink>
    </nav>
    <main><RouterView :key="route.path" /></main>
  </div>
  <CookieBanner />
  <FeedbackLayer />
</template>

<style scoped>
.app { min-height: 100dvh; padding-bottom: calc(72px + env(safe-area-inset-bottom)); }
.app.bare { padding: 0; }
/* Место под гирлянду. */
.app.winter { position: relative; isolation: isolate; }
.app.winter :deep(.page) { padding-top: 56px; }
nav { position: fixed; z-index: 20; inset: auto 0 0; display: flex; padding-bottom: env(safe-area-inset-bottom); border-top: 1px solid var(--divider); background: var(--bg); }
nav { animation: nav-in 0.5s var(--ease-out); }
@keyframes nav-in { from { opacity: 0; transform: translateY(100%); } }
@keyframes nav-in-side { from { opacity: 0; transform: translateX(-24px); } }
nav a svg { transition: transform 0.4s var(--ease-spring); }
nav a:active svg { transform: scale(0.86); transition-duration: 0.12s; }
nav a { flex: 1; display: grid; justify-items: center; align-content: center; gap: 2px; height: 72px; font-size: 0.8125rem; color: var(--muted); -webkit-tap-highlight-color: transparent; }
nav a.active { color: var(--ink); font-weight: 500; }
@media (min-width: 900px) {
  .app:not(.bare) { display: grid; grid-template-columns: 220px minmax(0, 1fr); padding: 0; }
  .app.winter :deep(.page) { padding-top: 84px; }
  nav { position: sticky; top: 0; align-self: start; flex-direction: column; gap: 4px; height: 100dvh; padding: 24px 16px; border: 0; border-right: 1px solid var(--divider); animation-name: nav-in-side; }
  nav a { flex: none; grid-auto-flow: column; justify-content: start; align-items: center; gap: 14px; height: 52px; padding: 0 14px; border-radius: 14px; font-size: 1rem; }
  nav a.active { background: var(--surface); }
}
</style>
