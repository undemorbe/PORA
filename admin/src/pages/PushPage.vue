<script setup lang="ts">
import { computed, nextTick, ref } from 'vue';
import { adminApi } from '../api/endpoints';
import { errorText } from '../query';

// Лимиты сервера.
const TITLE_MAX = 65;
const BODY_MAX = 240;

const title = ref('');
const body = ref('');
const confirming = ref(false);
const busy = ref(false);
const sent = ref(false);
const error = ref('');
const cancel = ref<HTMLButtonElement>();

const ready = computed(() => title.value.trim() !== '' && body.value.trim() !== '');

async function ask() {
  sent.value = false;
  error.value = '';
  confirming.value = true;
  // Фокус на безопасной кнопке: случайный Enter ничего не разошлёт.
  await nextTick();
  cancel.value?.focus();
}

async function send() {
  busy.value = true;
  try {
    await adminApi.push(title.value.trim(), body.value.trim());
    // Отправленный текст стираем, чтобы не разослать его повторно.
    title.value = '';
    body.value = '';
    sent.value = true;
  } catch (e) {
    error.value = errorText(e);
  } finally {
    busy.value = false;
    confirming.value = false;
  }
}
</script>

<template>
  <div class="page">
    <h1>Рассылка</h1>
    <div class="grid-2">
      <form class="card page" @submit.prevent="ask">
        <label class="field">
          <span>Заголовок</span>
          <input v-model="title" class="input" :maxlength="TITLE_MAX" :disabled="confirming" />
        </label>
        <label class="field">
          <span>Текст</span>
          <textarea v-model="body" class="input" :maxlength="BODY_MAX" :disabled="confirming" />
        </label>
        <span class="muted">{{ title.length }}/{{ TITLE_MAX }} · {{ body.length }}/{{ BODY_MAX }}</span>

        <div v-if="confirming" role="group" aria-label="Подтверждение" class="chips">
          <span>Уведомление получат все пользователи приложения. Отменить после отправки нельзя.</span>
          <button ref="cancel" type="button" class="btn" :disabled="busy" @click="confirming = false">Отмена</button>
          <button type="button" class="btn btn-danger" :disabled="busy" @click="send">Да, отправить</button>
        </div>
        <button v-else type="submit" class="btn btn-primary" :disabled="!ready">Отправить всем</button>

        <p v-if="sent" class="success-text" role="status">Рассылка отправлена</p>
        <p v-if="error" class="error-text" role="alert">{{ error }}</p>
      </form>

      <section class="card">
        <header class="card-head"><h2>Предпросмотр</h2></header>
        <div class="push-preview">
          <strong>{{ title.trim() || 'Заголовок' }}</strong>
          <span class="muted">{{ body.trim() || 'Текст уведомления' }}</span>
        </div>
      </section>
    </div>
  </div>
</template>
