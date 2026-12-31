<script setup lang="ts">
import { PhX } from '@phosphor-icons/vue';
import { reactive, ref } from 'vue';
import { useRouter } from 'vue-router';
import { aiConfig } from '../domain/aiConfig';
import { predefinedTopics, readTopics, saveTopics } from '../domain/tips';
import { t } from '../i18n';
import { useSession } from '../stores/session';
import { showError, showToast } from '../ui/feedback';
import PageHeader from '../ui/PageHeader.vue';

const session = useSession();
const router = useRouter();
const topics = reactive(readTopics());
const newTopic = ref('');
const open = ref(false);
const config = reactive(aiConfig.read());

function toggle(key: string): void {
  topics.off = topics.off.includes(key) ? topics.off.filter((k) => k !== key) : [...topics.off, key];
  saveTopics(topics);
}
function addTopic(): void {
  const text = newTopic.value.trim();
  if (text && !topics.custom.includes(text)) topics.custom.push(text);
  newTopic.value = '';
  saveTopics(topics);
}
function removeTopic(text: string): void {
  topics.custom = topics.custom.filter((x) => x !== text);
  saveTopics(topics);
}

async function openConfig(): Promise<void> {
  try {
    if (await session.hasPremium()) open.value = !open.value;
    else await router.push({ name: 'PremiumRoute', query: { from: 'ai_config' } });
  } catch (e) {
    showError(e, undefined, openConfig);
  }
}
function save(): void {
  if (!config.key.trim()) config.chat = config.tips = '';
  aiConfig.save(config);
  showToast(t('aiConfigSaved'), 'success');
}
function reset(): void {
  aiConfig.reset();
  Object.assign(config, aiConfig.read());
  showToast(t('aiConfigResetDone'), 'success');
}
</script>

<template>
  <div class="page narrow stack">
    <PageHeader up="/settings" :title="t('advancedSettings')" />
    <div class="rows">
      <button class="line" type="button" :aria-expanded="open" @click="openConfig"><span>{{ t('aiConfigRow') }}<br /><span class="small muted">{{ t('aiConfigRowSubtitle') }}</span></span></button>
    </div>
    <form v-if="open" class="stack" @submit.prevent="save">
      <p class="muted">{{ t('aiConfigIntro') }}</p>
      <label class="label">{{ t('aiConfigApiKeyLabel') }}<input v-model="config.key" class="field ym-hide-content" type="password" maxlength="256" autocomplete="off" :placeholder="t('aiConfigApiKeyHint')" /></label>
      <p v-if="!config.key.trim()" class="small muted">{{ t('aiConfigNeedKeyNote') }}</p>
      <label class="label">{{ t('aiConfigPoraModelLabel') }}<input v-model="config.chat" class="field" maxlength="120" :disabled="!config.key.trim()" :placeholder="t('aiConfigPoraModelHint')" /></label>
      <label class="label">{{ t('aiConfigTipsModelLabel') }}<input v-model="config.tips" class="field" maxlength="120" :disabled="!config.key.trim()" :placeholder="t('aiConfigTipsModelHint')" /></label>
      <details><summary>{{ t('aiConfigInfoTitle') }}</summary><p class="small muted">{{ t('aiConfigInfoBody') }}</p></details>
      <button class="btn primary">{{ t('save') }}</button>
      <button class="btn text" type="button" @click="reset">{{ t('aiConfigReset') }}</button>
    </form>
    <section class="stack">
      <div><h2>{{ t('tipTopicsSectionTitle') }}</h2><p class="muted">{{ t('tipTopicsSectionDescription') }}</p></div>
      <div class="wrap">
        <button v-for="key in predefinedTopics" :key="key" class="chip" type="button" :aria-pressed="!topics.off.includes(key)" @click="toggle(key)">{{ t(key) }}</button>
      </div>
      <ul v-if="topics.custom.length" class="rows">
        <li v-for="text in topics.custom" :key="text" class="line"><span class="grow">{{ text }}</span><button class="icon-btn" type="button" :aria-label="`${t('delete')}: ${text}`" @click="removeTopic(text)"><PhX :size="18" /></button></li>
      </ul>
      <p v-if="topics.off.length === predefinedTopics.length && !topics.custom.length" class="muted">{{ t('tipTopicsEmpty') }}</p>
      <form class="row" @submit.prevent="addTopic">
        <input v-model="newTopic" class="field" maxlength="60" :placeholder="t('tipTopicsAddCustom')" :aria-label="t('tipTopicsAddCustom')" />
        <button class="btn" :disabled="!newTopic.trim()">{{ t('listAdd') }}</button>
      </form>
    </section>
  </div>
</template>

<style scoped>
details p { margin-top: 8px; white-space: pre-line; }
summary { min-height: 44px; align-content: center; cursor: pointer; font-weight: 500; }
</style>
