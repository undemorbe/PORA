<script setup lang="ts">
import { ref, watch } from 'vue';
import { localImage } from '../api/pora';
import type { Person } from '../api/types';
import { personName } from '../domain/shopping';

const props = withDefaults(defineProps<{ person: Person | null; size?: number }>(), { size: 44 });
const broken = ref(false);
watch(() => props.person?.['image-url'], () => (broken.value = false));
</script>

<template>
  <span class="avatar" :style="{ width: `${size}px`, height: `${size}px`, fontSize: `${size * 0.42}px` }" aria-hidden="true">
    <img v-if="localImage(person?.['image-url']) && !broken" :src="localImage(person?.['image-url'])" alt="" @error="broken = true" />
    <template v-else>{{ person ? [...personName(person)][0]?.toUpperCase() : '' }}</template>
  </span>
</template>

<style scoped>
.avatar { display: grid; place-items: center; flex: none; overflow: hidden; border-radius: 50%; background: var(--primary-tint); color: var(--primary-dark); font-weight: 500; }
img { width: 100%; height: 100%; object-fit: cover; }
</style>
