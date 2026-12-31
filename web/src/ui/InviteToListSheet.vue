<script setup lang="ts">
/** Выбор общего списка, куда позвать друга. */
import { computed, ref } from 'vue';
import type { Friend } from '../api/types';
import { t } from '../i18n';
import { useGroups, type Group } from '../stores/groups';
import AppSheet from './AppSheet.vue';
import ClipArt from './ClipArt.vue';
import ErrorBlock from './ErrorBlock.vue';
import { loadFailure } from './failure';
import InviteButton from './InviteButton.vue';
import NewListSheet from './NewListSheet.vue';

defineProps<{ friend: Friend }>();
defineEmits<{ close: [] }>();
const groups = useGroups();
const creating = ref(false);
const error = computed(() => (groups.failed && !groups.loaded ? loadFailure(groups.problem, 'loadFailed') : null));
/** У одной семьи может быть несколько списков, а зовут в семью. */
const shared = computed(() => {
  const families = new Map<string, Group>();
  for (const group of groups.groups) if (group.familyId && !families.has(group.familyId)) families.set(group.familyId, group);
  return [...families];
});
void groups.load();
</script>

<template>
  <AppSheet :title="t('friendsInvite')" @close="$emit('close')">
    <ErrorBlock v-if="error" page :failure="error" :retry="groups.load" />
    <div v-else-if="!groups.loaded" class="spinner" role="status" />
    <div v-else-if="!shared.length" class="stack center">
      <ClipArt clip="bag" />
      <h3>{{ t('friendsNoSharedLists') }}</h3>
      <button class="btn primary" type="button" @click="creating = true">{{ t('newList') }}</button>
    </div>
    <ul v-else class="rows">
      <li v-for="[family, group] in shared" :key="family" class="line">
        <span class="grow name">{{ group.name }}</span>
        <InviteButton :friend="friend" :family="family" :label="group.name" />
      </li>
    </ul>
  </AppSheet>
  <NewListSheet v-if="creating" @close="creating = false" @created="creating = false" />
</template>

<style scoped>
.name { overflow-wrap: anywhere; }
.line :deep(.btn) { min-height: 44px; padding: 8px 16px; border-radius: 12px; font-size: 1rem; }
</style>
