<script setup lang="ts">
/** Подпись под картиной, как в музее. */
import { useContent } from '../content';

defineProps<{ text: string }>();
const content = useContent();
</script>

<template>
  <p class="plaque"><span>{{ content?.landing.inspired }}</span>{{ text }}</p>
</template>

<style scoped>
.plaque { justify-self: start; display: grid; width: fit-content; padding: 10px 14px; border: 1px solid #d9cfb4; border-radius: 4px; background: #fffbef; color: #191919; font-size: 0.875rem; font-weight: 500; line-height: 1.35; }
span { color: #5f5a4b; font-weight: 400; }
</style>
