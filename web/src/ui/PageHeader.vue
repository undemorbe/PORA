<script setup lang="ts">
import { PhCaretLeft } from '@phosphor-icons/vue';
import { useRouter, type RouteLocationRaw } from 'vue-router';
import { t } from '../i18n';

const props = defineProps<{ title?: string; up: RouteLocationRaw }>();
const router = useRouter();
/** Назад по истории сайта; если страницу открыли по ссылке — на уровень выше. */
const back = () => (window.history.state?.back ? router.back() : router.replace(props.up));
</script>

<template>
  <header class="head">
    <button class="icon-btn" type="button" :aria-label="t('back')" @click="back"><PhCaretLeft :size="26" /></button>
    <h1 v-if="title" class="grow">{{ title }}</h1>
    <span v-else class="grow" />
    <slot />
  </header>
</template>

<style scoped>
.head { display: flex; align-items: center; gap: 8px; margin: -8px -10px 16px; }
h1 { font-size: 1.75rem; }
</style>
