<script setup lang="ts">
/** Друзья: сначала то, что ждёт ответа, затем сами друзья. */
import { PhUserPlus } from '@phosphor-icons/vue';
import { computed, ref } from 'vue';
import type { FriendUser } from '../api/types';
import { t } from '../i18n';
import { useFriends } from '../stores/friends';
import AddFriendSheet from '../ui/AddFriendSheet.vue';
import ClipArt from '../ui/ClipArt.vue';
import ErrorBlock from '../ui/ErrorBlock.vue';
import { loadFailure } from '../ui/failure';
import { addMember, answerInvitation, answerRequest, cancelRequest, friendName, setSharing } from '../ui/friendActions';
import PageHeader from '../ui/PageHeader.vue';
import PersonRow from '../ui/PersonRow.vue';

const friends = useFriends();
const data = computed(() => friends.overview);
const error = computed(() => (friends.problem && !data.value ? loadFailure(friends.problem, 'friendsLoadFailed') : null));
const adding = ref(false);
void friends.load();

const activity = (user: FriendUser) => ({ name: 'FriendActivityRoute', params: { id: user.id } });
const week = (added: number, bought: number) => (added + bought ? t('friendsWeek', { added, bought }) : t('friendsWeekNone'));

/** Сервер отказал — возвращаем выключатель на место. */
async function toggleSharing(event: Event): Promise<void> {
  const input = event.target as HTMLInputElement;
  await setSharing(input.checked);
  if (data.value) input.checked = data.value['share-activity'];
}
</script>

<template>
  <div class="page narrow stack">
    <PageHeader up="/settings" :title="t('friendsTitle')">
      <button v-if="data" class="icon-btn" type="button" :aria-label="t('friendsAddTitle')" @click="adding = true"><PhUserPlus :size="26" /></button>
    </PageHeader>
    <ErrorBlock v-if="error" page :failure="error" :retry="friends.load" />
    <div v-else-if="!data" class="spinner" role="status" />
    <template v-else>
      <section v-if="data.invitations.length" class="stack">
        <h2>{{ t('friendsInvitationsTitle') }}</h2>
        <ul class="rows">
          <li v-for="i in data.invitations" :key="i.id">
            <PersonRow :user="i.inviter" :title="i['family-name']" :note="t('friendsInvitedBy', { name: friendName(i.inviter) })">
              <button class="btn primary" type="button" :disabled="friends.busy.has(i.id)" @click="answerInvitation(i.id, true)">{{ t('friendsAccept') }}</button>
              <button class="btn" type="button" :disabled="friends.busy.has(i.id)" @click="answerInvitation(i.id, false)">{{ t('friendsDecline') }}</button>
            </PersonRow>
          </li>
        </ul>
      </section>
      <section v-if="data.incoming.length" class="stack">
        <h2>{{ t('friendsIncomingTitle') }}</h2>
        <ul class="rows">
          <li v-for="r in data.incoming" :key="r.id">
            <PersonRow :user="r.user">
              <button class="btn primary" type="button" :disabled="friends.busy.has(r.id)" @click="answerRequest(r.id, true)">{{ t('friendsAccept') }}</button>
              <button class="btn" type="button" :disabled="friends.busy.has(r.id)" @click="answerRequest(r.id, false)">{{ t('friendsDecline') }}</button>
            </PersonRow>
          </li>
        </ul>
      </section>
      <ul v-if="data.friends.length" class="rows friends">
        <li v-for="f in data.friends" :key="f.user.id">
          <PersonRow :user="f.user" :note="week(f['week-added'], f['week-bought'])" :to="activity(f.user)" />
        </li>
      </ul>
      <div v-else class="stack center empty">
        <ClipArt clip="bag" />
        <h2>{{ t('friendsEmptyTitle') }}</h2>
        <p class="muted">{{ t('friendsEmptyHint') }}</p>
        <button class="btn primary" type="button" @click="adding = true">{{ t('friendsAddTitle') }}</button>
      </div>
      <section v-if="data.suggestions.length" class="stack">
        <h2>{{ t('friendsSuggestionsTitle') }}</h2>
        <ul class="rows">
          <li v-for="user in data.suggestions" :key="user.id">
            <PersonRow :user="user" :to="activity(user)">
              <button class="btn primary" type="button" :aria-label="`${t('friendsAdd')}: ${friendName(user)}`" :disabled="friends.busy.has(user.id)" @click="addMember(user.id)">{{ t('friendsAdd') }}</button>
            </PersonRow>
          </li>
        </ul>
      </section>
      <section v-if="data.outgoing.length" class="stack">
        <h2>{{ t('friendsWaitingTitle') }}</h2>
        <ul class="rows">
          <li v-for="r in data.outgoing" :key="r.id">
            <PersonRow :user="r.user">
              <button class="btn" type="button" :aria-label="`${t('friendsCancelRequest')}: ${friendName(r.user)}`" :disabled="friends.busy.has(r.id)" @click="cancelRequest(r.id)">{{ t('friendsCancelRequest') }}</button>
            </PersonRow>
          </li>
        </ul>
      </section>
      <div class="rows">
        <label class="line">
          <span class="grow">{{ t('friendsShareActivity') }}<br /><span class="small muted">{{ t('friendsShareActivityHint') }}</span></span>
          <input class="switch" type="checkbox" role="switch" :checked="data['share-activity']" :disabled="friends.busy.has('sharing')" @change="toggleSharing" />
        </label>
      </div>
    </template>
  </div>
  <AddFriendSheet v-if="adding" @close="adding = false" />
</template>

<style scoped>
section.stack { gap: 8px; }
.empty { padding: 16px 0; }
.empty .btn { justify-self: center; }
</style>
