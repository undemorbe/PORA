<script setup lang="ts">
import qrcode from 'qrcode-generator';
import { computed, ref } from 'vue';
import { pora } from '../api/pora';
import { t } from '../i18n';
import AppSheet from './AppSheet.vue';
import { errorText, showToast } from './feedback';

const props = defineProps<{ family: string }>();
defineEmits<{ close: [] }>();
const link = ref<{ 'link-code': string; 'link-url': string } | null>(null);
const error = ref('');

/** QR-код одним SVG-контуром. */
const qr = computed(() => {
  if (!link.value) return null;
  const code = qrcode(0, 'M');
  code.addData(link.value['link-url']);
  code.make();
  const size = code.getModuleCount();
  let path = '';
  for (let y = 0; y < size; y++) for (let x = 0; x < size; x++) if (code.isDark(y, x)) path += `M${x} ${y}h1v1h-1z`;
  return { size, path };
});

async function load(): Promise<void> {
  error.value = '';
  try {
    link.value = await pora.inviteLink(props.family);
  } catch (e) {
    error.value = errorText(e);
  }
}

async function copy(text: string): Promise<void> {
  try {
    await navigator.clipboard.writeText(text);
    showToast(t('householdCopyCode'));
  } catch {
    showToast(text);
  }
}

async function share(): Promise<void> {
  const url = link.value!['link-url'];
  if (!navigator.share) return copy(url);
  await navigator.share({ url }).catch((e: Error) => (e.name === 'AbortError' ? undefined : copy(url)));
}
void load();
</script>

<template>
  <AppSheet :title="t('householdInviteTitle')" @close="$emit('close')">
    <p class="muted">{{ t('householdInviteDescription') }}</p>
    <div v-if="error" class="stack">
      <p class="danger" role="alert">{{ error }}</p>
      <button class="btn" type="button" @click="load">{{ t('retry') }}</button>
    </div>
    <div v-else-if="!link || !qr" class="spinner" role="status" />
    <template v-else>
      <svg class="qr" :viewBox="`-3 -3 ${qr.size + 6} ${qr.size + 6}`" role="img" aria-label="QR" shape-rendering="crispEdges"><path :d="qr.path" /></svg>
      <div class="card row">
        <span class="grow"><span class="small muted">{{ t('householdInviteCodeLabel') }}</span><br /><b class="code">{{ link['link-code'] }}</b></span>
        <button class="btn text" type="button" @click="copy(link['link-code'])">{{ t('householdCopyPill') }}</button>
      </div>
      <button class="btn primary" type="button" @click="share">{{ t('householdShareLink') }}</button>
    </template>
  </AppSheet>
</template>

<style scoped>
.qr { width: 220px; margin: 0 auto; border-radius: 16px; background: #fff; fill: #191919; }
.code { font-size: 1.125rem; overflow-wrap: anywhere; user-select: all; }
</style>
