<script setup lang="ts">
import { computed, ref } from 'vue';
import { ApiError } from '../api/client';
import { adminApi } from '../api/endpoints';
import type { AdminChallenge, AdminSession } from '../api/types';
import QrCode from '../components/QrCode.vue';
import { errorText } from '../query';
import { openSession } from '../session';

const email = ref('');
const code = ref('');
const codeSent = ref(false);
const challenge = ref<AdminChallenge>();
/** Сессия открыта, но сначала нужно сохранить резервные коды. */
const opened = ref<AdminSession>();
const busy = ref(false);
const error = ref('');

const button = computed(() => {
  if (challenge.value) return challenge.value.secret ? 'Подключить и войти' : 'Войти';
  return codeSent.value ? 'Продолжить' : 'Получить код';
});

function restart() {
  code.value = '';
  error.value = '';
  codeSent.value = false;
  challenge.value = undefined;
}

async function next() {
  if (challenge.value) {
    const session = await adminApi.verifySecondFactor(challenge.value.challenge, code.value.trim());
    if (session['recovery-codes']) opened.value = session;
    else await openSession(session);
  } else if (codeSent.value) {
    challenge.value = await adminApi.verifyCode(email.value.trim(), code.value.trim());
  } else {
    await adminApi.sendCode(email.value.trim());
    codeSent.value = true;
  }
  code.value = '';
}

async function submit() {
  busy.value = true;
  error.value = '';
  try {
    await next();
  } catch (e) {
    const reason = e instanceof ApiError ? e.code : '';
    if (reason === 'OTP_EXPIRED') restart();
    error.value =
      reason === 'OTP_EXPIRED'
        ? 'Время на вход вышло. Запросите новый код'
        : reason === 'OTP_INCORRECT'
          ? 'Неверный код'
          : reason === 'TOO_MANY_REQUESTS'
            ? 'Слишком много попыток. Вход закрыт на час'
            : errorText(e);
  } finally {
    busy.value = false;
  }
}
</script>

<template>
  <main class="center">
    <section v-if="opened" class="card login">
      <h1>Сохраните резервные коды</h1>
      <p class="muted">Каждый код один раз заменит приложение, если телефон потеряется. Больше они не появятся.</p>
      <ul class="codes mono">
        <li v-for="item in opened['recovery-codes']" :key="item">{{ item }}</li>
      </ul>
      <button type="button" class="btn btn-primary" @click="openSession(opened)">Коды сохранены</button>
    </section>

    <form v-else class="card login" @submit.prevent="submit">
      <h1>Pora · Админка</h1>

      <label v-if="!challenge" class="field">
        <span>Почта</span>
        <input v-model="email" class="input" type="email" maxlength="254" autocomplete="email" required :disabled="codeSent" />
      </label>

      <template v-if="challenge?.secret && challenge['setup-url']">
        <p>Отсканируйте QR-код в Google Authenticator или другом приложении.</p>
        <QrCode :text="challenge['setup-url']" />
        <p class="muted">Или введите ключ вручную: <span class="mono secret">{{ challenge.secret }}</span></p>
      </template>

      <label v-if="codeSent" :key="challenge ? 'totp' : 'mail'" class="field">
        <span>{{ challenge ? 'Код из приложения' : 'Код из письма или Telegram' }}</span>
        <input
          v-model="code"
          class="input"
          maxlength="32"
          autocomplete="one-time-code"
          :inputmode="challenge && !challenge.secret ? 'text' : 'numeric'"
          required
          @vue:mounted="($event: any) => $event.el.focus()"
        />
      </label>
      <p v-if="codeSent && !challenge" class="muted">Код придёт, только если эта почта есть в списке администраторов. В Telegram – если он привязан к вашему аккаунту Pora.</p>
      <p v-if="challenge && !challenge.secret" class="muted">Нет телефона? Введите резервный код.</p>

      <p v-if="error" class="error-text" role="alert">{{ error }}</p>
      <button type="submit" class="btn btn-primary" :disabled="busy" :aria-busy="busy">{{ button }}</button>
      <button v-if="codeSent" type="button" class="btn" :disabled="busy" @click="restart">Начать заново</button>
    </form>
  </main>
</template>
