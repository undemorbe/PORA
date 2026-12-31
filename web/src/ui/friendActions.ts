/** Действия с друзьями вместе с их сообщениями: одни и те же на странице друзей, в активности и в приглашении. */
import type { FriendUser } from '../api/types';
import { personName } from '../domain/shopping';
import { t, type MessageKey } from '../i18n';
import { useFriends } from '../stores/friends';
import { friendFailure } from './failure';
import { ask, showFailure, showToast } from './feedback';

export const friendName = (user: FriendUser): string => personName(user) || t('friendsNoName');

/** true — получилось. Неудачу объясняет сообщение. Повтор не переспрашивает. */
async function run<T>(action: () => Promise<T | null>, done?: (result: T) => MessageKey | undefined, conflict?: MessageKey): Promise<boolean> {
  try {
    const result = await action();
    if (result === null) return false;
    const message = done?.(result);
    if (message) showToast(t(message), 'success');
    return true;
  } catch (e) {
    showFailure(friendFailure(e, conflict), () => run(action, done, conflict));
    return false;
  }
}

export const requestResult = ({ status }: { status: 'pending' | 'accepted' }): MessageKey =>
  status === 'accepted' ? 'friendsNowFriends' : 'friendsRequestSent';

export const addMember = (user: string) =>
  run(() => useFriends().add({ 'user-id': user }), requestResult, 'friendsRequestExists');
export const answerRequest = (id: string, accept: boolean) =>
  run(() => useFriends().answerRequest(id, accept), () => (accept ? 'friendsNowFriends' : undefined));
export const cancelRequest = (id: string) => run(() => useFriends().cancelRequest(id));
export const answerInvitation = (id: string, accept: boolean) =>
  run(() => useFriends().answerInvitation(id, accept), () => (accept ? 'connectionSuccess' : undefined));
export const inviteFriend = (user: string, family: string) =>
  run(() => useFriends().invite(user, family), () => 'friendsInviteSent', 'friendsInviteExists');
export const setSharing = (share: boolean) => run(() => useFriends().setSharing(share));

/** Спрашивает и удаляет; true — друга больше нет. */
export async function removeFriend(user: string): Promise<boolean> {
  if (!(await ask({ title: t('friendsRemoveTitle'), action: t('friendsRemove') })).ok) return false;
  return run(() => useFriends().remove(user));
}
