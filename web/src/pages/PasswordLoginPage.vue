<script setup lang="ts">
import { reactive, ref } from 'vue';
import { useRoute, useRouter } from 'vue-router';
import { loginError, newPasswordError, signInError } from '../domain/signInRules';
import { t } from '../i18n';
import { nextPath } from '../router';
import { useSession } from '../stores/session';
import AuthFrame from '../ui/AuthFrame.vue';
import LoginField from '../ui/LoginField.vue';
import PasswordField from '../ui/PasswordField.vue';

const session = useSession();
const route = useRoute();
const router = useRouter();
const creating = ref(false);
const login = ref('');
const password = ref('');
const errors = reactive({ login: '', password: '', form: '' });
const busy = ref(false);

function toggle(): void {
  creating.value = !creating.value;
  Object.assign(errors, { login: '', password: '', form: '' });
}

async function submit(): Promise<void> {
  if (busy.value) return;
  const account = { login: login.value, password: password.value };
  errors.form = '';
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
    errors.form = signInError(e, 'passwordWrong', 'signInFailed');
  } finally {
    busy.value = false;
  }
}
</script>

<template>
  <AuthFrame>
    <form class="stack" novalidate @submit.prevent="submit">
      <div>
        <h1>{{ t(creating ? 'passwordRegisterTitle' : 'passwordSignInTitle') }}</h1>
        <p class="muted">{{ t(creating ? 'passwordRegisterSubtitle' : 'passwordSignInSubtitle') }}</p>
      </div>
      <LoginField v-model="login" :error="errors.login" />
      <PasswordField v-model="password" :label="t('passwordLabel')" :autocomplete="creating ? 'new-password' : 'current-password'" :error="errors.password" :hint="creating ? t('passwordTooShort') : ''" />
      <p v-if="creating" class="small muted">{{ t('passwordNoRecovery') }}</p>
      <p v-if="errors.form" class="danger" role="alert">{{ errors.form }}</p>
      <button class="btn primary" :disabled="busy">{{ t(creating ? 'passwordRegisterButton' : 'passwordSignInButton') }}</button>
      <button class="btn text" type="button" :disabled="busy" @click="toggle">{{ t(creating ? 'passwordToSignIn' : 'passwordToRegister') }}</button>
      <RouterLink class="btn text" :to="{ name: 'AuthRoute', query: route.query }">{{ t('back') }}</RouterLink>
    </form>
  </AuthFrame>
</template>

<style scoped>
h1 { margin-bottom: 8px; }
</style>
