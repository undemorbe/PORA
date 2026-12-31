<script setup lang="ts">
/** Как часто друг или участник общего списка добавляет и покупает. */
import { PhCheck, PhPlus, PhUserPlus } from '@phosphor-icons/vue';
import { computed, ref, shallowRef, watch } from 'vue';
import { useRouter } from 'vue-router';
import { pora } from '../api/pora';
import type { FriendActivity } from '../api/types';
import { formatDate, t } from '../i18n';
import { useFriends } from '../stores/friends';
import { useGroups } from '../stores/groups';
import { useSession } from '../stores/session';
import { dayKey } from '../stores/usage';
import ActivityChart from '../ui/ActivityChart.vue';
import ErrorBlock from '../ui/ErrorBlock.vue';
import { activityFailure, type Failure } from '../ui/failure';
import { addMember, friendName, removeFriend } from '../ui/friendActions';
import InviteToListSheet from '../ui/InviteToListSheet.vue';
import MenuButton from '../ui/MenuButton.vue';
import PageHeader from '../ui/PageHeader.vue';

const PERIODS = [7, 30, 90];
/** Длиннее месяца столбики по дням не читаются. */
const DAILY = 31;
const props = defineProps<{ id: string }>();
const friends = useFriends();
const groups = useGroups();
const session = useSession();
const router = useRouter();
const period = ref(30);
const activity = shallowRef<FriendActivity | null>(null);
const error = shallowRef<Failure | null>(null);
const inviting = ref(false);
let request = 0;

async function load(): Promise<void> {
  const current = ++request;
  error.value = null;
  try {
    const data = await pora.friendActivity(props.id, period.value);
    if (current === request) activity.value = data;
  } catch (e) {
    if (current !== request) return;
    activity.value = null;
    error.value = activityFailure(e);
  }
}
watch([period, () => props.id], load, { immediate: true });
// Открыли из участников или по ссылке: друг ли это, ещё не знаем.
if (!friends.overview) void friends.load();

const friend = computed(() => friends.find(props.id));
const person = computed(() =>
  activity.value?.user ?? friend.value?.user ?? friends.overview?.suggestions.find((u) => u.id === props.id)
  ?? groups.groups.flatMap((g) => g.members).find((m) => m.id === props.id));
const title = computed(() => (person.value ? friendName(person.value) : ''));

/** Одно главное действие с этим человеком. */
const relation = computed(() => {
  const all = friends.overview;
  if (!all) return null;
  if (friend.value) return 'invite';
  if (props.id === session.me?.id) return null;
  if (all.outgoing.some((r) => r.user.id === props.id)) return 'waiting';
  return all.incoming.some((r) => r.user.id === props.id) || all.suggestions.some((u) => u.id === props.id) ? 'add' : null;
});

/** Встречная заявка сразу даёт дружбу, а с ней и цифры по всем спискам. */
const add = async () => {
  if (await addMember(props.id)) await load();
};
const remove = async () => {
  if (await removeFriend(props.id)) await router.replace({ name: 'FriendsRoute' });
};

const totals = computed(() => {
  const { added, bought, days } = activity.value!;
  return [[added, 'insightsKpiAdded'], [bought, 'insightsKpiBought'], [days.filter((d) => d.added + d.bought > 0).length, 'insightsKpiActiveDays']] as const;
});

const series = computed(() => {
  const days = activity.value!.days.map(({ date, added, bought }) => ({ start: date, added, bought }));
  if (days.length <= DAILY) return days;
  const weeks: typeof days = [];
  // Недели считаем с конца: последняя всегда заканчивается сегодня.
  for (let end = days.length; end > 0; end -= 7) {
    const week = days.slice(Math.max(0, end - 7), end);
    weeks.unshift({ start: week[0]!.start, added: week.reduce((sum, d) => sum + d.added, 0), bought: week.reduce((sum, d) => sum + d.bought, 0) });
  }
  return weeks;
});

/** Сегодня — время, раньше — дата. */
const when = (at: string) =>
  formatDate(at, dayKey(new Date(at)) === dayKey(new Date()) ? { hour: '2-digit', minute: '2-digit' } : { day: 'numeric', month: 'short' });
</script>

<template>
  <div class="page narrow stack">
    <PageHeader up="/friends" :title="title">
      <MenuButton v-if="friend" :label="t('more')" :items="[{ label: t('friendsRemove'), danger: true, run: remove }]" />
    </PageHeader>
    <button v-if="relation === 'invite'" class="btn primary" type="button" @click="inviting = true"><PhUserPlus :size="22" aria-hidden="true" />{{ t('friendsInvite') }}</button>
    <button v-else-if="relation === 'add'" class="btn primary" type="button" :disabled="friends.busy.has(id)" @click="add"><PhUserPlus :size="22" aria-hidden="true" />{{ t('friendsAddAsFriend') }}</button>
    <p v-else-if="relation === 'waiting'" class="muted center">{{ t('friendsWaitingTitle') }}</p>
    <div class="wrap">
      <button v-for="days in PERIODS" :key="days" class="chip" type="button" :aria-pressed="days === period" @click="period = days">{{ t('insightsPeriodDays', { days }) }}</button>
    </div>
    <ErrorBlock v-if="error" page :failure="error" :retry="load" />
    <div v-else-if="!activity" class="spinner" role="status" />
    <template v-else>
      <dl class="tiles">
        <div v-for="[value, label] in totals" :key="label" class="card"><dt class="small muted">{{ t(label) }}</dt><dd>{{ value }}</dd></div>
      </dl>
      <ActivityChart :series="series" />
      <p v-if="activity.scope === 'shared'" class="small muted">{{ t('friendActivitySharedOnly') }}</p>
      <section class="stack recent">
        <h2>{{ t('friendActivityRecent') }}</h2>
        <p v-if="!activity.recent.length" class="muted">{{ t('friendActivityRecentEmpty') }}</p>
        <ul v-else class="rows">
          <li v-for="(action, i) in activity.recent" :key="i" class="line">
            <component :is="action.kind === 'bought' ? PhCheck : PhPlus" class="icon" :size="22" aria-hidden="true" />
            <span class="grow text">{{ action['item-name'] }}<br /><span class="small muted">{{ t(action.kind === 'bought' ? 'friendActivityBought' : 'friendActivityAdded', { list: action['list-name'] }) }}</span></span>
            <time class="small muted" :datetime="action['created-at']">{{ when(action['created-at']) }}</time>
          </li>
        </ul>
      </section>
    </template>
  </div>
  <InviteToListSheet v-if="inviting && friend" :friend="friend" @close="inviting = false" />
</template>

<style scoped>
.tiles { display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 8px; margin: 0; }
.tiles .card { display: flex; flex-direction: column-reverse; justify-content: flex-end; padding: 14px 12px; overflow-wrap: anywhere; }
dd { margin: 0; font-size: 1.625rem; font-weight: 700; }
.recent { gap: 8px; }
.icon, time { flex: none; }
.text { overflow-wrap: anywhere; }
</style>
