<script setup lang="ts">
import { computed, nextTick, ref } from 'vue';
import { adminApi } from '../api/endpoints';
import type { BroadcastChannel, BroadcastItem } from '../api/types';
import { renderMarkdown, stripMarkdown } from '../lib/markdown';
import { errorText } from '../query';

const PUSH_TITLE_MAX = 65;
const PUSH_BODY_MAX = 240;
const RICH_TITLE_MAX = 120;
const RICH_BODY_MAX = 4000;

const DEEPLINK_PRESETS = [
  { value: '', label: 'Без перехода' },
  { value: 'premium', label: 'Pora Premium' },
  { value: 'week_menu', label: 'Меню на неделю' },
  { value: 'insights', label: 'Инсайты' },
  { value: 'predictions', label: 'Рекомендации (Pora)' },
  { value: 'families', label: 'Семьи и списки' },
  { value: 'recipe', label: 'Импорт рецепта' },
  { value: 'settings', label: 'Настройки' },
  { value: 'custom', label: 'Своя ссылка / deeplink' },
] as const;

const CHANNEL_LABELS: Record<BroadcastChannel, string> = {
  push: 'Push',
  in_app: 'Уведомления в приложении',
  email: 'Почта (email)',
};

const title = ref('');
const body = ref('');
const channels = ref<BroadcastChannel[]>(['push']);
const deeplinkPreset = ref<string>('');
const customDeeplink = ref('');
const actionLabel = ref('');
const emailSubject = ref('');
const previewTab = ref<BroadcastChannel>('push');

const confirming = ref(false);
const busy = ref(false);
const sent = ref(false);
const lastResult = ref<BroadcastItem | null>(null);
const error = ref('');
const cancel = ref<HTMLButtonElement>();
const bodyInput = ref<HTMLTextAreaElement>();

const history = ref<BroadcastItem[] | null>(null);
const historyLoading = ref(false);
const historyError = ref('');

const hasPush = computed(() => channels.value.includes('push'));
const hasInApp = computed(() => channels.value.includes('in_app'));
const hasEmail = computed(() => channels.value.includes('email'));
const isPushOnly = computed(() => hasPush.value && !hasInApp.value && !hasEmail.value);

const titleMax = computed(() => (isPushOnly.value ? PUSH_TITLE_MAX : RICH_TITLE_MAX));
const bodyMax = computed(() => (isPushOnly.value ? PUSH_BODY_MAX : RICH_BODY_MAX));

const resolvedDeeplink = computed(() => {
  if (deeplinkPreset.value === 'custom') return customDeeplink.value.trim();
  return deeplinkPreset.value;
});

const ready = computed(
  () =>
    channels.value.length > 0 &&
    title.value.trim() !== '' &&
    body.value.trim() !== '' &&
    title.value.trim().length <= titleMax.value &&
    body.value.trim().length <= bodyMax.value,
);

const renderedMarkdown = computed(() => renderMarkdown(body.value.trim() || 'Текст уведомления'));
const plainPreview = computed(() => stripMarkdown(body.value.trim()) || 'Текст уведомления');

function toggleChannel(ch: BroadcastChannel) {
  if (confirming.value) return;
  if (channels.value.includes(ch)) {
    if (channels.value.length === 1) return;
    channels.value = channels.value.filter((c) => c !== ch);
    if (previewTab.value === ch) previewTab.value = channels.value[0];
  } else {
    channels.value = [...channels.value, ch];
    previewTab.value = ch;
  }
}

function insertSnippet(before: string, after = '') {
  const el = bodyInput.value;
  if (!el) {
    body.value += before + after;
    return;
  }
  const start = el.selectionStart ?? body.value.length;
  const end = el.selectionEnd ?? body.value.length;
  const selected = body.value.slice(start, end);
  body.value = body.value.slice(0, start) + before + selected + after + body.value.slice(end);
  nextTick(() => {
    el.focus();
    const pos = start + before.length + selected.length;
    el.setSelectionRange(pos, pos);
  });
}

async function ask() {
  sent.value = false;
  lastResult.value = null;
  error.value = '';
  confirming.value = true;
  // Фокус на безопасной кнопке: случайный Enter ничего не разошлёт.
  await nextTick();
  cancel.value?.focus();
}

async function send() {
  busy.value = true;
  try {
    const cleanTitle = title.value.trim();
    const cleanBody = body.value.trim();
    const extra: {
      channels?: BroadcastChannel[];
      deeplink?: string;
      'action-label'?: string;
      'email-subject'?: string;
    } = {};

    if (!isPushOnly.value) extra.channels = [...channels.value];
    if (resolvedDeeplink.value) extra.deeplink = resolvedDeeplink.value;
    if (actionLabel.value.trim()) extra['action-label'] = actionLabel.value.trim();
    if (hasEmail.value && emailSubject.value.trim()) extra['email-subject'] = emailSubject.value.trim();

    const hasExtra = Object.keys(extra).length > 0;
    const res = await adminApi.push(cleanTitle, cleanBody, hasExtra ? extra : undefined);

    // Отправленный текст стираем, чтобы не разослать его повторно.
    title.value = '';
    body.value = '';
    customDeeplink.value = '';
    deeplinkPreset.value = '';
    actionLabel.value = '';
    emailSubject.value = '';
    sent.value = true;
    lastResult.value = res && typeof res === 'object' && 'id' in res ? res : null;
    if (history.value !== null) {
      await loadHistory();
    }
  } catch (e) {
    error.value = errorText(e);
  } finally {
    busy.value = false;
    confirming.value = false;
  }
}

async function loadHistory() {
  historyLoading.value = true;
  historyError.value = '';
  try {
    const res = await adminApi.broadcasts();
    history.value = res.broadcasts ?? [];
  } catch (e) {
    historyError.value = errorText(e);
  } finally {
    historyLoading.value = false;
  }
}

function formatDate(iso: string): string {
  const d = new Date(iso);
  if (Number.isNaN(d.getTime())) return iso;
  return d.toLocaleString('ru-RU', { dateStyle: 'short', timeStyle: 'short' });
}
</script>

<template>
  <div class="page">
    <h1>Рассылка</h1>
    <div class="grid-2">
      <form class="card page" @submit.prevent="ask">
        <div class="field">
          <span>Каналы доставки</span>
          <div class="chips" role="group" aria-label="Каналы доставки">
            <button
              v-for="ch in (['push', 'in_app', 'email'] as BroadcastChannel[])"
              :key="ch"
              type="button"
              class="chip"
              :aria-pressed="channels.includes(ch)"
              :disabled="confirming"
              @click="toggleChannel(ch)"
            >
              {{ CHANNEL_LABELS[ch] }}
            </button>
          </div>
          <span v-if="hasEmail" class="muted">
            Письма получат пользователи, у которых к аккаунту привязана почта.
          </span>
        </div>

        <label class="field">
          <span>Заголовок</span>
          <input v-model="title" class="input" :maxlength="titleMax" :disabled="confirming" />
        </label>

        <label v-if="hasEmail" class="field">
          <span>Тема письма (необязательно, по умолчанию заголовок)</span>
          <input v-model="emailSubject" class="input" :maxlength="RICH_TITLE_MAX" :disabled="confirming" />
        </label>

        <div class="field">
          <span>Текст (поддерживается Markdown: **жирный**, *курсив*, списки, [ссылка](url))</span>
          <div class="md-toolbar">
            <button type="button" class="chip" :disabled="confirming" @click="insertSnippet('**', '**')">
              Жирный
            </button>
            <button type="button" class="chip" :disabled="confirming" @click="insertSnippet('*', '*')">
              Курсив
            </button>
            <button type="button" class="chip" :disabled="confirming" @click="insertSnippet('## ')">
              Заголовок
            </button>
            <button type="button" class="chip" :disabled="confirming" @click="insertSnippet('- ')">
              Список
            </button>
            <button
              type="button"
              class="chip"
              :disabled="confirming"
              @click="insertSnippet('[Открыть](https://pora.milo-studio.org)')"
            >
              Ссылка
            </button>
          </div>
          <textarea ref="bodyInput" v-model="body" class="input" :maxlength="bodyMax" :disabled="confirming" />
        </div>
        <span class="muted">{{ title.length }}/{{ titleMax }} · {{ body.length }}/{{ bodyMax }}</span>

        <div class="form-row">
          <label class="field">
            <span>Переход (deeplink)</span>
            <select v-model="deeplinkPreset" class="input" :disabled="confirming">
              <option v-for="p in DEEPLINK_PRESETS" :key="p.value" :value="p.value">{{ p.label }}</option>
            </select>
          </label>
          <label v-if="deeplinkPreset !== ''" class="field">
            <span>Текст кнопки (необязательно)</span>
            <input
              v-model="actionLabel"
              class="input"
              maxlength="60"
              placeholder="Открыть в Pora"
              :disabled="confirming"
            />
          </label>
        </div>

        <label v-if="deeplinkPreset === 'custom'" class="field">
          <span>Ссылка или deeplink (pora://..., https://..., list:UUID)</span>
          <input
            v-model="customDeeplink"
            class="input"
            maxlength="500"
            placeholder="https://pora.milo-studio.org"
            :disabled="confirming"
          />
        </label>

        <div v-if="confirming" role="group" aria-label="Подтверждение" class="chips">
          <span>
            Рассылка уйдёт в выбранные каналы ({{ channels.map((c) => CHANNEL_LABELS[c]).join(', ') }}). Отменить
            после отправки нельзя.
          </span>
          <button ref="cancel" type="button" class="btn" :disabled="busy" @click="confirming = false">Отмена</button>
          <button type="button" class="btn btn-danger" :disabled="busy" @click="send">Да, отправить</button>
        </div>
        <button v-else type="submit" class="btn btn-primary" :disabled="!ready">Отправить всем</button>

        <p v-if="sent" class="success-text" role="status">
          Рассылка отправлена
          <template v-if="lastResult">
            (Push: {{ lastResult['push-sent'] }}, в приложение: {{ lastResult['in-app-count'] }}, email:
            {{ lastResult['email-sent'] }}<template v-if="lastResult['email-failed'] > 0">, ошибок email: {{ lastResult['email-failed'] }}</template>)
          </template>
        </p>
        <p v-if="error" class="error-text" role="alert">{{ error }}</p>
      </form>

      <section class="card page">
        <header class="card-head">
          <h2>Предпросмотр</h2>
          <div class="segmented" role="group" aria-label="Формат предпросмотра">
            <button
              type="button"
              :aria-pressed="previewTab === 'push'"
              @click="previewTab = 'push'"
            >
              Push
            </button>
            <button
              type="button"
              :aria-pressed="previewTab === 'in_app'"
              @click="previewTab = 'in_app'"
            >
              В приложении
            </button>
            <button
              type="button"
              :aria-pressed="previewTab === 'email'"
              @click="previewTab = 'email'"
            >
              Email
            </button>
          </div>
        </header>

        <div v-if="previewTab === 'push'" class="push-preview">
          <strong>{{ title.trim() || 'Заголовок' }}</strong>
          <span class="muted">{{ plainPreview }}</span>
        </div>

        <div v-else-if="previewTab === 'in_app'" class="push-preview" style="max-width: 100%">
          <strong>{{ title.trim() || 'Заголовок' }}</strong>
          <div class="md-preview" v-html="renderedMarkdown" />
          <div v-if="resolvedDeeplink" style="margin-top: 8px">
            <span class="badge">{{ actionLabel.trim() || 'Открыть' }} · {{ resolvedDeeplink }}</span>
          </div>
        </div>

        <div v-else class="email-preview">
          <div class="email-preview-head">
            <span class="email-preview-dot" />
            <span>Pora</span>
          </div>
          <div class="email-preview-body">
            <strong>{{ title.trim() || 'Заголовок' }}</strong>
            <div class="md-preview" v-html="renderedMarkdown" />
            <span v-if="resolvedDeeplink" class="email-preview-cta">
              {{ actionLabel.trim() || 'Открыть в Pora' }}
            </span>
            <div class="email-preview-foot">
              <div>С уважением, <strong>Команда Pora</strong></div>
              <div>With best regards, The Pora Team</div>
            </div>
          </div>
        </div>
      </section>
    </div>

    <section class="card">
      <header class="card-head">
        <h2>История рассылок</h2>
        <button type="button" class="btn" :disabled="historyLoading" @click="loadHistory">
          {{ history === null ? 'Показать историю' : 'Обновить' }}
        </button>
      </header>
      <p v-if="historyError" class="error-text">{{ historyError }}</p>
      <p v-else-if="history === null" class="muted">Нажмите «Показать историю», чтобы загрузить прошлые рассылки.</p>
      <p v-else-if="history.length === 0" class="muted">Рассылок пока не было.</p>
      <div v-else class="table-wrap">
        <table>
          <thead>
            <tr>
              <th>Дата</th>
              <th>Заголовок</th>
              <th>Каналы</th>
              <th>Deeplink</th>
              <th>Push</th>
              <th>В приложении</th>
              <th>Email</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="b in history" :key="b.id">
              <td>{{ formatDate(b['created-at']) }}</td>
              <td>{{ b.title }}</td>
              <td>
                <span v-for="c in b.channels" :key="c" class="badge" style="margin-right: 4px">
                  {{ CHANNEL_LABELS[c] || c }}
                </span>
              </td>
              <td class="mono">{{ b.deeplink || '—' }}</td>
              <td>{{ b['push-sent'] }}</td>
              <td>{{ b['in-app-count'] }}</td>
              <td>
                {{ b['email-sent'] }}<span v-if="b['email-failed'] > 0" class="muted"> (ошибок: {{ b['email-failed'] }})</span>
              </td>
            </tr>
          </tbody>
        </table>
      </div>
    </section>
  </div>
</template>
