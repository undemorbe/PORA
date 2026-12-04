<script setup lang="ts">
/** Ингредиенты рецепта с галочками. */
import { computed, ref } from 'vue';
import type { Ingredient } from '../domain/assistant';
import { quantityText, t } from '../i18n';

const props = defineProps<{ ingredients: Ingredient[]; busy: boolean }>();
const emit = defineEmits<{ add: [ingredients: Ingredient[]] }>();
const picked = ref(props.ingredients.map(() => true));
const chosen = computed(() => props.ingredients.filter((_, i) => picked.value[i]));
const detail = (i: Ingredient) => [i.quantity || i.unit ? [i.quantity, i.unit].filter(Boolean).join(' ') : quantityText(i.shopping.quantity, i.shopping.unit), i.note].filter(Boolean).join(', ');
</script>

<template>
  <ul class="rows">
    <li v-for="(ingredient, i) in ingredients" :key="i">
      <label class="line">
        <input v-model="picked[i]" type="checkbox" />
        <span class="grow">{{ ingredient.name }}<br /><span class="small muted">{{ detail(ingredient) }}</span></span>
      </label>
    </li>
  </ul>
  <button class="btn primary" type="button" :disabled="busy || !chosen.length" @click="emit('add', chosen)">{{ t('recipeAddToListCta', { count: chosen.length }) }}</button>
</template>

<style scoped>
input { width: 24px; height: 24px; margin: 0; accent-color: var(--primary); }
label { cursor: pointer; overflow-wrap: anywhere; }
</style>
