<script setup lang="ts">
import { computed, ref, watch } from 'vue';
import { adminApi } from '../api/endpoints';
import type { AdminAiSettings, AiCatalogModel, AiModelSetting } from '../api/types';
import { AI_ALIAS_LABELS, AI_EFFORT_LABELS } from '../lib/labels';
import { useAction } from '../query';
import ModelList from './ModelList.vue';

/** Модели для одного вида запросов: основная, запасные и бесплатные. */
const props = defineProps<{ setting: AiModelSetting; catalog: AiCatalogModel[] }>();
const emit = defineEmits<{ saved: [settings: AdminAiSettings] }>();

const form = ref(copy(props.setting));
const action = useAction();
watch(() => props.setting, (setting) => (form.value = copy(setting)));

function copy({ model, fallbacks, free, 'free-every': every, rotate, effort }: AiModelSetting) {
  return { model, fallbacks: [...fallbacks], free: [...free], every: every as number | '', rotate, effort };
}

/** Decider-модели живут в отдельном API, в каталоге чат-моделей их нет. */
const isDecider = computed(() => props.setting.alias === 'pora-icons');
const picked = computed(() => props.catalog.find((item) => item.id === form.value.model.trim()));
const unknown = computed(
  () =>
    !isDecider.value &&
    props.catalog.length > 0 &&
    !picked.value &&
    form.value.model.trim() !== props.setting.model,
);
const hint = computed(() => {
  if (unknown.value) return 'Такой модели нет в OpenRouter';
  if (!picked.value) return isDecider.value ? 'Decider-модель: выбирает картинку и раздел магазина незнакомому товару' : '';
  const perMillion = (raw: string) => `$${+(Number(raw) * 1e6).toFixed(3)}`;
  const { 'prompt-price': input, 'completion-price': output } = picked.value;
  if (Number(input) === 0 && Number(output) === 0) return 'Бесплатная';
  return `${perMillion(input)} вход, ${perMillion(output)} выход за 1 млн токенов`;
});

const save = () =>
  action.run(async () => {
    const { model, fallbacks, free, every, rotate, effort } = form.value;
    emit(
      'saved',
      await adminApi.setAiRoute(props.setting.alias, {
        // Пустая строка — модель из настроек сервера, даже если потом она там сменится
        model: model.trim() === props.setting.default ? '' : model.trim(),
        fallbacks,
        free,
        'free-every': Number(every),
        rotate,
        effort,
      }),
    );
  });
</script>

<template>
  <form class="model-form" @submit.prevent="save" @input="action.done = false">
    <h3>{{ AI_ALIAS_LABELS[setting.alias] ?? setting.alias }}</h3>
    <label class="field">
      <span>Основная модель</span>
      <input v-model="form.model" class="input" list="ai-models" required spellcheck="false" />
    </label>
    <p v-if="hint" class="muted">{{ hint }}</p>
    <ModelList v-model="form.fallbacks" label="Запасные платные, если основная не ответила" list="ai-models" />
    <label class="check">
      <input v-model="form.rotate" type="checkbox" />
      Чередовать основную и запасные
    </label>
    <ModelList v-model="form.free" label="Бесплатные, по очереди" list="ai-models-free" suffix=":free" />
    <div class="form-row">
      <label class="field">
        <span>Каждый N-й запрос — бесплатной (0 — никогда)</span>
        <input v-model.number="form.every" class="input" name="free-every" type="number" min="0" max="1000" required />
      </label>
      <label v-if="!isDecider" class="field">
        <span>Рассуждения</span>
        <select v-model="form.effort" class="input">
          <option v-for="(label, value) in AI_EFFORT_LABELS" :key="value" :value="value">{{ label }}</option>
        </select>
      </label>
    </div>
    <div class="chips">
      <button type="submit" class="btn btn-primary" :disabled="action.busy || unknown">Сохранить модели</button>
      <button
        v-if="setting.default && form.model !== setting.default"
        type="button"
        class="btn"
        :disabled="action.busy"
        @click="form.model = setting.default"
      >
        Вернуть {{ setting.default }}
      </button>
    </div>
    <p v-if="action.done" class="success-text" role="status">Модели сохранены</p>
    <p v-if="action.error" class="error-text" role="alert">{{ action.error }}</p>
  </form>
</template>
