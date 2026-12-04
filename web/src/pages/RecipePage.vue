<script setup lang="ts">
import { ref } from 'vue';
import { useRouter } from 'vue-router';
import { track } from '../api/events';
import { addIngredients } from '../domain/addItems';
import { scrapeRecipe, type Ingredient, type Recipe, type RecipeError } from '../domain/assistant';
import { locale, t, type MessageKey } from '../i18n';
import { useUsage } from '../stores/usage';
import { errorText, showToast } from '../ui/feedback';
import IngredientPicker from '../ui/IngredientPicker.vue';
import PageHeader from '../ui/PageHeader.vue';
import { vFocus } from '../ui/focus';

const props = defineProps<{ id: string }>();
const router = useRouter();
const url = ref('');
const recipe = ref<Recipe | null>(null);
const error = ref('');
const busy = ref(false);
const up = { name: 'ListRoute', params: { id: props.id } };
const messages: Record<RecipeError, MessageKey> = {
  invalidUrl: 'recipeInvalidUrl', http: 'errorDuringLoading', noIngredients: 'recipeNotFound', youtube: 'recipeNotFound',
};

async function parse(): Promise<void> {
  busy.value = true;
  error.value = '';
  recipe.value = null;
  try {
    const link = url.value.trim();
    const result = await scrapeRecipe(link, locale.value);
    if (result.recipe) {
      recipe.value = result.recipe;
      useUsage().record('recipes');
      track('recipe_import', { source: /youtu\.?be/i.test(link) ? 'youtube' : 'web' });
    } else error.value = t(messages[result.error ?? 'noIngredients']);
  } catch (e) {
    error.value = errorText(e, 'errorDuringLoading');
  } finally {
    busy.value = false;
  }
}

async function add(ingredients: Ingredient[]): Promise<void> {
  busy.value = true;
  const failed = await addIngredients(props.id, ingredients);
  busy.value = false;
  if (failed === ingredients.length) error.value = t('quickAddFailed');
  else {
    showToast(t(failed ? 'quickAddFailed' : 'predictionsAdded'));
    await router.replace(up);
  }
}
</script>

<template>
  <div class="page narrow stack">
    <PageHeader :up="up" :title="t('recipeImportTitle')" />
    <form class="stack" @submit.prevent="parse">
      <input v-model="url" class="field" inputmode="url" autocomplete="off" v-focus placeholder="https://" :aria-label="t('recipeImportTitle')" />
      <button class="btn" :class="{ primary: !recipe }" :disabled="busy || !url.trim()">{{ t('recipeParseButton') }}</button>
    </form>
    <p v-if="error" class="danger" role="alert">{{ error }}</p>
    <div v-if="busy && !recipe" class="spinner" role="status" />
    <template v-if="recipe">
      <h2>{{ recipe.title || t('recipeIngredients') }}</h2>
      <IngredientPicker :ingredients="recipe.ingredients" :busy="busy" @add="add" />
    </template>
    <p v-else-if="!busy && !error" class="muted">{{ t('recipeEmptyHint') }}</p>
  </div>
</template>
