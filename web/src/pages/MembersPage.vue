<script setup lang="ts">
import { computed, ref } from 'vue';
import { personName } from '../domain/shopping';
import { t } from '../i18n';
import { useGroups } from '../stores/groups';
import ErrorBlock from '../ui/ErrorBlock.vue';
import { loadFailure, missing } from '../ui/failure';
import InviteSheet from '../ui/InviteSheet.vue';
import PageHeader from '../ui/PageHeader.vue';
import PersonAvatar from '../ui/PersonAvatar.vue';

const props = defineProps<{ id: string }>();
const groups = useGroups();
const group = computed(() => groups.find(props.id));
const error = computed(() => (groups.failed ? loadFailure(groups.problem) : groups.loaded ? missing() : null));
const inviting = ref(false);
void groups.load();
</script>

<template>
  <div class="page narrow stack">
    <PageHeader :up="{ name: 'ListRoute', params: { id } }" :title="t('membersScreenTitle')" />
    <template v-if="group">
      <ul class="rows">
        <li v-for="person in group.members" :key="person.id" class="line">
          <PersonAvatar :person="person" />
          <span class="grow">{{ personName(person) }}<br /><span class="small muted">{{ t(person.id === group.ownerId ? 'owner' : 'member') }}</span></span>
        </li>
      </ul>
      <button v-if="group.familyId" class="btn primary" type="button" @click="inviting = true">{{ t('settingsInvitePill') }}</button>
    </template>
    <ErrorBlock v-else-if="error" page :failure="error" :retry="groups.load" />
    <div v-else class="spinner" role="status" />
  </div>
  <InviteSheet v-if="inviting" :family="group!.familyId!" @close="inviting = false" />
</template>
