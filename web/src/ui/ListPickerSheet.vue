<script setup lang="ts">
import { PhPlus } from '@phosphor-icons/vue';
import { t } from '../i18n';
import { useGroups } from '../stores/groups';
import AppSheet from './AppSheet.vue';

defineProps<{ canCreate?: boolean }>();
defineEmits<{ close: []; pick: [id: string]; create: [shared: boolean] }>();
const groups = useGroups();
void groups.load();
</script>

<template>
  <AppSheet :title="t('listPickerTitle')" @close="$emit('close')">
    <div v-if="canCreate" class="rows">
      <button class="line" type="button" @click="$emit('create', true)"><PhPlus :size="20" />{{ t('newList') }}: {{ t('sharedList').toLowerCase() }}</button>
      <button class="line" type="button" @click="$emit('create', false)"><PhPlus :size="20" />{{ t('newList') }}: {{ t('personal').toLowerCase() }}</button>
    </div>
    <div v-if="groups.groups.length" class="rows">
      <button v-for="group in groups.groups" :key="group.id" class="line" type="button" @click="$emit('pick', group.id)">{{ group.name }}</button>
    </div>
    <p v-else-if="groups.failed" class="muted">{{ t('loadFailed') }}</p>
    <p v-else-if="groups.loaded && !canCreate" class="muted">{{ t('listPickerEmpty') }}</p>
    <div v-else-if="!groups.loaded" class="spinner" role="status" />
  </AppSheet>
</template>
