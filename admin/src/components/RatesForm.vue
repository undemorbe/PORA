<script setup lang="ts">
import { ref, watch } from 'vue';
import { adminApi } from '../api/endpoints';
import type { FinanceSettings } from '../api/types';
import { useAction } from '../query';

/** Ставки, по которым из цены подписки получается прибыль. */
const props = defineProps<{ settings: FinanceSettings }>();
const emit = defineEmits<{ saved: [] }>();

const FIELDS: { name: keyof FinanceSettings; label: string; min: number; max: number; step: number }[] = [
  { name: 'tax-percent', label: 'НДС внутри цены, %', min: 0, max: 100, step: 0.1 },
  { name: 'store-fee-percent', label: 'Комиссия Google Play, %', min: 0, max: 100, step: 0.1 },
  { name: 'ai-fee-percent', label: 'Комиссия за пополнение OpenRouter, %', min: 0, max: 100, step: 0.1 },
  { name: 'usd-per-eur', label: 'Долларов за 1 евро', min: 0.1, max: 10, step: 0.0001 },
];

const form = ref({ ...props.settings });
const action = useAction();
watch(() => props.settings, (settings) => (form.value = { ...settings }));

const save = () =>
  action.run(async () => {
    await adminApi.saveFinanceSettings(form.value);
    emit('saved');
  });
</script>

<template>
  <form @submit.prevent="save" @input="action.done = false">
    <div class="form-row">
      <label v-for="field in FIELDS" :key="field.name" class="field">
        <span>{{ field.label }}</span>
        <input
          v-model.number="form[field.name]"
          class="input"
          type="number"
          :name="field.name"
          :min="field.min"
          :max="field.max"
          :step="field.step"
          required
        />
      </label>
      <button type="submit" class="btn" :disabled="action.busy">Сохранить ставки</button>
    </div>
    <p v-if="action.done" class="success-text" role="status">Ставки сохранены</p>
    <p v-if="action.error" class="error-text" role="alert">{{ action.error }}</p>
  </form>
</template>
