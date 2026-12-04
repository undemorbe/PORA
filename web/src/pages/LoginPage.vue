<script setup lang="ts">
import { computed, nextTick, onBeforeUnmount, ref } from 'vue';
import { useRoute, useRouter } from 'vue-router';
import { pora } from '../api/pora';
import { ApiError } from '../api/client';
import { formatPhone, looksLikeEmail, parseDestination, PRIVACY_URL } from '../domain/destination';
import { t } from '../i18n';
import { nextPath } from '../router';
import { useSession } from '../stores/session';
import { errorText } from '../ui/feedback';
import { vFocus } from '../ui/focus';

const RESEND_SECONDS = 30;
const CODE_LENGTH = 6;

const session = useSession();
const route = useRoute();
const router = useRouter();
const input = ref('');
const destination = ref('');
const code = ref('');
const error = ref('');
const busy = ref(false);
const wait = ref(0);
const codeField = ref<HTMLInputElement>();
let timer: ReturnType<typeof setInterval> | undefined;
onBeforeUnmount(() => clearInterval(timer));

const isPhone = computed(() => /\d/.test(input.value) && !looksLikeEmail(input.value));

function onInput(event: Event): void {
  const field = event.target as HTMLInputElement;
  error.value = '';
  // Форматируем, только когда дописывают в конец: иначе прыгает курсор.
  const typing = field.selectionStart === field.value.length && field.value.length > input.value.length;
  input.value = typing && !looksLikeEmail(field.value) ? formatPhone(field.value) : field.value;
  field.value = input.value;
}

function startTimer(): void {
  clearInterval(timer);
  wait.value = RESEND_SECONDS;
  timer = setInterval(() => {
    if (--wait.value <= 0) clearInterval(timer);
  }, 1000);
}

async function send(): Promise<void> {
  const to = parseDestination(input.value);
  if (!to) {
    error.value = t('authErrorInvalidPhone');
    return;
  }
  if (busy.value) return;
  busy.value = true;
  error.value = '';
  try {
    await pora.sendOtp(to);
    destination.value = to;
    code.value = '';
    startTimer();
    await nextTick();
    codeField.value?.focus();
  } catch (e) {
    error.value = errorText(e);
  } finally {
    busy.value = false;
  }
}

async function verify(): Promise<void> {
  if (busy.value) return;
  if (code.value.length !== CODE_LENGTH) {
    error.value = t('otpValidationLength');
    return;
  }
  busy.value = true;
  error.value = '';
  try {
    const isNew = await session.verify(destination.value, code.value);
    if (isNew) await router.replace({ name: 'UserCreateProfileRoute', query: route.query });
    else {
      session.start();
      await router.replace(nextPath(route));
    }
  } catch (e) {
    error.value = e instanceof ApiError && e.status >= 400 && e.status < 500 ? t('otpInvalid') : errorText(e);
    code.value = '';
    await nextTick();
    codeField.value?.focus();
  } finally {
    busy.value = false;
  }
}

function onCode(event: Event): void {
  const field = event.target as HTMLInputElement;
  code.value = field.value.replace(/\D/g, '').slice(0, CODE_LENGTH);
  field.value = code.value;
  error.value = '';
  if (code.value.length === CODE_LENGTH) void verify();
}
</script>

<template>
  <div class="login stack">
    <p class="brand"><img src="/icon.svg" width="40" height="40" alt="" />Pora</p>
    <form v-if="!destination" class="stack" novalidate @submit.prevent="send">
      <div><h1>{{ t('authTitle') }}</h1><p class="muted">{{ t('authSubtitle') }}</p></div>
      <input
        class="field" :value="input" type="text" inputmode="email" name="username" autocomplete="username" autocapitalize="none" spellcheck="false" v-focus
        placeholder="+7 900 000-00-00" :aria-label="t('authSubtitle')" :aria-invalid="!!error" aria-describedby="login-error" @input="onInput"
      />
      <p v-if="input" class="small muted">{{ t('authPhoneSendOtp', { isPhone: String(isPhone) }) }}</p>
      <p v-if="error" id="login-error" class="danger" role="alert">{{ error }}</p>
      <button class="btn primary" :disabled="busy">{{ t('authJoinButton') }}</button>
      <a class="small muted center terms" :href="PRIVACY_URL" target="_blank" rel="noopener noreferrer">{{ t('authPrivatePolicy') }}</a>
    </form>
    <form v-else class="stack" novalidate @submit.prevent="verify">
      <div>
        <h1>{{ t('otpTitle') }}</h1>
        <p class="muted">{{ t('otpEnterCodeSentTo') }} {{ looksLikeEmail(destination) ? destination : formatPhone(destination) }}</p>
      </div>
      <input
        ref="codeField" class="field code" :value="code" inputmode="numeric" autocomplete="one-time-code" :readonly="busy"
        :aria-label="t('otpTitle')" :aria-invalid="!!error" aria-describedby="code-error" @input="onCode"
      />
      <p v-if="error" id="code-error" class="danger" role="alert">{{ error }}</p>
      <button class="btn primary" :disabled="busy">{{ t('otpVerifyButton') }}</button>
      <button class="btn text" type="button" :disabled="busy || wait > 0" @click="send">{{ wait > 0 ? t('sendAgainAfter', { seconds: wait }) : t('otpResend') }}</button>
      <button class="btn text" type="button" :disabled="busy" @click="destination = ''; error = ''">{{ t('back') }}</button>
    </form>
  </div>
</template>

<style scoped>
.login { width: min(100%, 440px); min-height: 100dvh; margin: 0 auto; padding: 32px 20px; align-content: center; gap: 40px; }
.brand { display: flex; align-items: center; gap: 12px; font-size: 1.5rem; font-weight: 700; }
h1 { margin-bottom: 8px; }
.code { font-size: 2rem; font-weight: 500; text-align: center; letter-spacing: 0.35em; text-indent: 0.35em; }
.terms { text-decoration: underline; text-underline-offset: 3px; white-space: pre-line; }
</style>
