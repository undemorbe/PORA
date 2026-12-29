/** Друзья, заявки и приглашения в списки. */
import { defineStore } from 'pinia';
import { computed, reactive, ref, shallowRef } from 'vue';
import { ApiError } from '../api/client';
import { pora } from '../api/pora';
import type { FriendsOverview } from '../api/types';
import { useGroups } from './groups';

/** Ключ действия «позвать этого друга в этот список» в `busy`. */
export const inviteKey = (user: string, family: string) => `${user}/${family}`;

export const useFriends = defineStore('friends', () => {
  /** null — ещё не загружали. */
  const overview = ref<FriendsOverview | null>(null);
  /** Почему не загрузилось. Уже показанное при этом остаётся. */
  const problem = shallowRef<unknown>(null);
  /** По кому или чему сейчас идёт запрос. */
  const busy = reactive(new Set<string>());
  /** Сколько заявок и приглашений ждут моего ответа. */
  const waiting = computed(() => (overview.value ? overview.value.incoming.length + overview.value.invitations.length : 0));
  let request = 0;
  let account = 0;

  async function load(): Promise<void> {
    const current = ++request;
    try {
      const data = await pora.friends();
      if (current !== request) return;
      overview.value = data;
      problem.value = null;
    } catch (e) {
      if (current === request) problem.value = e;
    }
  }

  const find = (user: string) => overview.value?.friends.find((f) => f.user.id === user);

  /**
   * Действие, затем свежие данные — и после отказа тоже: чаще всего он значит, что другой человек уже всё изменил.
   * null — такое действие уже идёт.
   */
  async function change<T>(key: string, action: () => Promise<T>): Promise<T | null> {
    if (busy.has(key)) return null;
    busy.add(key);
    const mine = account;
    const reload = async () => {
      if (mine === account) await load();
    };
    try {
      const result = await action();
      await reload();
      return result;
    } catch (e) {
      if (!(e instanceof ApiError && e.status === 0)) await reload();
      throw e;
    } finally {
      if (mine === account) busy.delete(key);
    }
  }

  const add = (who: { code: string } | { 'user-id': string }) =>
    change('code' in who ? 'code' : who['user-id'], () => pora.addFriend(who));
  const answerRequest = (id: string, accept: boolean) => change(id, () => pora.answerFriendRequest(id, accept));
  const cancelRequest = (id: string) => change(id, () => pora.cancelFriendRequest(id));
  const invite = (user: string, family: string) => change(inviteKey(user, family), () => pora.inviteFriend(user, family));
  const remove = (user: string) => change(user, () => pora.removeFriend(user));
  const setSharing = (share: boolean) => change('sharing', () => pora.shareActivity(share));

  async function answerInvitation(id: string, accept: boolean) {
    const result = await change(id, () => pora.answerInvitation(id, accept));
    if (accept) void useGroups().load();
    return result;
  }

  function $reset(): void {
    request++;
    account++;
    overview.value = null;
    problem.value = null;
    busy.clear();
  }

  return { overview, problem, busy, waiting, load, find, add, answerRequest, cancelRequest, answerInvitation, invite, remove, setSharing, $reset };
});
