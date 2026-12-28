<script setup lang="ts">
import { computed, reactive, ref } from 'vue';
import { useRoute, useRouter } from 'vue-router';
import type { SocialProvider } from '../api/types';
import { loginError, newPasswordError, signInError } from '../domain/signInRules';
import { beginSocial, socialError, socialProviders } from '../domain/socialAuth';
import { t } from '../i18n';
import { nextPath } from '../router';
import { useSession } from '../stores/session';
import AuthFrame from '../ui/AuthFrame.vue';
import ErrorBlock from '../ui/ErrorBlock.vue';
import type { Failure } from '../ui/failure';
import LoginField from '../ui/LoginField.vue';
import PasswordField from '../ui/PasswordField.vue';
import SocialButtons from '../ui/SocialButtons.vue';
import SoftFold from '../ui/SoftFold.vue';

const session = useSession();
const route = useRoute();
const router = useRouter();
const creating = ref(false);
const login = ref('');
const password = ref('');
const errors = reactive({ login: '', password: '' });
const failure = ref<Failure | null>(null);
const busy = ref(false);
const providers = ref<SocialProvider[] | null>(null);
void socialProviders().then((enabled) => (providers.value = enabled));
/** Пароль восстанавливается только через бота. */
const canRecover = computed(() => !!providers.value?.includes('telegram'));

async function recover(): Promise<void> {
  if (busy.value) return;
  busy.value = true;
  failure.value = null;
  try {
    await beginSocial({ provider: 'telegram', purpose: 'recover', next: nextPath(route) });
    await router.push({ name: 'SocialAuthRoute' });
  } catch (e) {
    failure.value = socialError(e);
  } finally {
    busy.value = false;
  }
}

function toggle(): void {
  creating.value = !creating.value;
  Object.assign(errors, { login: '', password: '' });
  failure.value = null;
}

async function submit(): Promise<void> {
  if (busy.value) return;
  const account = { login: login.value, password: password.value };
  failure.value = null;
  errors.login = loginError(account.login);
  if (creating.value) errors.password = newPasswordError(account.password, account.login);
  else errors.password = account.password ? '' : t('passwordRequired');
  if (errors.login || errors.password) return;
  busy.value = true;
  try {
    if (creating.value) {
      await session.register(account);
      await router.replace({ name: 'UserCreateProfileRoute', query: route.query });
    } else {
      await session.signInWithPassword(account);
      session.start();
      await router.replace(nextPath(route));
    }
  } catch (e) {
    failure.value = signInError(e, 'passwordWrong', 'signInFailed');
  } finally {
    busy.value = false;
  }
}
</script>

<template>
  <AuthFrame>
    <form class="stack folds" novalidate @submit.prevent="submit">
      <div>
        <h1>{{ t(creating ? 'passwordRegisterTitle' : 'passwordSignInTitle') }}</h1>
        <p class="muted">{{ t(creating ? 'passwordRegisterSubtitle' : 'passwordSignInSubtitle') }}</p>
      </div>
      <LoginField v-model="login" :error="errors.login" />
      <PasswordField v-model="password" :label="t('passwordLabel')" :autocomplete="creating ? 'new-password' : 'current-password'" :error="errors.password" :hint="creating ? t('passwordTooShort') : ''" />
      <SoftFold :open="creating"><p class="small muted">{{ t(canRecover ? 'passwordRecoverHint' : 'passwordNoRecovery') }}</p></SoftFold>
      <ErrorBlock :failure="failure" />
      <button class="btn primary" :disabled="busy">{{ t(creating ? 'passwordRegisterButton' : 'passwordSignInButton') }}</button>
      <SoftFold :open="!creating && (!providers || canRecover)">
        <button v-if="canRecover" class="btn text block recover" type="button" data-recover :disabled="busy" @click="recover">{{ t('passwordForgot') }}</button>
        <span v-else class="btn block waiting" aria-hidden="true" />
      </SoftFold>
      <button class="btn text" type="button" :disabled="busy" @click="toggle">{{ t(creating ? 'passwordToSignIn' : 'passwordToRegister') }}</button>
      <RouterLink class="btn text" :to="{ name: 'AuthRoute', query: route.query }">{{ t('back') }}</RouterLink>
      <SocialButtons :providers="providers" />
    </form>
  </AuthFrame>
</template>

<style scoped>
h1 { margin-bottom: 8px; }
.recover { animation: fade-in 0.35s ease-out; }
.recover, .waiting { vertical-align: top; }
.waiting { min-height: 44px; visibility: hidden; }
</style>
