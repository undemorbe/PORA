<script setup lang="ts">
/** Имя и фото: после первого входа и в настройках. */
import { computed, onBeforeUnmount, ref } from 'vue';
import { useRoute, useRouter } from 'vue-router';
import { pora } from '../api/pora';
import { shrinkPhoto } from '../domain/photo';
import { t } from '../i18n';
import { nextPath } from '../router';
import { useSession } from '../stores/session';
import ErrorBlock from '../ui/ErrorBlock.vue';
import { failureText, note, type Failure } from '../ui/failure';
import PageHeader from '../ui/PageHeader.vue';
import PersonAvatar from '../ui/PersonAvatar.vue';
import { vFocus } from '../ui/focus';

const props = defineProps<{ editing?: boolean }>();
const session = useSession();
const route = useRoute();
const router = useRouter();
const name = ref(props.editing ? (session.me?.name ?? '') : '');
const photo = ref<Blob | null>(null);
const preview = ref('');
const error = ref<Failure | null>(null);
const busy = ref(false);
if (props.editing && !session.me) void session.loadMe().then(() => (name.value ||= session.me?.name ?? ''), () => undefined);
onBeforeUnmount(() => URL.revokeObjectURL(preview.value));

const ready = computed(() => !!name.value.trim() && (!props.editing || !!photo.value || name.value.trim() !== session.me?.name));

async function pick(event: Event): Promise<void> {
  const file = (event.target as HTMLInputElement).files?.[0];
  if (!file) return;
  try {
    photo.value = await shrinkPhoto(file);
    URL.revokeObjectURL(preview.value);
    preview.value = URL.createObjectURL(photo.value);
    error.value = null;
  } catch {
    error.value = { title: t('photoFailed'), hint: t('photoFailedHint') };
  }
}

async function finish(): Promise<void> {
  if (props.editing) await router.replace('/settings');
  else {
    session.start();
    await router.replace(nextPath(route));
  }
}

async function save(): Promise<void> {
  if (!name.value.trim()) {
    error.value = note('userCreateProfileNameRequired');
    return;
  }
  busy.value = true;
  error.value = null;
  try {
    if (name.value.trim() !== session.me?.name) await pora.updateMe({ name: name.value.trim() });
    if (photo.value) await pora.saveImage(photo.value);
    if (props.editing) await session.loadMe().catch(() => undefined);
    await finish();
  } catch (e) {
    error.value = failureText(e, 'changeFailed');
  } finally {
    busy.value = false;
  }
}
</script>

<template>
  <div class="page narrow" :class="{ welcome: !editing }">
    <PageHeader v-if="editing" up="/settings" :title="t('navProfile')" />
    <form class="stack folds" @submit.prevent="save">
      <div v-if="!editing"><h1>{{ t('userCreateProfileTitle') }}</h1><p class="muted">{{ t('userCreateProfileSubtitle') }}</p></div>
      <label class="photo">
        <img v-if="preview" :src="preview" alt="" />
        <PersonAvatar v-else :person="session.me ?? { id: '', name: name || '+' }" :size="104" />
        <span class="btn text">{{ t('photo') }}</span>
        <input class="sr-only" type="file" accept="image/*" @change="pick" />
      </label>
      <input v-model="name" class="field" maxlength="60" autocomplete="name" :placeholder="t('userCreateProfileNameHint')" :aria-label="t('userCreateProfileNameHint')" v-focus="!editing" />
      <ErrorBlock :failure="error" />
      <button class="btn primary" :disabled="busy || !ready">{{ editing ? t('save') : t('userCreateProfileNext') }}</button>
      <button v-if="!editing" class="btn text" type="button" :disabled="busy" @click="finish">{{ t('userCreateProfileSkip') }}</button>
    </form>
  </div>
</template>

<style scoped>
.welcome { max-width: 440px; min-height: 100dvh; padding-top: clamp(32px, 14dvh, 140px); }
.photo { display: grid; justify-items: center; justify-self: center; cursor: pointer; }
.photo img { width: 104px; height: 104px; border-radius: 50%; object-fit: cover; }
.photo:focus-within .btn { outline: 3px solid var(--primary); }
h1 { margin-bottom: 8px; }
</style>
