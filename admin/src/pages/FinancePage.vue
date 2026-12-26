<script setup lang="ts">
import { adminApi } from '../api/endpoints';
import type { FinanceDay } from '../api/types';
import DataCard from '../components/DataCard.vue';
import DayChart from '../components/DayChart.vue';
import ExpenseForm from '../components/ExpenseForm.vue';
import KpiTile from '../components/KpiTile.vue';
import PlanForm from '../components/PlanForm.vue';
import RatesForm from '../components/RatesForm.vue';
import { formatDelta, formatEur, formatNumber, formatUsd } from '../lib/format';
import { usePeriod } from '../period';
import { useQuery } from '../query';

const { period } = usePeriod();
const query = useQuery(() => adminApi.finance(period.value));

/** Евро по дням с точностью до цента. */
const byDay = (days: FinanceDay[], field: 'net' | 'expense') =>
  days.map((day) => ({ date: day.date, count: Math.round(day[field]) / 100 }));
</script>

<template>
  <div class="page">
    <h1>Финансы</h1>

    <DataCard v-slot="{ data }" title="Доходы и расходы за период" :query="query">
      <div class="kpi-grid">
        <KpiTile label="Прибыль" :value="formatEur(data.totals.profit)" :hint="`было ${formatEur(data.previous.profit)}`" />
        <KpiTile
          label="Заплатили пользователи"
          :value="formatEur(data.totals.gross)"
          :delta="formatDelta(data.totals.gross, data.previous.gross)"
          :hint="`платежей: ${formatNumber(data.payments)}`"
        />
        <KpiTile label="НДС" :value="formatEur(-data.totals.tax)" />
        <KpiTile label="Комиссия магазина" :value="formatEur(-data.totals['store-fee'])" />
        <KpiTile label="ИИ" :value="formatEur(-data.totals.ai)" :hint="formatUsd(data['ai-micros'])" />
        <KpiTile
          label="Внутренние расходы"
          :value="formatEur(-data.totals.fixed)"
          :hint="`${formatEur(data['fixed-monthly'])} в месяц`"
        />
      </div>
      <p v-if="data.refunded" class="muted">Возвращено за период: {{ formatEur(data.refunded) }}, в доход не входит.</p>
      <p v-if="data.estimated" class="muted">
        Платежей в валюте без курса: {{ formatNumber(data.estimated) }}. Для них взята цена тарифа.
      </p>
      <p class="muted">Тестовые покупки не считаются. Расходы идут по сегодняшний день включительно.</p>
    </DataCard>

    <div class="grid-2">
      <DataCard v-slot="{ data }" title="Доход по дням, €" :query="query" :is-empty="(f) => f.totals.net === 0">
        <DayChart :days="byDay(data.days, 'net')" label="Доход после НДС и комиссии, евро" decimal />
      </DataCard>
      <DataCard v-slot="{ data }" title="Расход по дням, €" :query="query" :is-empty="(f) => f.totals.ai + f.totals.fixed === 0">
        <DayChart :days="byDay(data.days, 'expense')" label="ИИ и внутренние расходы, евро" decimal />
      </DataCard>
    </div>

    <DataCard v-slot="{ data }" title="Тарифы: в месяц на одного покупателя" :query="query">
      <div class="grid-3">
        <PlanForm v-for="plan in data.plans" :key="plan.code" :plan="plan" @saved="query.refresh()" />
      </div>
      <p class="muted">Цена здесь нужна для расчёта. Сколько спишет магазин, задаётся в Google Play Console.</p>
    </DataCard>

    <DataCard v-slot="{ data }" title="Внутренние расходы" :query="query">
      <ExpenseForm v-for="expense in data.expenses" :key="expense.id" :expense="expense" @saved="query.refresh()" />
      <ExpenseForm @saved="query.refresh()" />
    </DataCard>

    <DataCard v-slot="{ data }" title="Ставки" :query="query">
      <RatesForm :settings="data.settings" @saved="query.refresh()" />
    </DataCard>
  </div>
</template>
