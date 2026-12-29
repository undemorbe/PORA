<script setup lang="ts">
/** Человек строкой: имя, пояснение и кнопки. С `to` строка открывает страницу. */
import { PhCaretRight } from '@phosphor-icons/vue';
import type { RouteLocationRaw } from 'vue-router';
import type { FriendUser } from '../api/types';
import { friendName } from './friendActions';
import PersonAvatar from './PersonAvatar.vue';

defineProps<{ user: FriendUser; title?: string; note?: string; to?: RouteLocationRaw }>();
</script>

<template>
  <div class="person">
    <component :is="to ? 'RouterLink' : 'div'" class="line who" :to="to">
      <PersonAvatar :person="user" />
      <span class="grow text">{{ title ?? friendName(user) }}<template v-if="note"><br /><span class="small muted">{{ note }}</span></template></span>
      <PhCaretRight v-if="to && !$slots.default" class="caret" :size="18" aria-hidden="true" />
    </component>
    <div v-if="$slots.default" class="actions"><slot /></div>
  </div>
</template>

<style scoped>
.person { display: flex; flex-wrap: wrap; align-items: center; }
.who { flex: 1 1 220px; min-width: 0; }
@media (hover: hover) { a.who:hover { background: var(--surface-alt); } }
.text { overflow-wrap: anywhere; }
.caret { flex: none; }
/* Не поместились рядом с именем — встают под ним, вровень с текстом. */
.actions { display: flex; flex-wrap: wrap; align-items: center; gap: 8px; margin-left: 74px; padding: 0 16px 12px 0; }
@media (min-width: 560px) { .actions { margin-left: 0; padding-block: 12px; } }
.actions :deep(.btn) { min-height: 44px; padding: 8px 16px; border-radius: 12px; font-size: 1rem; }
.actions :deep(.btn:not(.primary)) { background: var(--border); }
</style>
