<script setup lang="ts">
/** Кнопка «…» со списком действий. */
import { PhDotsThree } from '@phosphor-icons/vue';
import { nextTick, onBeforeUnmount, ref } from 'vue';

defineProps<{ label: string; items: { label: string; danger?: boolean; disabled?: boolean; run: () => unknown }[] }>();
const open = ref(false);
const root = ref<HTMLElement>();

const outside = (e: Event) => {
  if (!root.value?.contains(e.target as Node)) close();
};
function close(): void {
  open.value = false;
  document.removeEventListener('pointerdown', outside);
}
async function toggle(): Promise<void> {
  if (open.value) return close();
  open.value = true;
  document.addEventListener('pointerdown', outside);
  await nextTick();
  root.value?.querySelector<HTMLElement>('[role=menuitem]:not(:disabled)')?.focus();
}
function escape(): void {
  if (!open.value) return;
  close();
  root.value?.querySelector('button')?.focus();
}
function move(step: number): void {
  const items = [...(root.value?.querySelectorAll<HTMLElement>('[role=menuitem]:not(:disabled)') ?? [])];
  items[(items.indexOf(document.activeElement as HTMLElement) + step + items.length) % items.length]?.focus();
}
onBeforeUnmount(close);
</script>

<template>
  <div ref="root" class="menu" @keydown.esc.stop="escape" @keydown.down.prevent="move(1)" @keydown.up.prevent="move(-1)">
    <button class="icon-btn" type="button" aria-haspopup="menu" :aria-expanded="open" :aria-label="label" @click="toggle">
      <PhDotsThree :size="26" weight="bold" />
    </button>
    <div v-if="open" class="list" role="menu">
      <button v-for="item in items" :key="item.label" class="item" :class="{ danger: item.danger }" :disabled="item.disabled" type="button" role="menuitem" @click="close(); item.run()">
        {{ item.label }}
      </button>
    </div>
  </div>
</template>

<style scoped>
.menu { position: relative; flex: none; }
.list { position: absolute; z-index: 10; top: 100%; right: 0; width: max-content; min-width: 180px; max-width: 260px; padding: 6px; border: 1px solid var(--border); border-radius: 16px; background: var(--bg); transform-origin: top right; animation: menu-in 0.2s var(--ease-out); }
@keyframes menu-in { from { opacity: 0; transform: scale(0.9) translateY(-6px); } }
.item { display: block; width: 100%; min-height: 44px; padding: 8px 12px; border-radius: 11px; text-align: left; }
@media (hover: hover) { .item:not(:disabled):hover { background: var(--surface); } }
</style>
