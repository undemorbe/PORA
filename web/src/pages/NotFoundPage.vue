<script setup lang="ts">
import { t } from '../i18n';
import ClipArt from '../ui/ClipArt.vue';
</script>

<template>
  <div class="page narrow stack center">
    <ClipArt clip="search" :size="220" />
    <h1>{{ t('pageMissing') }}</h1>
    <RouterLink class="btn primary" to="/">{{ t('navList') }}</RouterLink>
  </div>
</template>
