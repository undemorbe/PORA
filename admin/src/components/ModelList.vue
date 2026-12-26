<script setup lang="ts">
import { ref } from 'vue';

/** Список ID моделей: порядок — порядок использования. */
const props = defineProps<{ label: string; list: string; suffix?: string }>();
const models = defineModel<string[]>({ required: true });

const draft = ref('');
const problem = ref('');

function add() {
  const id = draft.value.trim();
  if (!id) return;
  problem.value = '';
  if (models.value.includes(id)) {
    problem.value = 'Модель уже в списке';
  } else if (props.suffix && !id.endsWith(props.suffix)) {
    problem.value = `Подходят только модели с ${props.suffix} на конце`;
  } else {
    models.value = [...models.value, id];
    draft.value = '';
  }
}
</script>

<template>
  <div class="field">
    <span>{{ label }}</span>
    <ul v-if="models.length" class="chips model-list">
      <li v-for="id in models" :key="id">
        <button
          type="button"
          class="chip"
          :aria-label="`Убрать ${id}`"
          @click="models = models.filter((item) => item !== id)"
        >
          {{ id }} ×
        </button>
      </li>
    </ul>
    <div class="form-row">
      <input
        v-model="draft"
        class="input"
        :list="list"
        :aria-label="`${label}: новая модель`"
        placeholder="vendor/model"
        spellcheck="false"
        @keydown.enter.prevent="add"
      />
      <button type="button" class="btn" :disabled="!draft.trim()" @click="add">Добавить</button>
    </div>
    <p v-if="problem" class="error-text" role="alert">{{ problem }}</p>
  </div>
</template>
