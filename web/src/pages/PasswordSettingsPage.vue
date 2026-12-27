<script setup lang="ts">
import { reactive, ref } from 'vue';
import { useRouter } from 'vue-router';
import { pora } from '../api/pora';
import { loginError, newPasswordError, signInError } from '../domain/signInRules';
import { t } from '../i18n';
import { useSession } from '../stores/session';
import { errorText, showToast } from '../ui/feedback';
import LoginField from '../ui/LoginField.vue';
import PageHeader from '../ui/PageHeader.vue';
import PasswordField from '../ui/PasswordField.vue';
import TelegramLink from '../ui/TelegramLink.vue';

const session = useSession();
const router = useRouter();
const loaded = ref(false);
/** Пароль уже задан: для смены нужен текущий. */
const exists = ref(false);
const login = ref('');
const current = ref('');
const password = ref('');
const errors = reactive({ login: '', current: '', password: '', form: '' });
const busy = ref(false);

async function load(): Promise<void> {
  errors.form = '';
  try {
    login.value = (await pora.passwordInfo()).login;
    exists.value = !!login.value;
    loaded.value = true;
  } catch (e) {
    errors.form = errorText(e);
  }
}
void load();

async function save(): Promise<void> {
  if (busy.value) return;
  errors.form = '';
  errors.login = loginError(login.value);
  errors.current = exists.value && !current.value ? t('passwordRequired') : '';
  errors.password = newPasswordError(password.value, login.value);
  if (errors.login || errors.current || errors.password) return;
  busy.value = true;
  try {
    await session.setPassword({ login: login.value, password: password.value }, exists.value ? current.value : undefined);
    showToast(t('passwordSaved'));
    await router.replace('/settings');
  } catch (e) {
    errors.form = signInError(e, 'passwordCurrentWrong', 'changeFailed');
  } finally {
    busy.value = false;
  }
}
</script>

<template>
  <div class="page narrow stack">
    <PageHeader up="/settings" :title="t('passwordSignInTitle')" />
    <form v-if="loaded" class="stack" novalidate @submit.prevent="save">
      <p class="muted">{{ t('passwordSettingsSubtitle') }}</p>
      <LoginField v-model="login" :error="errors.login" />
      <PasswordField v-if="exists" v-model="current" :label="t('passwordCurrentLabel')" autocomplete="current-password" :error="errors.current" />
      <PasswordField v-model="password" :label="t(exists ? 'passwordNewLabel' : 'passwordLabel')" autocomplete="new-password" :error="errors.password" :hint="t('passwordTooShort')" />
      <p v-if="errors.form" class="danger" role="alert">{{ errors.form }}</p>
      <button class="btn primary" :disabled="busy">{{ t('save') }}</button>
    </form>
    <div v-else-if="errors.form" class="stack center" role="alert">
      <p class="muted">{{ errors.form }}</p>
      <button class="btn" type="button" @click="load">{{ t('retry') }}</button>
    </div>
    <div v-else class="spinner" role="status" />
    <TelegramLink v-if="loaded" :has-password="exists" />
  </div>
</template>
