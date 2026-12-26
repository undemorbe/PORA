<script setup lang="ts">
import { computed, nextTick, onBeforeUnmount, ref } from 'vue';
import { useRoute, useRouter } from 'vue-router';
import { pora } from '../api/pora';
import { ApiError } from '../api/client';
import bouquet from '../assets/art/bouquet.webp';
import star from '../assets/art/star.webp';
import { useContent } from '../content';
import { formatPhone, looksLikeEmail, parseDestination } from '../domain/destination';
import { isWinter } from '../domain/season';
import { t } from '../i18n';
import PaintedCanvas from '../landing/PaintedCanvas.vue';
import { nextPath } from '../router';
import { useSession } from '../stores/session';
import { errorText } from '../ui/feedback';
import { vFocus } from '../ui/focus';

const RESEND_SECONDS = 30;
const CODE_LENGTH = 6;

const winter = isWinter();
const content = useContent();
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
  <div class="split">
    <div class="login stack">
      <RouterLink class="brand" to="/about"><img src="/icon.png" width="48" height="48" alt="" />Pora</RouterLink>
      <form v-if="!destination" class="stack" novalidate @submit.prevent="send">
        <div><h1>{{ t('authTitle') }}</h1><p class="muted">{{ t('authSubtitle') }}</p></div>
        <input
          class="field" :value="input" type="text" inputmode="email" name="username" autocomplete="username" autocapitalize="none" spellcheck="false" v-focus
          placeholder="+7 900 000-00-00" :aria-label="t('authSubtitle')" :aria-invalid="!!error" aria-describedby="login-error" @input="onInput"
        />
        <p v-if="input" class="small muted">{{ t('authPhoneSendOtp', { isPhone: String(isPhone) }) }}</p>
        <p v-if="error" id="login-error" class="danger" role="alert">{{ error }}</p>
        <button class="btn primary" :disabled="busy">{{ t('authJoinButton') }}</button>
        <div class="small muted center terms">
          <p>{{ t('authPrivatePolicy') }}</p>
          <p v-if="content"><RouterLink to="/terms" target="_blank">{{ content.footer.terms }}</RouterLink><RouterLink to="/privacy" target="_blank">{{ content.footer.privacy }}</RouterLink></p>
        </div>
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
    <div class="picture" aria-hidden="true">
      <PaintedCanvas scene="night" :winter="winter" />
      <img class="star a" :src="star" data-halo="1.35" width="420" height="420" alt="" />
      <img class="star b" :src="star" data-halo="1.35" width="420" height="420" alt="" />
      <img class="bouquet" :src="bouquet" width="1200" height="1200" alt="" />
    </div>
  </div>
</template>

<style scoped>
.login { width: min(100%, 440px); min-height: 100dvh; margin: 0 auto; padding: 32px 20px; align-content: center; gap: 40px; }
.brand { display: flex; align-items: center; gap: 12px; font-size: 1.5rem; font-weight: 700; }
h1 { margin-bottom: 8px; }
.code { font-size: 2rem; font-weight: 500; text-align: center; letter-spacing: 0.35em; text-indent: 0.35em; }
.terms { white-space: pre-line; }
.terms a { display: inline-block; padding: 8px; text-decoration: underline; text-underline-offset: 3px; }
.picture { display: none; }
@media (min-width: 900px) {
  .split { display: grid; grid-template-columns: 1fr 1fr; }
  .picture { position: relative; display: block; overflow: hidden; }
  .picture img { position: absolute; height: auto; }
  .bouquet { bottom: 4%; left: 50%; width: min(44vw, 74dvh); margin-left: calc(min(44vw, 74dvh) / -2); transform-origin: 50% 92%; animation: pop-in 0.9s var(--ease-spring) backwards; }
  .star { animation: bob 6s ease-in-out infinite; }
  .a { top: 10%; left: 16%; width: 64px; }
  .b { top: 18%; right: 14%; width: 44px; animation-delay: -3s; }
}
</style>
