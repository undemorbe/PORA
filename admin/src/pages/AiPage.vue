<script setup lang="ts">
import { adminApi } from '../api/endpoints';
import BarList from '../components/BarList.vue';
import DataCard from '../components/DataCard.vue';
import DayChart from '../components/DayChart.vue';
import KpiTile from '../components/KpiTile.vue';
import ModelForm from '../components/ModelForm.vue';
import ProductDecisions from '../components/ProductDecisions.vue';
import { formatNumber, formatPercent, formatUsd, ratio } from '../lib/format';
import { usePeriod } from '../period';
import { errorText, useQuery } from '../query';

const { period } = usePeriod();
const usage = useQuery(() => adminApi.aiUsage(period.value));
const settings = useQuery(adminApi.aiSettings);
const catalog = useQuery(adminApi.aiCatalog);
</script>

<template>
  <div class="page">
    <h1>AI</h1>

    <DataCard v-slot="{ data }" title="Модели" :query="settings">
      <p v-if="!data['key-configured']" class="error-text">
        Ключ OpenRouter не настроен. Задайте AI_API_URL и AI_API_KEY в backend/.env и перезапустите сервер.
      </p>
      <p v-else-if="catalog.error" class="error-text">Список моделей не загрузился: {{ errorText(catalog.error) }}</p>
      <div class="grid-2">
        <ModelForm
          v-for="setting in data.models"
          :key="setting.alias"
          :setting="setting"
          :catalog="catalog.data?.models ?? []"
          @saved="settings.data = $event"
        />
      </div>
      <datalist id="ai-models">
        <option v-for="model in catalog.data?.models" :key="model.id" :value="model.id">{{ model.name }}</option>
      </datalist>
      <datalist id="ai-models-free">
        <option
          v-for="model in catalog.data?.models.filter((item) => item.id.endsWith(':free'))"
          :key="model.id"
          :value="model.id"
        >
          {{ model.name }}
        </option>
      </datalist>
      <p class="muted">Если модель не ответила, запрос уходит следующей — всего до трёх попыток.</p>
    </DataCard>

    <ProductDecisions />

    <DataCard v-slot="{ data }" title="Запросы за период" :query="usage">
      <div class="kpi-grid">
        <KpiTile label="Запросы" :value="formatNumber(data.requests)" />
        <KpiTile
          label="Ошибки"
          :value="formatNumber(data.failed)"
          :hint="formatPercent(ratio(data.failed, data.requests))"
        />
        <KpiTile label="Расход" :value="formatUsd(data['cost-micros'])" />
        <KpiTile label="Токены" :value="formatNumber(data.tokens)" />
        <KpiTile label="Пользователи" :value="formatNumber(data.users)" />
        <KpiTile label="Среднее время ответа" :value="`${formatNumber(Math.round(data['avg-ms'] / 100) / 10)} с`" />
      </div>
    </DataCard>

    <DataCard v-slot="{ data }" title="Запросы по дням" :query="usage" :is-empty="(u) => u.requests === 0">
      <DayChart :days="data.days" label="Запросы к AI" />
    </DataCard>

    <div class="grid-2">
      <DataCard v-slot="{ data }" title="По моделям" :query="usage" :is-empty="(u) => u.models.length === 0">
        <div class="table-wrap">
          <table>
            <thead>
              <tr>
                <th>Модель</th>
                <th>Запросы</th>
                <th>Ошибки</th>
                <th>Токены</th>
                <th>Расход</th>
              </tr>
            </thead>
            <tbody>
              <tr v-for="row in data.models" :key="row.model">
                <td>{{ row.model }}</td>
                <td>{{ formatNumber(row.requests) }}</td>
                <td>{{ formatNumber(row.failed) }}</td>
                <td>{{ formatNumber(row.tokens) }}</td>
                <td>{{ formatUsd(row['cost-micros']) }}</td>
              </tr>
            </tbody>
          </table>
        </div>
      </DataCard>
      <DataCard v-slot="{ data }" title="Самые активные" :query="usage" :is-empty="(u) => u['top-users'].length === 0">
        <BarList
          :items="
            data['top-users'].map((user) => ({
              name: user.name || user['user-id'],
              value: user.requests,
              display: `${formatNumber(user.requests)} · ${formatUsd(user['cost-micros'])}`,
            }))
          "
        />
      </DataCard>
    </div>
    <p class="muted">Тексты диалогов не сохраняются. Запросы с личным ключом пользователя идут мимо сервера и сюда не попадают.</p>
  </div>
</template>
