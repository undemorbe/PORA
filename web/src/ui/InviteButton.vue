<script setup lang="ts">
/** «Пригласить» → «Ждём ответа» → «Уже в списке» для одного друга и общего списка. */
import { computed } from 'vue';
import type { Friend } from '../api/types';
import { t } from '../i18n';
import { inviteKey, useFriends } from '../stores/friends';
import { useGroups } from '../stores/groups';
import { inviteFriend } from './friendActions';

const props = defineProps<{ friend: Friend; family: string; label: string }>();
const friends = useFriends();
const groups = useGroups();
const member = computed(() => groups.groups.some((g) => g.familyId === props.family && g.members.some((m) => m.id === props.friend.user.id)));
const invited = computed(() => props.friend['invited-family-ids'].includes(props.family));
</script>

<template>
  <span v-if="member || invited" class="small muted">{{ t(member ? 'friendsAlreadyInList' : 'friendsWaitingTitle') }}</span>
  <button v-else class="btn primary" type="button" :aria-label="`${t('settingsInvitePill')}: ${label}`" :disabled="friends.busy.has(inviteKey(friend.user.id, family))" @click="inviteFriend(friend.user.id, family)">{{ t('settingsInvitePill') }}</button>
</template>
