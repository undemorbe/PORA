<script setup lang="ts">
import { ref } from 'vue';
import { useRouter } from 'vue-router';
import { track } from '../api/events';
import { addIngredients } from '../domain/addItems';
import { scrapeRecipe, type Ingredient, type Recipe } from '../domain/assistant';
import { locale, t } from '../i18n';
import { useSession } from '../stores/session';
import { useUsage } from '../stores/usage';
import ErrorBlock from '../ui/ErrorBlock.vue';
import { failureText, loadFailure, recipeFailure, type Failure } from '../ui/failure';
import { showFailure, showToast } from '../ui/feedback';
import IngredientPicker from '../ui/IngredientPicker.vue';
import PageHeader from '../ui/PageHeader.vue';
import { vFocus } from '../ui/focus';

const props = defineProps<{ id: string }>();
const router = useRouter();
const session = useSession();
/** Доступ проверен: импорт входит в Premium. */
const ready = ref(false);
const blocked = ref<Failure | null>(null);
const url = ref('');
const recipe = ref<Recipe | null>(null);
const error = ref<Failure | null>(null);
const busy = ref(false);
const up = { name: 'ListRoute', params: { id: props.id } };

async function open(): Promise<void> {
  blocked.value = null;
  try {
    if (!(await session.hasPremium())) {
      await router.replace({ name: 'PremiumRoute', query: { from: 'recipe_import' } });
      return;
    }
    ready.value = true;
  } catch (e) {
    blocked.value = loadFailure(e);
  }
}
void open();

async function parse(): Promise<void> {
  busy.value = true;
  error.value = null;
  recipe.value = null;
  try {
    const link = url.value.trim();
    const result = await scrapeRecipe(link, locale.value);
    if (result.recipe) {
      recipe.value = result.recipe;
      useUsage().record('recipes');
      track('recipe_import', { source: /youtu\.?be/i.test(link) ? 'youtube' : 'web' });
    } else error.value = recipeFailure(result.error ?? 'noIngredients', result.cause);
  } catch (e) {
    error.value = failureText(e, 'errorDuringLoading');
  } finally {
    busy.value = false;
  }
}

async function add(ingredients: Ingredient[]): Promise<void> {
  busy.value = true;
  const { added, failure } = await addIngredients(props.id, ingredients);
  busy.value = false;
  if (failure) showFailure(failure);
  else showToast(t('predictionsAdded'), 'success');
  if (added) await router.replace(up);
}
</script>

<template>
  <div class="page narrow stack folds">
    <PageHeader :up="up" :title="t('recipeImportTitle')" />
    <ErrorBlock v-if="blocked" page :failure="blocked" :retry="open" />
    <div v-else-if="!ready" class="spinner" role="status" />
    <template v-else>
      <form class="stack" @submit.prevent="parse">
        <input v-model="url" class="field" inputmode="url" maxlength="2048" autocomplete="off" v-focus placeholder="https://" :aria-label="t('recipeImportTitle')" />
        <button class="btn" :class="{ primary: !recipe }" :disabled="busy || !url.trim()">{{ t('recipeParseButton') }}</button>
      </form>
      <ErrorBlock :failure="error" />
      <div v-if="busy && !recipe" class="spinner" role="status" />
      <template v-if="recipe">
        <h2>{{ recipe.title || t('recipeIngredients') }}</h2>
        <IngredientPicker :ingredients="recipe.ingredients" :busy="busy" @add="add" />
      </template>
      <p v-else-if="!busy && !error" class="muted">{{ t('recipeEmptyHint') }}</p>
    </template>
  </div>
</template>
