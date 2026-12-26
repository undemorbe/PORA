<script setup lang="ts">
import { PhMinus, PhPlus } from '@phosphor-icons/vue';
import { computed, ref } from 'vue';
import { useRouter } from 'vue-router';
import { ApiError } from '../api/client';
import { pora } from '../api/pora';
import type { Item } from '../api/types';
import { defaults, matchProduct } from '../domain/core';
import { itemBody, personName, quantityStep } from '../domain/shopping';
import { sectionName, t, unitName } from '../i18n';
import { useGroups } from '../stores/groups';
import { usePrefs } from '../stores/prefs';
import { useSession } from '../stores/session';
import { useUsage } from '../stores/usage';
import ChipSelect from '../ui/ChipSelect.vue';
import ClipArt from '../ui/ClipArt.vue';
import { ask, showError } from '../ui/feedback';
import NotifySheet from '../ui/NotifySheet.vue';
import PageHeader from '../ui/PageHeader.vue';
import ProductArt from '../ui/ProductArt.vue';

const props = defineProps<{ list: string; id: string }>();
const router = useRouter();
const groups = useGroups();
const session = useSession();
const prefs = usePrefs();
const usage = useUsage();
const saved = ref<Item | null>(null);
const draft = ref<Item | null>(null);
const error = ref<unknown>(null);
const busy = ref(false);
const notifying = ref(false);
const up = { name: 'ListRoute', params: { id: props.list } };
if (!groups.loaded) void groups.load();

const changed = computed(() => !!draft.value && JSON.stringify(itemBody(draft.value)) !== JSON.stringify(itemBody(saved.value!)));
const kind = computed(() => matchProduct(draft.value?.name ?? ''));
const people = computed(() => (groups.find(props.list)?.members ?? []).filter((p) => p.id !== session.me?.id));
const remind = computed({
  get: () => !!draft.value?.['remind-every-days'],
  set: (on) => (draft.value!['remind-every-days'] = on ? defaults.remindDaysMax : null),
});
const days = Array.from({ length: defaults.remindDaysMax - defaults.remindDaysMin + 1 }, (_, i) => defaults.remindDaysMin + i);

async function load(): Promise<void> {
  error.value = null;
  try {
    const item = await pora.item(props.id);
    saved.value = item;
    draft.value = { ...item };
  } catch (e) {
    error.value = e;
  }
}
void load();

const step = (by: number) => {
  const item = draft.value!;
  const size = quantityStep(item.unit);
  item.quantity = Math.max(1, item.quantity === 1 && by > 0 && size > 1 ? size : item.quantity + by * size);
};

const back = () => (window.history.state?.back ? router.back() : router.replace(up));

async function run(action: () => Promise<unknown>, after: () => void = back): Promise<void> {
  if (busy.value) return;
  busy.value = true;
  try {
    await action();
    after();
  } catch (e) {
    showError(e, 'changeFailed');
  } finally {
    busy.value = false;
  }
}

/** Отметку «куплено» мог поменять другой участник, а PUT перезаписывает всё. */
const save = () =>
  run(async () => {
    const { checked } = await pora.item(props.id);
    await pora.changeItem(props.id, itemBody({ ...draft.value!, name: draft.value!.name.trim(), checked }));
  });

const toggle = () =>
  run(async () => {
    const checked = !saved.value!.checked;
    await pora.setBought(props.id, checked);
    if (checked) usage.record('bought', { bought: saved.value!.name });
  });

async function remove(): Promise<void> {
  if (prefs.confirmDelete) {
    const answer = await ask({ title: t('deleteItemTitle'), body: t('deleteItemBody'), action: t('delete'), canSkip: true });
    if (!answer.ok) return;
    if (answer.skip) prefs.confirmDelete = false;
  }
  await run(async () => {
    await pora.deleteItem(props.id);
    usage.record('deleted');
  });
}
</script>

<template>
  <div class="page narrow">
    <PageHeader :up="up" />
    <div v-if="error" class="stack center">
      <ClipArt clip="error" />
      <p class="muted">{{ error instanceof ApiError && [400, 403, 404].includes(error.status) ? t('notFound') : t('errorDuringLoading') }}</p>
      <button class="btn" type="button" @click="load">{{ t('retry') }}</button>
    </div>
    <div v-else-if="!draft" class="spinner" role="status" />
    <form v-else class="stack item" @submit.prevent="changed ? save() : toggle()">
      <div class="art" :style="{ '--tile': kind.tint }"><ProductArt :key="kind.art" :art="kind.art" /></div>
      <div>
        <input v-model="draft.name" class="name" maxlength="100" required :aria-label="t('productName')" />
        <p v-if="draft['added-by'] && personName(draft['added-by'])" class="small muted center">{{ t('addedByName', { name: personName(draft['added-by']) }) }}</p>
      </div>
      <div class="stepper">
        <button class="icon-btn soft" type="button" :disabled="draft.quantity <= 1" :aria-label="t('decrease')" @click="step(-1)"><PhMinus :size="24" /></button>
        <output aria-live="polite">{{ draft.quantity }} {{ unitName(draft.unit) }}</output>
        <button class="icon-btn soft" type="button" :aria-label="t('increase')" @click="step(1)"><PhPlus :size="24" /></button>
      </div>
      <ChipSelect v-model="draft.unit" :label="t('unit')" :options="defaults.units" :format="unitName" :max="12" />
      <div class="rows">
        <label class="line"><span class="grow">{{ t('urgent') }}</span><input v-model="draft.urgent" class="switch" type="checkbox" role="switch" /></label>
        <label class="line"><span class="grow">{{ t('itemRemind') }}</span><input v-model="remind" class="switch" type="checkbox" role="switch" /></label>
        <div v-if="remind" class="line days">
          <span id="every">{{ t('remindEvery') }}, {{ t('days') }}</span>
          <div class="wrap" role="group" aria-labelledby="every">
            <button v-for="day in days" :key="day" class="chip" type="button" :aria-pressed="draft['remind-every-days'] === day" @click="draft['remind-every-days'] = day">{{ day }}</button>
          </div>
        </div>
      </div>
      <ChipSelect v-model="draft.section" :label="t('section')" :options="defaults.sections" :format="sectionName" :max="40" />
      <div class="rows">
        <button v-if="groups.find(list)?.familyId" class="line" type="button" @click="notifying = true">{{ t('notifyAboutItem') }}</button>
        <button class="line danger" type="button" :disabled="busy" @click="remove">{{ t('itemDetailDelete') }}</button>
      </div>
      <div class="bar"><button class="btn primary block main" :disabled="busy || !draft.name.trim()">{{ changed ? t('save') : saved!.checked ? t('returnToList') : t('itemDetailMarkBought') }}</button></div>
    </form>
  </div>
  <NotifySheet v-if="notifying" :item="id" :name="saved!.name" :people="people" @close="notifying = false" />
</template>

<style scoped>
.item { gap: 24px; }
.art { display: grid; place-items: center; justify-self: center; width: 168px; height: 168px; border-radius: 32px; background: color-mix(in srgb, var(--tile) var(--tint-share), #000); transition: background-color 0.35s; }
.art img { width: 124px; animation: pop-in 0.5s var(--ease-spring) backwards; }
.name { width: 100%; padding: 4px; border: 0; border-radius: 12px; background: none; font-size: 1.75rem; font-weight: 700; text-align: center; }
.name:hover { background: var(--surface); }
.stepper { display: flex; align-items: center; justify-content: center; gap: 20px; }
.stepper .icon-btn { width: 56px; height: 56px; }
.stepper output { min-width: 110px; text-align: center; font-size: 1.5rem; font-weight: 500; }
.days { flex-wrap: wrap; }
.days .chip { min-width: 44px; background: var(--bg); }
.days .chip[aria-pressed='true'] { background: var(--ink); }
.bar { position: sticky; bottom: calc(72px + env(safe-area-inset-bottom)); margin: 0 -20px -32px; padding: 12px 20px; background: var(--bg); }
@media (min-width: 900px) { .bar { bottom: 0; padding-bottom: 24px; } }
</style>
