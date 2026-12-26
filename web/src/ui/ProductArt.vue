<script setup lang="ts">
/** Картинка товара: та же, что в приложении. */
import { computed, watchEffect } from 'vue';
import { matchProduct } from '../domain/core';
import { requestIcon } from '../domain/productIcons';

const props = defineProps<{ name?: string; art?: string }>();
const files = import.meta.glob<string>('../generated/products/*.webp', { eager: true, query: '?url', import: 'default' });
const src = computed(() => files[`../generated/products/${props.art ?? matchProduct(props.name ?? '').art}.webp`]);
watchEffect(() => {
  if (props.name) requestIcon(props.name);
});
</script>

<template><img :src="src" alt="" width="512" height="512" decoding="async" draggable="false" /></template>

<style scoped>img { height: auto; }</style>
