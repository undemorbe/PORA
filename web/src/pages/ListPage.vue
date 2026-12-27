<script setup lang="ts">
import { PhPlus, PhShoppingCart, PhUsers } from '@phosphor-icons/vue';
import { computed, nextTick, ref } from 'vue';
import { useRouter } from 'vue-router';
import { ApiError } from '../api/client';
import { pora } from '../api/pora';
import { addItem } from '../domain/addItems';
import { parseQuickAdd } from '../domain/core';
import { newItem } from '../domain/shopping';
import { useList } from '../domain/useList';
import { t } from '../i18n';
import { useGroups } from '../stores/groups';
import { useUsage } from '../stores/usage';
import { showError, showToast } from '../ui/feedback';
import ClipArt from '../ui/ClipArt.vue';
import HintTour from '../ui/HintTour.vue';
import InviteSheet from '../ui/InviteSheet.vue';
import MenuButton from '../ui/MenuButton.vue';
import PageHeader from '../ui/PageHeader.vue';
import ProductTile from '../ui/ProductTile.vue';

const props = defineProps<{ id: string }>();
const router = useRouter();
const groups = useGroups();
const { name, items, toBuy, loaded, error, load, setBought } = useList(props.id);
if (!groups.loaded) void groups.load();
useUsage().record('lists-opened');

const group = computed(() => groups.find(props.id));
const missing = computed(() => error.value instanceof ApiError && [400, 403, 404].includes(error.value.status));
const inviting = ref(false);
const search = ref<string | null>(null);
const searchField = ref<HTMLInputElement>();
const text = ref('');
const adding = ref(false);
const calling = ref(false);

const shown = computed(() => {
  const query = search.value?.trim().toLowerCase();
  return query ? items.value.filter((i) => i.name.toLowerCase().includes(query)) : items.value;
});

const menu = computed(() => [
  { label: t('search'), run: openSearch },
  { label: t('addFromRecipe'), run: () => router.push({ name: 'RecipeImportRoute', params: { id: props.id } }) },
  ...(group.value?.familyId
    ? [
        { label: t('membersScreenTitle'), run: () => router.push({ name: 'MembersRoute', params: { id: props.id } }) },
        { label: t('settingsInvitePill'), run: () => (inviting.value = true) },
      ]
    : []),
]);

async function callFamily(): Promise<void> {
  calling.value = true;
  try {
    const { notified } = await pora.callFamily(props.id);
    showToast(t(notified ? 'callFamilySent' : 'callFamilyNobody'));
  } catch (e) {
    if (e instanceof ApiError && e.status === 429) showToast(t('callFamilyRecent'));
    else showError(e, 'callFamilyFailed');
  } finally {
    calling.value = false;
  }
}

async function openSearch(): Promise<void> {
  search.value = '';
  await nextTick();
  searchField.value?.focus();
}

const MAX_QUICK_ADD_ITEMS = 50;

async function add(): Promise<void> {
  const parsed = parseQuickAdd(text.value).slice(0, MAX_QUICK_ADD_ITEMS);
  if (!parsed.length || adding.value) return;
  adding.value = true;
  text.value = '';
  const failed: string[] = [];
  let problem: unknown;
  for (const item of parsed) {
    try {
      await addItem(props.id, newItem(item));
    } catch (e) {
      failed.push(item.source);
      problem = e;
    }
  }
  adding.value = false;
  if (failed.length) {
    // То, что не добавилось, возвращаем в поле — перед уже набранным.
    text.value = [...failed, text.value].filter(Boolean).join(', ');
    showError(problem, 'quickAddFailed');
  }
  await load();
}
</script>

<template>
  <div class="page list">
    <PageHeader up="/"><MenuButton v-if="loaded" data-hint="list-more" :label="t('more')" :items="menu" /></PageHeader>

    <div v-if="!loaded && error" class="stack center">
      <ClipArt :clip="missing ? 'search' : 'offline'" />
      <p class="muted">{{ missing ? t('notFound') : t('errorDuringLoading') }}</p>
      <button v-if="!missing" class="btn" type="button" @click="load">{{ t('retry') }}</button>
    </div>
    <div v-else-if="!loaded" class="spinner" role="status" />
    <template v-else>
      <header class="row title">
        <div class="grow">
          <h1>{{ name }}</h1>
          <p class="muted">{{ !items.length ? t('listEmpty') : toBuy.length ? t('itemsLeft', { count: toBuy.length }) : t('allBought') }}</p>
        </div>
        <RouterLink v-if="toBuy.length" class="btn shop" data-hint="list-shop" :to="{ name: 'ShopModeRoute', params: { id } }"><PhShoppingCart :size="22" />{{ t('shopMode') }}</RouterLink>
        <button v-if="group?.familyId && group.members.length > 1" class="btn call" type="button" :disabled="calling" @click="callFamily"><PhUsers :size="20" />{{ t('callFamily') }}</button>
      </header>

      <div v-if="search !== null" class="row search">
        <input ref="searchField" v-model="search" class="field" type="search" maxlength="120" :placeholder="t('searchHint')" :aria-label="t('search')" @keydown.esc="search = null" />
        <button class="btn text" type="button" @click="search = null">{{ t('cancel') }}</button>
      </div>

      <div v-if="!items.length" class="stack center empty"><ClipArt clip="empty" /><h2>{{ t('listNoProductsTitle') }}</h2><p class="muted">{{ t('listNoProductsSubtitle') }}</p></div>
      <div v-else-if="!shown.length" class="stack center empty"><ClipArt clip="search" /><p class="muted">{{ t('searchNothingFound') }}</p></div>
      <TransitionGroup v-else tag="ul" name="tiles" class="grid" appear appear-active-class="tiles-first">
        <ProductTile v-for="(item, i) in shown" :key="item.id" :style="{ '--i': Math.min(i, 14) }" :data-hint="i ? undefined : 'list-tile'" :item="item" :list="id" @toggle="setBought(item, !item.checked)" />
      </TransitionGroup>

      <form class="quick" data-hint="list-add" @submit.prevent="add">
        <input v-model="text" class="field" maxlength="500" :placeholder="t('quickAddHint')" :aria-label="t('listAdd')" autocomplete="off" enterkeyhint="done" />
        <button class="btn primary" :disabled="adding || !text.trim()" :aria-label="t('listAdd')"><PhPlus :size="24" /></button>
      </form>
    </template>
  </div>
  <HintTour v-if="loaded && !error" :tours="['list', 'recipe']" />
  <InviteSheet v-if="inviting" :family="group!.familyId!" @close="inviting = false" />
</template>

<style scoped>
.list { display: flex; flex-direction: column; min-height: calc(100dvh - 73px - env(safe-area-inset-bottom)); padding-bottom: 0; }
.title { align-items: flex-start; flex-wrap: wrap; margin-bottom: 16px; }
.title .grow { flex-basis: 120px; }
.call { min-height: 48px; gap: 8px; }
.search { margin-bottom: 16px; }
.grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(min(106px, 100%), 1fr)); gap: 8px; }
@media (min-width: 600px) { .grid { grid-template-columns: repeat(auto-fill, minmax(148px, 1fr)); gap: 12px; } }
.tiles-first { animation: pop-in 0.45s var(--ease-spring) backwards; animation-delay: calc(var(--i) * 28ms); }
.tiles-enter-active { animation: pop-in 0.45s var(--ease-spring) backwards; }
.tiles-move { transition: transform 0.45s var(--ease-out); }
.tiles-leave-active { display: none; }
.empty { padding: 32px 0; }
.quick { position: sticky; z-index: 5; bottom: calc(72px + env(safe-area-inset-bottom)); display: flex; gap: 8px; margin: auto -20px 0; padding: 12px 20px; background: var(--bg); }
.quick .btn { flex: none; width: 56px; padding: 0; }
@media (min-width: 900px) { .list { min-height: 100dvh; } .quick { bottom: 0; padding-bottom: 24px; } }
</style>
