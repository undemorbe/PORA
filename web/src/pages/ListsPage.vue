<script setup lang="ts">
import { PhBell, PhPlus, PhUser, PhUsers } from '@phosphor-icons/vue';
import { computed, ref } from 'vue';
import { useRouter } from 'vue-router';
import type { ItemPreview } from '../api/types';
import party from '../assets/art/party.webp';
import { matchProduct } from '../domain/core';
import { isWinter } from '../domain/season';
import { t, type MessageKey } from '../i18n';
import { useFriends } from '../stores/friends';
import { canDelete, canLeave, useGroups, type Group } from '../stores/groups';
import { useNotices } from '../stores/notices';
import { useSession } from '../stores/session';
import { ask, showError } from '../ui/feedback';
import ErrorBlock from '../ui/ErrorBlock.vue';
import { loadFailure } from '../ui/failure';
import HintTour from '../ui/HintTour.vue';
import InviteSheet from '../ui/InviteSheet.vue';
import MenuButton from '../ui/MenuButton.vue';
import NewListSheet from '../ui/NewListSheet.vue';
import ProductArt from '../ui/ProductArt.vue';

const winter = isWinter();
const store = useGroups();
const friends = useFriends();
const session = useSession();
const notices = useNotices();
const router = useRouter();
const creating = ref(false);
const inviting = ref<Group | null>(null);
const error = computed(() => (store.failed && !store.loaded ? loadFailure(store.problem, 'loadFailed') : null));
void store.load();
// Нужен только для отметки на кнопке: сбой здесь ничему не мешает.
void friends.load();

const left = (group: Group): ItemPreview[] => group.items.filter((i) => !i.checked);

function status(group: Group): string {
  if (!group.items.length) return t('listEmpty');
  const count = left(group).length;
  return count ? t('itemsLeft', { count }) : t('allBought');
}

function menu(group: Group) {
  const id = session.me?.id;
  return [
    ...(group.familyId ? [{ label: t('settingsInvitePill'), run: () => (inviting.value = group) }] : []),
    ...(canLeave(group, id) ? [{ label: t('leaveList'), danger: true, run: () => leave(group) }] : []),
    ...(canDelete(group, id) ? [{ label: t('deleteList'), danger: true, run: () => remove(group) }] : []),
  ];
}

/** Повтор не переспрашивает: человек уже подтвердил. */
const attempt = (action: () => Promise<unknown>, title: MessageKey): Promise<unknown> =>
  action().catch((e) => showError(e, title, () => attempt(action, title)));

async function remove(group: Group): Promise<void> {
  if (!(await ask({ title: group.familyId ? t('groupDeletionTitle') : `${t('deleteList')}?`, body: group.name, action: t('delete') })).ok) return;
  await attempt(() => store.remove(group), 'groupDeleteFailed');
}

async function leave(group: Group): Promise<void> {
  if (!(await ask({ title: t('groupLeaveTitle'), body: group.name, action: t('leaveList') })).ok) return;
  await attempt(() => store.leave(group), 'groupLeaveFailed');
}
</script>

<template>
  <div class="page">
    <header class="row head">
      <h1 class="grow">{{ t('homeTitle') }}</h1>
      <RouterLink class="icon-btn bell" to="/friends" :aria-label="friends.waiting ? `${t('friendsTitle')}: ${friends.waiting}` : t('friendsTitle')">
        <PhUsers :size="26" /><span v-if="friends.waiting" class="dot" />
      </RouterLink>
      <RouterLink class="icon-btn bell" data-hint="home-bell" to="/notifications" :aria-label="t('notificationsTitle')">
        <PhBell :size="26" /><span v-if="notices.unread" class="dot" />
      </RouterLink>
    </header>

    <ErrorBlock v-if="error" page :failure="error" :retry="store.load" />
    <div v-else-if="!store.loaded" class="spinner" role="status" :aria-label="t('splashLoadingSlow')" />
    <ul v-else class="grid">
      <li v-for="(group, i) in store.groups" :key="group.id" :data-hint="i ? undefined : 'home-list'" :style="{ '--i': Math.min(i, 12) }">
        <RouterLink class="link" :to="{ name: 'ListRoute', params: { id: group.id } }">
          <span class="tile" :class="{ empty: !left(group).length, many: left(group).length > 1 }" :style="{ '--tile': matchProduct(left(group)[0]?.name ?? '').tint }">
            <ProductArt v-for="item in left(group).slice(0, 4)" :key="item.id" :name="item.name" />
            <ProductArt v-if="!left(group).length" art="bag" />
          </span>
          <span class="name"><PhUser v-if="!group.familyId" :size="16" weight="fill" aria-hidden="true" /><span class="ellipsis">{{ group.name }}</span></span>
          <span class="small muted">{{ status(group) }}</span>
        </RouterLink>
        <MenuButton class="more" :label="`${t('more')}: ${group.name}`" :items="menu(group)" />
      </li>
      <li data-hint="home-new" :style="{ '--i': Math.min(store.groups.length, 12) }">
        <button class="link" type="button" @click="creating = true">
          <span class="tile empty"><PhPlus class="plus" :size="40" /></span>
          <span class="name">{{ t('newList') }}</span>
        </button>
      </li>
    </ul>
    <RouterLink v-if="store.loaded" class="btn text code" to="/join">{{ t('haveInviteCode') }}</RouterLink>
    <img v-if="winter && store.loaded" class="party" :src="party" width="1200" height="1200" alt="" loading="lazy" decoding="async" />
  </div>

  <HintTour v-if="store.loaded && !store.failed" :tours="['home']" />
  <NewListSheet v-if="creating" @close="creating = false" @created="(id) => router.push({ name: 'ListRoute', params: { id } })" />
  <InviteSheet v-if="inviting" :family="inviting.familyId!" @close="inviting = null" />
</template>

<style scoped>
.head { gap: 4px; margin-bottom: 20px; }
.code { display: flex; width: fit-content; margin: 24px auto 0; }
/* На широком экране праздник уже в боковом меню. */
.party { width: min(56vw, 240px); height: auto; margin: 28px auto 0; }
@media (min-width: 900px) { .party { display: none; } }
.bell { position: relative; }
.dot { position: absolute; top: 9px; right: 9px; width: 10px; height: 10px; border: 2px solid var(--bg); border-radius: 50%; background: var(--primary); }
.grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(min(156px, 100%), 1fr)); gap: 24px 14px; }
@media (min-width: 600px) { .grid { grid-template-columns: repeat(auto-fill, minmax(200px, 1fr)); } }
li { position: relative; min-width: 0; animation: rise 0.5s var(--ease-out) backwards; animation-delay: calc(var(--i) * 45ms); }
.link { display: grid; grid-template-columns: minmax(0, 1fr); width: 100%; text-align: left; border-radius: 24px; }
.tile { display: grid; place-items: center; aspect-ratio: 1; padding: 14%; border-radius: 24px; background: color-mix(in srgb, var(--tile) var(--tint-share), #000); }
.tile { transition: transform 0.45s var(--ease-spring); }
.tile img { width: 62%; transition: transform 0.45s var(--ease-spring), filter 0.3s, opacity 0.3s; }
@media (hover: hover) {
  .link:hover .tile img { transform: translateY(-6%) rotate(-4deg); }
  .link:hover .tile img:nth-child(even) { transform: translateY(-6%) rotate(5deg); }
}
.link:active .tile { transform: scale(0.96); transition-duration: 0.12s; }
.tile.many { grid-template-columns: 1fr 1fr; gap: 12%; }
.tile.many img { width: 100%; }
.tile.empty { background: var(--surface); }
.tile.empty img { filter: grayscale(1); opacity: 0.6; }
.plus { color: var(--primary); }
.name { display: flex; align-items: center; gap: 4px; min-height: 24px; margin-top: 8px; font-size: 1.0625rem; font-weight: 500; }
a .name { margin-right: 44px; }
.name svg { flex: none; }
.more { position: absolute; right: 0; bottom: 0; }
</style>
