<script setup lang="ts">
import { computed, ref, watch } from 'vue';
import { adminApi } from '../api/endpoints';
import type { AdminAiSettings, AiCatalogModel } from '../api/types';
import { AI_ALIAS_LABELS } from '../lib/labels';
import { errorText } from '../query';

/** Выбор модели для одного вида запросов. */
const props = defineProps<{ setting: AdminAiSettings['models'][number]; catalog: AiCatalogModel[] }>();
const emit = defineEmits<{ saved: [settings: AdminAiSettings] }>();

const model = ref(props.setting.model);
const busy = ref(false);
const saved = ref(false);
const error = ref('');
watch(() => props.setting.model, (value) => (model.value = value));

const picked = computed(() => props.catalog.find((item) => item.id === model.value.trim()));
const price = computed(() => {
  if (!picked.value) return '';
  const perMillion = (raw: string) => `$${+(Number(raw) * 1e6).toFixed(2)}`;
  const { 'prompt-price': input, 'completion-price': output } = picked.value;
  if (Number(input) === 0 && Number(output) === 0) return 'Бесплатная';
  return `${perMillion(input)} вход, ${perMillion(output)} выход за 1 млн токенов`;
});

async function save(value: string) {
  busy.value = true;
  saved.value = false;
  error.value = '';
  try {
    emit('saved', await adminApi.setAiModel(props.setting.alias, value));
    saved.value = true;
  } catch (e) {
    error.value = errorText(e);
  } finally {
    busy.value = false;
  }
}
</script>

<template>
  <form class="model-form" @submit.prevent="save(model.trim())">
    <label class="field">
      <span>{{ AI_ALIAS_LABELS[setting.alias] ?? setting.alias }}</span>
      <input v-model="model" class="input" list="ai-models" required spellcheck="false" @input="saved = false" />
    </label>
    <p class="muted">
      {{ picked ? price : catalog.length ? 'Такой модели нет в OpenRouter' : `Сейчас: ${setting.model || 'не задана'}` }}
    </p>
    <div class="chips">
      <button type="submit" class="btn btn-primary" :disabled="busy || !picked || picked.id === setting.model">
        Сменить модель
      </button>
      <button v-if="setting.model !== setting.default" type="button" class="btn" :disabled="busy" @click="save('')">
        Вернуть {{ setting.default || 'исходную' }}
      </button>
    </div>
    <p v-if="saved" class="success-text" role="status">Модель изменена</p>
    <p v-if="error" class="error-text" role="alert">{{ error }}</p>
  </form>
</template>
