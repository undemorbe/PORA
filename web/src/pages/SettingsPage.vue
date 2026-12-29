<script setup lang="ts">
import { PhBell, PhCaretRight, PhChatCircle, PhCrown, PhGlobe, PhInfo, PhKey, PhLifebuoy, PhLock, PhMoon, PhQuestion, PhSignOut, PhTrash, PhUsers, PhWarning } from '@phosphor-icons/vue';
import { ref } from 'vue';
import { personName } from '../domain/shopping';
import { locale, locales, setLocale, t, type Locale } from '../i18n';
import { useFriends } from '../stores/friends';
import { useNotices } from '../stores/notices';
import { usePrefs } from '../stores/prefs';
import { useSession } from '../stores/session';
import { ask, showError, showToast } from '../ui/feedback';
import PersonAvatar from '../ui/PersonAvatar.vue';
import SupportSheet from '../ui/SupportSheet.vue';

const session = useSession();
const friends = useFriends();
const notices = useNotices();
const prefs = usePrefs();
const writing = ref(false);
const deleting = ref(false);
const version = __APP_VERSION__;
void friends.load();
void session.loadMe().catch(() => undefined);
void session.loadSubscription().catch(() => undefined);

const applyLocale = (code: Locale): Promise<void> => setLocale(code).catch((e) => showError(e, undefined, () => applyLocale(code)));
const changeLocale = (event: Event) => applyLocale((event.target as HTMLSelectElement).value as Locale);

async function logout(): Promise<void> {
  if ((await ask({ title: `${t('settingsLogout')}?`, action: t('settingsLogout') })).ok) await session.logout();
}

async function deleteAccount(): Promise<void> {
  if (!(await ask({ title: t('deleteAccountTitle'), body: t('deleteAccountBody'), action: t('socialContinue') })).ok) return;
  if (!(await ask({ title: t('deleteAccountConfirmTitle'), body: t('deleteAccountConfirmBody'), action: t('settingsDeleteAccount') })).ok) return;
  deleting.value = true;
  try {
    await session.deleteAccount();
    showToast(t('deleteAccountScheduled'), 'success');
  } catch (e) {
    showError(e, 'deleteAccountFailed');
  } finally {
    deleting.value = false;
  }
}
</script>

<template>
  <div class="page narrow stack">
    <h1>{{ t('navProfile') }}</h1>
    <RouterLink class="rows" to="/settings/profile">
      <span class="line">
        <PersonAvatar :person="session.me" :size="56" />
        <span class="grow ellipsis">{{ session.me ? personName(session.me) : '' }}<br /><span class="small muted">{{ session.me?.phone || session.me?.email }}</span></span>
        <PhCaretRight :size="18" />
      </span>
    </RouterLink>
    <div class="rows">
      <RouterLink class="line" to="/friends"><PhUsers :size="24" /><span class="grow">{{ t('friendsTitle') }}</span><span v-if="friends.waiting">{{ friends.waiting }}</span><PhCaretRight :size="18" /></RouterLink>
      <RouterLink class="line" :to="{ name: 'PremiumRoute', query: { from: 'settings' } }">
        <PhCrown :size="24" />
        <span class="grow">{{ t('premiumTitle') }}<br /><span class="small muted">{{ session.subscription ? t(session.subscription.premium ? 'premiumActive' : 'premiumSettingsSubtitle') : '\u00a0' }}</span></span>
        <PhCaretRight :size="18" />
      </RouterLink>
      <RouterLink class="line" to="/settings/password"><PhKey :size="24" /><span class="grow">{{ t('passwordSignInTitle') }}</span><PhCaretRight :size="18" /></RouterLink>
    </div>
    <div class="rows">
      <label class="line"><PhMoon :size="24" /><span class="grow">{{ t('appearance') }}</span>
        <select v-model="prefs.theme"><option value="system">{{ t('themeSystem') }}</option><option value="light">{{ t('themeLight') }}</option><option value="dark">{{ t('themeDark') }}</option></select>
      </label>
      <label class="line"><PhGlobe :size="24" /><span class="grow">{{ t('language') }}</span>
        <select :value="locale" @change="changeLocale"><option v-for="(name, code) in locales" :key="code" :value="code">{{ name }}</option></select>
      </label>
      <RouterLink class="line" to="/notifications"><PhBell :size="24" /><span class="grow">{{ t('settingsNotifications') }}</span><span v-if="notices.unread">{{ notices.unread }}</span><PhCaretRight :size="18" /></RouterLink>
      <label class="line"><PhWarning :size="24" /><span class="grow">{{ t('askBeforeDelete') }}</span><input v-model="prefs.confirmDelete" class="switch" type="checkbox" role="switch" /></label>
      <RouterLink class="line" to="/settings/assistant"><PhChatCircle :size="24" /><span class="grow">{{ t('advancedSettings') }}</span><PhCaretRight :size="18" /></RouterLink>
    </div>
    <div class="rows">
      <RouterLink class="line" to="/settings/help"><PhQuestion :size="24" /><span class="grow">{{ t('helpTitle') }}</span><PhCaretRight :size="18" /></RouterLink>
      <button class="line" type="button" @click="writing = true"><PhLifebuoy :size="24" />{{ t('supportMessage') }}</button>
      <RouterLink class="line" to="/privacy"><PhLock :size="24" /><span class="grow">{{ t('settingsPrivacy') }}</span><PhCaretRight :size="18" /></RouterLink>
      <RouterLink class="line" to="/about"><PhInfo :size="24" /><span class="grow">{{ t('settingsAboutPora') }}</span><span class="small muted">{{ version }}</span><PhCaretRight :size="18" /></RouterLink>
    </div>
    <div class="rows">
      <button class="line" type="button" @click="logout"><PhSignOut :size="24" />{{ t('settingsLogout') }}</button>
      <button class="line danger" type="button" :disabled="deleting" @click="deleteAccount"><PhTrash :size="24" />{{ t('settingsDeleteAccount') }}</button>
    </div>
  </div>
  <SupportSheet v-if="writing" @close="writing = false" />
</template>

<style scoped>
h1 { margin-bottom: 4px; }
.line > svg { flex: none; }
select { min-height: 40px; max-width: 50%; padding: 4px 8px; border: 1px solid var(--border); border-radius: 10px; background: var(--bg); }
</style>
