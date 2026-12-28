<script setup lang="ts">
/** Плавно раздвигает место под содержимое, чтобы соседи не прыгали. Родителю нужен класс `folds`; его отступ — `--fold-gap`. */
defineProps<{ open: boolean }>();
</script>

<template>
  <Transition name="fold"><div v-if="open" class="fold"><div class="inner"><slot /></div></div></Transition>
</template>

<style scoped>
.fold { display: grid; grid-template-rows: 1fr; }
.inner { min-width: 0; min-height: 0; }
.fold-enter-active, .fold-leave-active { transition: grid-template-rows 0.32s var(--ease-out), margin-top 0.32s var(--ease-out), opacity 0.24s ease-out; }
.fold-enter-active .inner, .fold-leave-active .inner { overflow: hidden; }
.fold-enter-from, .fold-leave-to { grid-template-rows: 0fr; margin-top: calc(-1 * var(--fold-gap, 16px)); opacity: 0; }
</style>
