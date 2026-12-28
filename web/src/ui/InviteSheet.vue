<script setup lang="ts">
import qrcode from 'qrcode-generator';
import { computed, ref } from 'vue';
import { pora } from '../api/pora';
import { t } from '../i18n';
import AppSheet from './AppSheet.vue';
import ProductArt from './ProductArt.vue';
import ErrorBlock from './ErrorBlock.vue';
import { failureText, type Failure } from './failure';
import { showToast } from './feedback';

const props = defineProps<{ family: string }>();
defineEmits<{ close: [] }>();
const link = ref<{ 'link-code': string; 'link-url': string } | null>(null);
const error = ref<Failure | null>(null);

/** Продукты по углам: заходят только на пустое поле вокруг кода. */
const CORNERS = ['banana', 'milk', 'bread', 'tomato'];
/** Сторона «глаза» и доля пустого центра под картинку. */
const EYE = 7;
const HOLE = 0.24;

/** Точки кода одним SVG-контуром; «глаза» и картинку рисует шаблон. */
const qr = computed(() => {
  if (!link.value) return null;
  const code = qrcode(0, 'Q');
  code.addData(link.value['link-url']);
  code.make();
  const size = code.getModuleCount();
  let path = '';
  const mid = (size - 1) / 2;
  const far = size - EYE;
  const isEye = (x: number, y: number) => (x < EYE && (y < EYE || y >= far)) || (y < EYE && x >= far);
  const inHole = (x: number, y: number) => Math.max(Math.abs(x - mid), Math.abs(y - mid)) < (size * HOLE) / 2;
  for (let y = 0; y < size; y++) {
    for (let x = 0; x < size; x++) {
      if (!code.isDark(y, x) || isEye(x, y) || inHole(x, y)) continue;
      path += `M${x + 0.02} ${y + 0.5}a.48 .48 0 1 0 .96 0a.48 .48 0 1 0 -.96 0`;
    }
  }
  const eyes = [[0, 0], [far, 0], [0, far]] as const;
  return { size, path, eyes };
});

async function load(): Promise<void> {
  error.value = null;
  try {
    link.value = await pora.inviteLink(props.family);
  } catch (e) {
    error.value = failureText(e, 'errorInviteCode');
  }
}

async function copy(text: string): Promise<void> {
  try {
    await navigator.clipboard.writeText(text);
    showToast(t('householdCopyCode'), 'success');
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
    <ErrorBlock v-if="error" :failure="error" :retry="load" />
    <div v-else-if="!link || !qr" class="spinner" role="status" />
    <template v-else>
      <div class="frame">
        <div class="plate">
          <svg class="qr" :viewBox="`-4 -4 ${qr.size + 8} ${qr.size + 8}`" role="img" aria-label="QR">
            <path :d="qr.path" />
            <g v-for="[x, y] in qr.eyes" :key="`${x}-${y}`" :transform="`translate(${x} ${y})`">
              <rect class="ring" x=".5" y=".5" width="6" height="6" rx="1.7" />
              <rect class="core" x="2" y="2" width="3" height="3" rx="1" />
            </g>
          </svg>
          <ProductArt class="logo" art="bag" />
        </div>
        <ProductArt v-for="art in CORNERS" :key="art" :class="['corner', art]" :art="art" />
      </div>
      <div class="card row">
        <span class="grow"><span class="small muted">{{ t('householdInviteCodeLabel') }}</span><br /><b class="code">{{ link['link-code'] }}</b></span>
        <button class="btn text" type="button" @click="copy(link['link-code'])">{{ t('householdCopyPill') }}</button>
      </div>
      <button class="btn primary" type="button" @click="share">{{ t('householdShareLink') }}</button>
    </template>
  </AppSheet>
</template>

<style scoped>
.frame { position: relative; display: grid; place-items: center; width: 264px; aspect-ratio: 1; margin: 12px auto; border-radius: 24px; background: var(--primary-tint); }
/* Белая подложка и тёмные точки в обеих темах — иначе камера код не считает. */
.plate { position: relative; display: grid; place-items: center; width: 228px; aspect-ratio: 1; border-radius: 24px; background: #fff; }
.qr { width: 100%; fill: #191919; }
.ring { fill: none; stroke: #d43d1f; }
.core { fill: #d43d1f; }
.logo { position: absolute; width: 46px; }
.corner { position: absolute; width: 48px; rotate: var(--turn); animation: pop .36s cubic-bezier(.34, 1.56, .64, 1) backwards; }
.banana { top: -12px; left: -12px; --turn: -11deg; }
.milk { top: -12px; right: -12px; --turn: 11deg; animation-delay: .09s; }
.bread { bottom: -12px; left: -12px; --turn: 9deg; animation-delay: .18s; }
.tomato { right: -12px; bottom: -12px; --turn: -9deg; animation-delay: .27s; }
@keyframes pop { from { scale: 0; } }
@media (prefers-reduced-motion: reduce) { .corner { animation: none; } }
.code { font-size: 1.125rem; overflow-wrap: anywhere; user-select: all; }
</style>
