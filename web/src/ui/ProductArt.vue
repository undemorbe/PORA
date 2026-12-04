<script setup lang="ts">
/** Картинка товара: та же, что в приложении. */
import { computed } from 'vue';
import { matchProduct } from '../domain/core';

const props = defineProps<{ name?: string; art?: string }>();
const files = import.meta.glob<string>('../generated/products/*.svg', { eager: true, query: '?url', import: 'default' });
const src = computed(() => files[`../generated/products/${props.art ?? matchProduct(props.name ?? '').art}.svg`]);
</script>

<template><img :src="src" alt="" draggable="false" /></template>
