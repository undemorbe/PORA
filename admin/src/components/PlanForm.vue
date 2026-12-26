<script setup lang="ts">
import { ref, watch } from 'vue';
import { adminApi } from '../api/endpoints';
import type { PlanEconomics } from '../api/types';
import { formatEur, formatNumber, MICROS } from '../lib/format';
import { useAction } from '../query';

/** Тариф: цена, бюджет ИИ и прибыль с одного покупателя в месяц. */
const props = defineProps<{ plan: PlanEconomics }>();
const emit = defineEmits<{ saved: [] }>();

const form = ref(copy(props.plan));
const action = useAction();
watch(() => props.plan, (plan) => (form.value = copy(plan)));

function copy(plan: PlanEconomics) {
  return {
    name: plan.name,
    price: (plan['price-cents'] / 100) as number | '',
    budget: (plan['ai-budget-micros'] / MICROS) as number | '',
    playIds: plan['play-ids'].join(', '),
    weekMenu: plan['week-menu'],
    insights: plan.insights,
    members: plan.members as number | '',
    isDefault: plan.default,
  };
}

const save = () =>
  action.run(async () => {
    const { name, price, budget, playIds, weekMenu, insights, members, isDefault } = form.value;
    await adminApi.savePlan(props.plan.code, {
      name: name.trim(),
      'price-cents': Math.round(Number(price) * 100),
      'ai-budget-micros': Math.round(Number(budget) * MICROS),
      'play-ids': playIds.split(/[\s,]+/).filter(Boolean),
      'week-menu': weekMenu,
      insights,
      members: Number(members),
      default: isDefault,
    });
    emit('saved');
  });
</script>

<template>
  <form class="model-form plan" @submit.prevent="save" @input="action.done = false">
    <h3>
      {{ plan.name }} <span class="badge">{{ formatNumber(plan.paying) }} платят</span>
    </h3>
    <dl class="figures">
      <dt>После НДС и комиссии магазина</dt>
      <dd>{{ formatEur(plan.net) }}</dd>
      <dt>ИИ, если бюджет истрачен весь</dt>
      <dd>{{ formatEur(plan.ai) }}</dd>
      <dt>Прибыль с покупателя, минимум</dt>
      <dd :class="plan.profit < 0 ? 'error-text' : 'success-text'">{{ formatEur(plan.profit) }}</dd>
      <dt>Окупает постоянные расходы</dt>
      <dd>{{ plan['break-even'] === null ? 'никогда' : `от ${formatNumber(plan['break-even'])} чел.` }}</dd>
      <dt>Запросов к чату в месяц</dt>
      <dd>≈ {{ formatNumber(plan['ai-requests']) }}</dd>
    </dl>
    <label class="field">
      <span>Название</span>
      <input v-model="form.name" class="input" name="name" maxlength="50" required />
    </label>
    <div class="form-row">
      <label class="field">
        <span>Цена с НДС, € в месяц</span>
        <input v-model.number="form.price" class="input" name="price" type="number" min="0" step="0.01" required />
      </label>
      <label class="field">
        <span>Бюджет ИИ, $ в месяц</span>
        <input v-model.number="form.budget" class="input" name="budget" type="number" min="0" step="0.01" required />
      </label>
    </div>
    <label class="field">
      <span>На сколько человек: покупатель и его семья, бюджет ИИ общий</span>
      <input v-model.number="form.members" class="input" name="members" type="number" min="1" max="20" required />
    </label>
    <label class="check">
      <input v-model="form.weekMenu" type="checkbox" name="week-menu" />
      Меню на неделю
    </label>
    <label class="check">
      <input v-model="form.insights" type="checkbox" name="insights" />
      Статистика покупок
    </label>
    <label class="field">
      <span>ID базовых планов Google Play, через запятую</span>
      <input v-model="form.playIds" class="input" name="play-ids" spellcheck="false" />
    </label>
    <label class="check">
      <input v-model="form.isDefault" type="checkbox" :disabled="plan.default" />
      По умолчанию: для выдачи вручную и незнакомых покупок
    </label>
    <button type="submit" class="btn" :disabled="action.busy">Сохранить тариф</button>
    <p v-if="action.done" class="success-text" role="status">Тариф сохранён</p>
    <p v-if="action.error" class="error-text" role="alert">{{ action.error }}</p>
  </form>
</template>
