<script setup lang="ts">
import { computed, nextTick, onBeforeUnmount, ref } from 'vue';
import { useRoute, useRouter } from 'vue-router';
import { pora } from '../api/pora';
import { ApiError } from '../api/client';
import type { SocialProvider } from '../api/types';
import { useContent } from '../content';
import { formatPhone, looksLikeEmail, parseDestination } from '../domain/destination';
import { socialProviders } from '../domain/socialAuth';
import { t } from '../i18n';
import { nextPath } from '../router';
import { useSession } from '../stores/session';
import AuthFrame from '../ui/AuthFrame.vue';
import { errorText } from '../ui/feedback';
import { vFocus } from '../ui/focus';
import SocialButtons from '../ui/SocialButtons.vue';
import SoftFold from '../ui/SoftFold.vue';

const RESEND_SECONDS = 30;
const CODE_LENGTH = 6;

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
const providers = ref<SocialProvider[] | null>(null);
void socialProviders().then((enabled) => (providers.value = enabled));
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
  <AuthFrame>
    <form v-if="!destination" class="stack folds step" novalidate @submit.prevent="send">
      <div><h1>{{ t('authTitle') }}</h1><p class="muted">{{ t('authSubtitle') }}</p></div>
      <input
        class="field ym-hide-content" :value="input" type="text" maxlength="254" inputmode="email" name="username" autocomplete="username" autocapitalize="none" spellcheck="false" v-focus
        placeholder="+7 900 000-00-00" :aria-label="t('authSubtitle')" :aria-invalid="!!error" aria-describedby="login-error" @input="onInput"
      />
      <SoftFold :open="!!input"><p class="small muted">{{ t('authPhoneSendOtp', { isPhone: String(isPhone) }) }}</p></SoftFold>
      <SoftFold :open="!!error"><p id="login-error" class="danger" role="alert">{{ error }}</p></SoftFold>
      <button class="btn primary" :disabled="busy">{{ t('authJoinButton') }}</button>
      <RouterLink class="btn text" :to="{ name: 'PasswordAuthRoute', query: route.query }">{{ t('authPasswordSignIn') }}</RouterLink>
      <SocialButtons :providers="providers" />
      <div class="small muted center terms">
        <p>{{ t('authPrivatePolicy') }}</p>
        <p class="links"><template v-if="content"><RouterLink to="/terms" target="_blank">{{ content.footer.terms }}</RouterLink><RouterLink to="/privacy" target="_blank">{{ content.footer.privacy }}</RouterLink></template></p>
      </div>
    </form>
    <form v-else class="stack folds step" novalidate @submit.prevent="verify">
      <div>
        <h1>{{ t('otpTitle') }}</h1>
        <p class="muted">{{ t('otpEnterCodeSentTo') }} {{ looksLikeEmail(destination) ? destination : formatPhone(destination) }}</p>
      </div>
      <input
        ref="codeField" class="field code" :value="code" inputmode="numeric" autocomplete="one-time-code" :readonly="busy"
        :aria-label="t('otpTitle')" :aria-invalid="!!error" aria-describedby="code-error" @input="onCode"
      />
      <SoftFold :open="!!error"><p id="code-error" class="danger" role="alert">{{ error }}</p></SoftFold>
      <button class="btn primary" :disabled="busy">{{ t('otpVerifyButton') }}</button>
      <button class="btn text" type="button" :disabled="busy || wait > 0" @click="send">{{ wait > 0 ? t('sendAgainAfter', { seconds: wait }) : t('otpResend') }}</button>
      <button class="btn text" type="button" :disabled="busy" @click="destination = ''; error = ''">{{ t('back') }}</button>
    </form>
  </AuthFrame>
</template>

<style scoped>
h1 { margin-bottom: 8px; }
.code { font-size: 2rem; font-weight: 500; text-align: center; letter-spacing: 0.35em; text-indent: 0.35em; }
.step { animation: fade-in 0.3s ease-out; }
.links { min-height: 35px; }
.terms { white-space: pre-line; }
.terms a { display: inline-block; padding: 8px; text-decoration: underline; text-underline-offset: 3px; }
</style>
