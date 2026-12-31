<script setup lang="ts">
import { PhX } from '@phosphor-icons/vue';
import { computed } from 'vue';
import { useRouter } from 'vue-router';
import { formatDate, t } from '../i18n';
import { useNotices, type SavedNotice } from '../stores/notices';
import { dayKey } from '../stores/usage';
import ClipArt from '../ui/ClipArt.vue';
import MenuButton from '../ui/MenuButton.vue';
import PageHeader from '../ui/PageHeader.vue';

const notices = useNotices();
const router = useRouter();

const groups = computed(() => {
  const days = new Map<string, SavedNotice[]>();
  for (const notice of notices.items) {
    const day = dayKey(new Date(notice.at));
    days.set(day, [...(days.get(day) ?? []), notice]);
  }
  return [...days];
});

function dayName(day: string, at: string): string {
  const yesterday = new Date();
  yesterday.setDate(yesterday.getDate() - 1);
  if (day === dayKey(new Date())) return t('notificationsGroupToday');
  if (day === dayKey(yesterday)) return t('notificationsGroupYesterday');
  return formatDate(at, { day: 'numeric', month: 'long' });
}

async function open(notice: SavedNotice): Promise<void> {
  notices.markRead(notice.id);
  if (notice.screen === 'friends') await router.push({ name: 'FriendsRoute' });
  else if (notice.listId && notice.itemId) await router.push({ name: 'ItemDetailRoute', params: { list: notice.listId, id: notice.itemId } });
  else if (notice.listId) await router.push({ name: 'ListRoute', params: { id: notice.listId } });
}
</script>

<template>
  <div class="page narrow stack">
    <PageHeader up="/" :title="t('notificationsTitle')">
      <MenuButton v-if="notices.items.length" :label="t('more')" :items="[
        { label: t('notificationsReadAll'), disabled: !notices.unread, run: () => notices.markRead() },
        { label: t('notificationsClearAll'), danger: true, run: () => notices.clear() },
      ]" />
    </PageHeader>
    <div v-if="!notices.items.length" class="stack center empty"><ClipArt clip="bell" /><h2>{{ t('notificationsEmptyTitle') }}</h2><p class="muted">{{ t('notificationsEmptyBody') }}</p></div>
    <section v-for="[day, items] in groups" :key="day" class="stack">
      <h2>{{ dayName(day, items[0]!.at) }}</h2>
      <ul class="rows">
        <li v-for="notice in items" :key="notice.id" class="row">
          <button class="line grow" type="button" @click="open(notice)">
            <span class="grow"><span v-if="notice.unread" class="dot" />{{ notice.title }}<br /><span class="small muted">{{ notice.body }}</span></span>
            <time class="small muted" :datetime="notice.at">{{ formatDate(notice.at, { hour: '2-digit', minute: '2-digit' }) }}</time>
          </button>
          <button class="icon-btn" type="button" :aria-label="`${t('notificationsDelete')}: ${notice.title}`" @click="notices.remove(notice.id)"><PhX :size="18" /></button>
        </li>
      </ul>
    </section>
  </div>
</template>

<style scoped>
.row { gap: 0; padding-right: 6px; }
.line { overflow-wrap: anywhere; }
.dot { display: inline-block; width: 8px; height: 8px; margin: 0 8px 2px 0; border-radius: 50%; background: var(--primary); }
.empty { padding: 32px 0; }
</style>
