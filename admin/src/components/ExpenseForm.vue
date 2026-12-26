<script setup lang="ts">
import { ref, watch } from 'vue';
import { adminApi } from '../api/endpoints';
import type { Expense, ExpensePeriod } from '../api/types';
import { EXPENSE_LABELS } from '../lib/labels';
import { useAction } from '../query';

/** Внутренний расход; без `expense` — форма добавления нового. */
const props = defineProps<{ expense?: Expense }>();
const emit = defineEmits<{ saved: [] }>();

const form = ref(copy(props.expense));
const confirming = ref(false);
const action = useAction();
watch(() => props.expense, (expense) => (form.value = copy(expense)));

function copy(expense?: Expense) {
  return {
    name: expense?.name ?? '',
    amount: (expense ? expense['amount-cents'] / 100 : '') as number | '',
    period: (expense?.period ?? 'month') as ExpensePeriod,
    startedOn: expense?.['started-on'] ?? '',
    endedOn: expense?.['ended-on'] ?? '',
  };
}

const save = () =>
  action.run(async () => {
    const { name, amount, period, startedOn, endedOn } = form.value;
    await adminApi.saveExpense(
      {
        name: name.trim(),
        'amount-cents': Math.round(Number(amount) * 100),
        period,
        'started-on': startedOn,
        'ended-on': period === 'once' ? '' : endedOn,
      },
      props.expense?.id,
    );
    if (!props.expense) form.value = copy();
    emit('saved');
  });

const remove = (id: string) =>
  action.run(async () => {
    await adminApi.deleteExpense(id);
    emit('saved');
  });
</script>

<template>
  <form class="expense" @submit.prevent="save" @input="action.done = false">
    <div class="form-row">
      <label class="field">
        <span>Расход</span>
        <input v-model="form.name" class="input" name="name" maxlength="100" required />
      </label>
      <label class="field">
        <span>Сумма, €</span>
        <input v-model.number="form.amount" class="input" name="amount" type="number" min="0" step="0.01" required />
      </label>
      <label class="field">
        <span>Как часто</span>
        <select v-model="form.period" class="input">
          <option v-for="(label, value) in EXPENSE_LABELS" :key="value" :value="value">{{ label }}</option>
        </select>
      </label>
      <label class="field">
        <span>{{ form.period === 'once' ? 'Дата' : 'С даты' }}</span>
        <input v-model="form.startedOn" class="input" type="date" :required="form.period === 'once'" />
      </label>
      <label v-if="form.period !== 'once'" class="field">
        <span>По дату</span>
        <input v-model="form.endedOn" class="input" type="date" :min="form.startedOn" />
      </label>
      <button type="submit" class="btn" :disabled="action.busy">{{ expense ? 'Сохранить' : 'Добавить расход' }}</button>
      <template v-if="expense">
        <button v-if="!confirming" type="button" class="btn" :disabled="action.busy" @click="confirming = true">
          Удалить
        </button>
        <template v-else>
          <button type="button" class="btn btn-danger" :disabled="action.busy" @click="remove(expense.id)">
            Да, удалить
          </button>
          <button type="button" class="btn" @click="confirming = false">Отмена</button>
        </template>
      </template>
    </div>
    <p v-if="action.done" class="success-text" role="status">Сохранено</p>
    <p v-if="action.error" class="error-text" role="alert">{{ action.error }}</p>
  </form>
</template>
