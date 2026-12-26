<script setup lang="ts">
/** Картинка товара: та же, что в приложении. */
import { computed } from 'vue';
import { matchProduct } from '../domain/core';

const props = defineProps<{ name?: string; art?: string }>();
const files = import.meta.glob<string>('../generated/products/*.webp', { eager: true, query: '?url', import: 'default' });
const src = computed(() => files[`../generated/products/${props.art ?? matchProduct(props.name ?? '').art}.webp`]);
</script>

<template><img :src="src" alt="" width="512" height="512" decoding="async" draggable="false" /></template>

<style scoped>img { height: auto; }</style>
