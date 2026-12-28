<script setup lang="ts">
import { PhArrowUp, PhFlag } from '@phosphor-icons/vue';
import { computed, nextTick, ref } from 'vue';
import { useRouter } from 'vue-router';
import { ApiError } from '../api/client';
import { track } from '../api/events';
import { pora } from '../api/pora';
import { addIngredients } from '../domain/addItems';
import { askPora, extractRecipe, type ChatMessage, type Recipe } from '../domain/assistant';
import { locale, t, type MessageKey } from '../i18n';
import { useGroups } from '../stores/groups';
import { useSession } from '../stores/session';
import { useStatistics } from '../stores/statistics';
import { useUsage } from '../stores/usage';
import ErrorBlock from '../ui/ErrorBlock.vue';
import { aiFailure, loadFailure, type Failure } from '../ui/failure';
import { showError, showFailure, showToast } from '../ui/feedback';
import ClipArt from '../ui/ClipArt.vue';
import ListPickerSheet from '../ui/ListPickerSheet.vue';
import MarkdownText from '../ui/MarkdownText.vue';
import PageHeader from '../ui/PageHeader.vue';

const SAMPLES = 14;
const SHOWN_SAMPLES = 4;

interface Bubble extends ChatMessage {
  /** Текст без служебного блока с рецептом. */
  text: string;
  recipe?: Recipe | null;
  reported?: boolean;
}

const router = useRouter();
const session = useSession();
const statistics = useStatistics();
const groups = useGroups();
const usage = useUsage();
const ready = ref(false);
const messages = ref<Bubble[]>([]);
const input = ref('');
const busy = ref(false);
const error = ref<Failure | null>(null);
const saving = ref<Recipe | null>(null);
const samples = Array.from({ length: SAMPLES }, (_, i) => `chatSample${i + 1}` as MessageKey)
  .map((key) => ({ key, order: Math.random() }))
  .sort((a, b) => a.order - b.order)
  .slice(0, SHOWN_SAMPLES)
  .map(({ key }) => key);

async function open(): Promise<void> {
  error.value = null;
  try {
    if (!(await session.hasPremium())) {
      await router.replace({ name: 'PremiumRoute', query: { from: 'ai_chat' } });
      return;
    }
    ready.value = true;
    track('ai_chat_opened');
    void statistics.load();
  } catch (e) {
    error.value = loadFailure(e);
  }
}
void open();

const summary = computed(() => {
  const products = statistics.popular.slice(0, 8);
  if (!products.length) return undefined;
  const soon = products.filter((p) => p['current-day'] >= 0.8).slice(0, 4);
  const names = (list: typeof products) => list.map((p) => p.name).join(', ');
  return `Frequently bought: ${names(products)}.${soon.length ? ` Likely running out soon: ${names(soon)}.` : ''}`;
});

async function scroll(): Promise<void> {
  await nextTick();
  window.scrollTo({ top: document.body.scrollHeight });
}

async function answer(): Promise<void> {
  busy.value = true;
  error.value = null;
  void scroll();
  try {
    const content = await askPora({
      history: messages.value.map(({ role, content }) => ({ role, content })),
      language: locale.value,
      summary: summary.value,
      products: statistics.products,
      brief: statistics.brief,
    });
    const { text, recipe } = await extractRecipe(content);
    messages.value.push({ role: 'assistant', content, text, recipe });
  } catch (e) {
    error.value = aiFailure(e);
  } finally {
    busy.value = false;
    void scroll();
  }
}

async function send(text = input.value): Promise<void> {
  const content = text.trim();
  if (!content || busy.value) return;
  input.value = '';
  // Вопрос без ответа заменяем новым, чтобы в истории не было двух подряд.
  if (messages.value.at(-1)?.role === 'user') messages.value.pop();
  messages.value.push({ role: 'user', content, text: content });
  usage.record('ai-messages');
  track('ai_message_sent');
  await answer();
}

async function report(index: number): Promise<void> {
  const bubble = messages.value[index]!;
  bubble.reported = true;
  try {
    await pora.support('AI content report', `Question:\n${messages.value[index - 1]?.content ?? ''}\n\nAnswer:\n${bubble.content}`);
    showToast(t('chatReportSent'), 'success');
  } catch (e) {
    bubble.reported = false;
    showError(e, 'chatReportFailed', () => report(index));
  }
}

async function addRecipe(list: string): Promise<void> {
  const { ingredients } = saving.value!;
  saving.value = null;
  const { failure } = await addIngredients(list, ingredients);
  if (failure) showFailure(failure);
  else showToast(t('predictionsAdded'), 'success');
}

async function createFor(shared: boolean): Promise<void> {
  const { title } = saving.value!;
  try {
    await addRecipe(await groups.create([...(title || t('newList'))].slice(0, 60).join(''), shared));
  } catch (e) {
    saving.value = null;
    if (e instanceof ApiError && e.code === 'LIST_LIMIT_REACHED') await router.push({ name: 'PremiumRoute', query: { from: 'list_limit' } });
    else showError(e);
  }
}
</script>

<template>
  <div class="page narrow chat">
    <PageHeader up="/pora" title="Pora AI" />
    <div v-if="ready" class="stack feed">
      <template v-if="!messages.length">
        <ClipArt clip="helper" />
        <button v-for="key in samples" :key="key" class="card sample" type="button" @click="send(t(key))">{{ t(key) }}</button>
      </template>
      <div v-for="(message, i) in messages" :key="i" class="bubble" :class="message.role">
        <p v-if="message.role === 'user'">{{ message.text }}</p>
        <MarkdownText v-else :text="message.text" />
        <div v-if="message.role === 'assistant'" class="wrap tools">
          <button v-if="message.recipe" class="btn primary" type="button" @click="saving = message.recipe">{{ t('chatImportRecipeCta') }}</button>
          <button v-if="!message.reported" class="btn text report" type="button" @click="report(i)"><PhFlag :size="16" />{{ t('chatReportAi') }}</button>
        </div>
      </div>
      <p v-if="busy" class="muted" role="status">{{ t('chatTyping') }}</p>
    </div>
    <ErrorBlock :page="!ready" class="problem" :failure="error" :retry="ready ? answer : open" />
    <div v-if="!ready && !error" class="spinner" role="status" />
    <form v-if="ready" class="input" @submit.prevent="send()">
      <p class="small muted center">{{ t('aiDisclaimer') }}</p>
      <div class="row">
        <input v-model="input" class="field" maxlength="2000" autocomplete="off" :placeholder="t('chatInputHint')" :aria-label="t('chatInputHint')" />
        <button class="btn primary" :disabled="busy || !input.trim()" :aria-label="t('notifySend')"><PhArrowUp :size="24" /></button>
      </div>
    </form>
  </div>
  <ListPickerSheet v-if="saving" can-create @close="saving = null" @pick="addRecipe" @create="createFor" />
</template>

<style scoped>
.chat { --fold-gap: 0px; display: flex; flex-direction: column; min-height: calc(100dvh - 73px - env(safe-area-inset-bottom)); padding-bottom: 0; }
.feed { padding-bottom: 16px; }
.sample { width: 100%; text-align: left; }
.bubble { max-width: 88%; padding: 12px 16px; border-radius: 18px; background: var(--surface); justify-self: start; overflow-wrap: anywhere; transform-origin: bottom left; animation: pop-in 0.35s var(--ease-out) backwards; }
.bubble.user { transform-origin: bottom right; justify-self: end; background: var(--ink); color: var(--ink-inverse); white-space: pre-line; }
.tools { align-items: center; margin-top: 8px; }
.tools .btn { min-height: 44px; padding: 8px 14px; font-size: 0.9375rem; }
.tools .report { margin-left: -14px; color: var(--muted); font-weight: 400; }
.tools .primary + .report { margin-left: 0; }
.chat :deep(.problem) { margin-bottom: 16px; }
.input { position: sticky; bottom: calc(72px + env(safe-area-inset-bottom)); display: grid; gap: 8px; margin: auto -20px 0; padding: 8px 20px 12px; background: var(--bg); }
.input .btn { flex: none; width: 56px; padding: 0; }
@media (min-width: 900px) { .chat { min-height: 100dvh; } .input { bottom: 0; padding-bottom: 24px; } }
</style>
