<script setup lang="ts">
/** Завершение входа, восстановления и привязки: код приходит в адресе или вводится вручную. */
import { computed, onBeforeUnmount, ref, watch } from 'vue';
import { useRoute, useRouter } from 'vue-router';
import { ApiError, hasSession } from '../api/client';
import { pora } from '../api/pora';
import { newPasswordError } from '../domain/signInRules';
import { ATTEMPT_KEY, browser, clearAttempt, providerNames, readAttempt, socialError } from '../domain/socialAuth';
import { t } from '../i18n';
import { safeInternalPath } from '../router';
import { useSession } from '../stores/session';
import AuthFrame from '../ui/AuthFrame.vue';
import ErrorBlock from '../ui/ErrorBlock.vue';
import { note, type Failure } from '../ui/failure';
import { showToast } from '../ui/feedback';
import PasswordField from '../ui/PasswordField.vue';

const CODE_LENGTH = 6;
const BOT_CODE = /^\d{6}$/;
const SETTINGS = '/settings/password';

const session = useSession();
const route = useRoute();
const router = useRouter();
const attempt = ref(readAttempt());
const code = ref('');
/** Код открылся в другом браузере, например внутри Telegram: вход начат не здесь. */
const foreignCode = ref('');
const cancelled = ref(false);
const password = ref('');
const passwordError = ref('');
const error = ref<Failure | null>(null);
const busy = ref(false);

const linking = computed(() => attempt.value?.purpose === 'link');
const recovering = computed(() => attempt.value?.purpose === 'recover');
const byTelegram = computed(() => attempt.value?.provider === 'telegram');
const provider = computed(() => (attempt.value ? providerNames[attempt.value.provider] : ''));
const back = computed(() => {
  if (linking.value) return SETTINGS;
  const next = attempt.value?.next ?? '/';
  return { name: 'AuthRoute', query: next === '/' ? {} : { next } };
});
const title = computed(() => {
  if (recovering.value) return t('socialRecoverTitle');
  return linking.value ? t('socialLinkTitle') : t('socialSignInWith', { provider: provider.value });
});
const action = computed(() => {
  if (recovering.value) return t('socialRecoverButton');
  return linking.value ? t('socialLinkButton') : t('socialContinue');
});

/** Шесть цифр присылает только бот: Google и Apple возвращают длинный код. */
const hasCode = computed(() => (byTelegram.value ? code.value.length === CODE_LENGTH : !!code.value));

/** Входить нужно гостю, привязывать — вошедшему. */
const outOfPlace = (): boolean => !!attempt.value && linking.value !== hasSession();

function open(hash: string): void {
  if (outOfPlace()) {
    const target = hasSession() ? attempt.value!.next : back.value;
    clearAttempt();
    void router.replace(target);
  } else if (hash) {
    accept(new URLSearchParams(hash.slice(1)).get('code'));
  } else if (!attempt.value) {
    leave();
  }
}

/** Завершать здесь нечего. */
function leave(): void {
  void router.replace(hasSession() ? '/' : { name: 'AuthRoute' });
}

function accept(received: string | null): void {
  // Одноразовый код не должен оставаться в адресе и истории.
  void router.replace({ name: 'SocialAuthRoute' });
  if (!received) {
    cancelled.value = true;
    clearAttempt();
  } else if (!attempt.value) {
    if (BOT_CODE.test(received)) foreignCode.value = received;
    else leave();
  } else {
    code.value = received;
    if (!recovering.value) void submit();
  }
}

/** Вход завершили в соседней вкладке, которую открыл бот. */
function onStorage({ key, newValue }: StorageEvent): void {
  if (key !== ATTEMPT_KEY || newValue || busy.value || !attempt.value || !hasSession()) return;
  // Полная загрузка: эта вкладка ещё не знает о новом сеансе.
  browser.leave(linking.value ? SETTINGS : safeInternalPath(attempt.value.next));
}
addEventListener('storage', onStorage);
onBeforeUnmount(() => removeEventListener('storage', onStorage));

function onCode(event: Event): void {
  const field = event.target as HTMLInputElement;
  code.value = field.value.replace(/\D/g, '').slice(0, CODE_LENGTH);
  field.value = code.value;
  error.value = null;
  if (hasCode.value && !recovering.value) void submit();
}

async function submit(): Promise<void> {
  const current = attempt.value;
  if (busy.value || !current) return;
  error.value = hasCode.value ? null : note('otpValidationLength');
  passwordError.value = recovering.value ? newPasswordError(password.value, '') : '';
  if (error.value || passwordError.value) return;
  busy.value = true;
  try {
    const proof = { secret: current.secret, code: code.value };
    if (current.purpose === 'link') {
      await pora.socialLinkComplete(proof);
      clearAttempt();
      showToast(t('telegramLinked'), 'success');
      await router.replace(SETTINGS);
      return;
    }
    const isNew = recovering.value ? await session.recover({ ...proof, password: password.value }) : await session.signInWithSocial(proof);
    clearAttempt();
    if (isNew) await router.replace({ name: 'UserCreateProfileRoute', query: { next: current.next } });
    else {
      session.start();
      await router.replace(current.next);
    }
  } catch (e) {
    error.value = socialError(e);
    // При сбое связи код ещё действует: его можно отправить снова.
    if (e instanceof ApiError && !e.isNetwork && e.status !== 429) code.value = '';
  } finally {
    busy.value = false;
  }
}

open(route.hash);
watch(() => route.hash, (hash) => { if (hash) open(hash); });
</script>

<template>
  <AuthFrame>
    <div v-if="cancelled" class="stack">
      <h1 role="alert">{{ t('socialCancelled') }}</h1>
      <RouterLink class="btn primary" :to="back">{{ t('back') }}</RouterLink>
    </div>
    <div v-else-if="foreignCode" class="stack">
      <div><h1>{{ t('socialCodeTitle') }}</h1><p class="muted">{{ t('socialCodeElsewhere') }}</p></div>
      <output class="code center">{{ foreignCode }}</output>
    </div>
    <form v-else-if="attempt" class="stack folds" novalidate @submit.prevent="submit">
      <div><h1>{{ title }}</h1><p class="muted">{{ t(byTelegram ? 'socialTelegramSubtitle' : 'socialWaitSubtitle') }}</p></div>
      <template v-if="byTelegram">
        <a v-if="!hasCode" class="btn primary" :href="attempt.url" target="_blank" rel="noopener noreferrer">{{ t('socialOpen', { provider }) }}</a>
        <label class="label">
          {{ t('socialCodeTitle') }}
          <input
            class="field code center" :value="code" inputmode="numeric" autocomplete="one-time-code" placeholder="000000" :readonly="busy"
            :aria-invalid="!!error" aria-describedby="social-error" @input="onCode"
          />
        </label>
      </template>
      <PasswordField v-if="recovering && hasCode" v-model="password" :label="t('passwordNewLabel')" autocomplete="new-password" :error="passwordError" :hint="t('passwordTooShort')" />
      <ErrorBlock id="social-error" :failure="error" />
      <button v-if="hasCode" class="btn primary" :disabled="busy">{{ action }}</button>
      <a v-else-if="!byTelegram && !error" class="btn primary" :href="attempt.url">{{ t('socialOpen', { provider }) }}</a>
      <RouterLink class="btn text" :to="back" @click="clearAttempt">{{ t('back') }}</RouterLink>
    </form>
  </AuthFrame>
</template>

<style scoped>
h1 { margin-bottom: 8px; }
.code { font-size: 2rem; font-weight: 500; letter-spacing: 0.35em; text-indent: 0.35em; }
</style>
