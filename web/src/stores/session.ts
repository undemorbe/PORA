/** Вход, профиль и подписка. */
import { defineStore } from 'pinia';
import { ref } from 'vue';
import { clearEvents, track } from '../api/events';
import { clearTokens, hasSession, setSessionLostHandler, setTokens } from '../api/client';
import { pora } from '../api/pora';
import { startSocket, stopSocket } from '../api/socket';
import type { Person, Subscription } from '../api/types';
import { clearAccountData } from '../domain/storage';
import { useGroups } from './groups';
import { useNotices } from './notices';
import { useStatistics } from './statistics';
import { useUsage } from './usage';

export const useSession = defineStore('session', () => {
  const signedIn = ref(hasSession());
  const me = ref<Person | null>(null);
  const subscription = ref<Subscription | null>(null);

  async function loadMe(): Promise<void> {
    me.value = await pora.me();
  }

  async function loadSubscription(): Promise<Subscription> {
    return (subscription.value = await pora.subscription());
  }

  async function hasPremium(): Promise<boolean> {
    return (subscription.value ?? (await loadSubscription())).premium;
  }

  /** Запускает всё, что работает, пока пользователь в аккаунте. */
  function start(): void {
    signedIn.value = true;
    startSocket();
    useUsage().visible(!document.hidden);
    track('session_start');
    void loadMe().catch(() => undefined);
    void loadSubscription().catch(() => undefined);
  }

  /** true — новый пользователь, нужно имя. */
  async function verify(destination: string, code: string): Promise<boolean> {
    const result = await pora.verifyOtp(destination, code);
    setTokens(result);
    return result.status.trim() === 'notRegistered';
  }

  /** Чистит всё, что принадлежит ушедшему пользователю. */
  function end(): void {
    stopSocket();
    clearEvents();
    clearTokens();
    clearAccountData();
    useUsage().reset();
    useGroups().$reset();
    useNotices().$reset();
    useStatistics().$reset();
    me.value = null;
    subscription.value = null;
    signedIn.value = false;
  }

  async function logout(): Promise<void> {
    // Сервер недоступен — выходим локально: токен всё равно удаляется.
    await pora.logout().catch(() => undefined);
    end();
  }

  async function deleteAccount(): Promise<void> {
    await pora.deleteMe();
    end();
  }

  setSessionLostHandler(end);

  return { signedIn, me, subscription, loadMe, loadSubscription, hasPremium, start, verify, end, logout, deleteAccount };
});
