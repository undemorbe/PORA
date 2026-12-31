<script setup lang="ts">
/** Привязка Telegram для восстановления доступа. Скрыта, если на сервере нет бота. */
import { PhCheckCircle, PhTelegramLogo } from '@phosphor-icons/vue';
import { ref } from 'vue';
import { useRouter } from 'vue-router';
import { pora } from '../api/pora';
import { beginSocial, socialError, socialProviders } from '../domain/socialAuth';
import { t } from '../i18n';
import ErrorBlock from './ErrorBlock.vue';
import type { Failure } from './failure';
import PasswordField from './PasswordField.vue';

const props = defineProps<{ hasPassword: boolean }>();

const router = useRouter();
/** null — недоступно или ещё не загружено. */
const linked = ref<boolean | null>(null);
const password = ref('');
const passwordError = ref('');
const error = ref<Failure | null>(null);
const busy = ref(false);

async function load(): Promise<void> {
  if (!(await socialProviders()).includes('telegram')) return;
  linked.value = (await pora.socialLinks()).providers.includes('telegram');
}
// Без ответа блок просто не появится: пароль меняется и без него.
void load().catch(() => undefined);

async function link(): Promise<void> {
  if (busy.value) return;
  error.value = null;
  passwordError.value = props.hasPassword && !password.value ? t('passwordRequired') : '';
  if (passwordError.value) return;
  busy.value = true;
  try {
    await beginSocial({ provider: 'telegram', purpose: 'link', next: '/settings/password', password: props.hasPassword ? password.value : undefined });
    await router.push({ name: 'SocialAuthRoute' });
  } catch (e) {
    error.value = socialError(e);
  } finally {
    busy.value = false;
  }
}
</script>

<template>
  <form v-if="linked !== null" class="card stack folds" :class="{ linked }" novalidate data-telegram @submit.prevent="link">
    <div class="row">
      <PhTelegramLogo :size="28" weight="fill" aria-hidden="true" />
      <div class="grow">
        <h2>{{ t('telegramRecovery') }}</h2>
        <p class="small muted">{{ t(linked ? 'telegramLinkedUse' : 'telegramLinkHint') }}</p>
        <span v-if="linked" class="badge small"><PhCheckCircle :size="18" weight="fill" aria-hidden="true" />{{ t('telegramLinkedBadge') }}</span>
      </div>
    </div>
    <PasswordField v-if="hasPassword" v-model="password" :label="t('passwordCurrentLabel')" autocomplete="current-password" :error="passwordError" />
    <ErrorBlock :failure="error" />
    <button class="btn" :disabled="busy">{{ t(linked ? 'telegramLinkOther' : 'socialLinkButton') }}</button>
  </form>
</template>

<style scoped>
.card :deep(.field), .btn { background: var(--bg); }
.linked { box-shadow: inset 0 0 0 2px var(--success); }
.badge { display: inline-flex; align-items: center; gap: 6px; margin-top: 8px; padding: 5px 10px; border-radius: 10px; background: var(--success); color: #fff; }
</style>
