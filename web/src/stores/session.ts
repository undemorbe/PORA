/** Вход, профиль и подписка. */
import { defineStore } from 'pinia';
import { ref } from 'vue';
import { clearEvents, track } from '../api/events';
import { clearTokens, hasSession, setSessionLostHandler, setTokens, type Tokens } from '../api/client';
import { pora } from '../api/pora';
import { startSocket, stopSocket } from '../api/socket';
import type { PasswordLogin, Person, PremiumFeature, SocialProof, Subscription } from '../api/types';
import { resetIcons } from '../domain/productIcons';
import { clearAccountData } from '../domain/storage';
import { useFriends } from './friends';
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

  /** Есть ли Premium, а с `feature` — входит ли она в тариф. */
  async function hasPremium(feature?: PremiumFeature): Promise<boolean> {
    const current = subscription.value ?? (await loadSubscription());
    return current.premium && (!feature || current[feature] !== false);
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
  function enter(result: Tokens & { status: string }): boolean {
    setTokens(result);
    return result.status.trim() === 'notRegistered';
  }

  const verify = async (destination: string, code: string) => enter(await pora.verifyOtp(destination, code));
  const signInWithSocial = async (proof: SocialProof) => enter(await pora.socialComplete(proof));
  /** Новый пароль завершает прежние сеансы и открывает этот. */
  const recover = async (body: SocialProof & { password: string }) => enter(await pora.socialRecover(body));

  const signInWithPassword = async (account: PasswordLogin) => setTokens(await pora.passwordLogin(account));
  /** После регистрации нужно имя. */
  const register = async (account: PasswordLogin) => setTokens(await pora.passwordRegister(account));

  async function setPassword(account: PasswordLogin, current?: string): Promise<void> {
    await pora.setPassword({ ...account, 'current-password': current });
    // Смена пароля завершает все сеансы, и этот тоже: входим заново. Не вышло — попросит войти позже.
    if (current) await signInWithPassword(account).catch(() => undefined);
  }

  /** Чистит всё, что принадлежит ушедшему пользователю. */
  function end(): void {
    stopSocket();
    clearEvents();
    clearTokens();
    clearAccountData();
    resetIcons();
    useUsage().reset();
    useGroups().$reset();
    useFriends().$reset();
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

  return { signedIn, me, subscription, loadMe, loadSubscription, hasPremium, start, verify, signInWithSocial, recover, signInWithPassword, register, setPassword, end, logout, deleteAccount };
});
