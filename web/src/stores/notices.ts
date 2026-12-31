/** Уведомления, пришедшие в открытую вкладку. Хранятся в этом браузере. */
import { defineStore } from 'pinia';
import { computed, ref } from 'vue';
import type { Notice } from '../api/socket';
import { ACCOUNT_PREFIX, readJson, writeJson } from '../domain/storage';

const KEY = `${ACCOUNT_PREFIX}notices`;
const LIMIT = 100;

export interface SavedNotice {
  id: number;
  title: string;
  body: string;
  listId?: string;
  itemId?: string;
  /** Раздел, о котором уведомление: 'friends' — заявки и приглашения. */
  screen?: string;
  at: string;
  unread: boolean;
}

export const useNotices = defineStore('notices', () => {
  const items = ref<SavedNotice[]>(readJson<SavedNotice[]>(KEY, []));
  const unread = computed(() => items.value.filter((n) => n.unread).length);

  const save = (next: SavedNotice[]) => {
    items.value = next.slice(0, LIMIT);
    writeJson(KEY, items.value);
  };

  function add(notice: Notice): SavedNotice {
    const saved: SavedNotice = {
      id: Math.max(Date.now(), (items.value[0]?.id ?? 0) + 1),
      title: notice.title,
      body: notice.body,
      listId: notice.data?.['list-id'],
      itemId: notice.data?.['item-id'],
      screen: notice.data?.screen,
      at: new Date().toISOString(),
      unread: true,
    };
    save([saved, ...items.value]);
    return saved;
  }

  const markRead = (id?: number) =>
    save(items.value.map((n) => (id === undefined || n.id === id ? { ...n, unread: false } : n)));
  const remove = (id: number) => save(items.value.filter((n) => n.id !== id));
  const clear = () => save([]);

  function $reset(): void {
    items.value = [];
  }

  return { items, unread, add, markRead, remove, clear, $reset };
});
