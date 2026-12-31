<script setup lang="ts">
import { PhCaretDown, PhCopy, PhEnvelopeSimple } from '@phosphor-icons/vue';
import { ref } from 'vue';
import { useContent } from '../content';
import { SUPPORT_EMAIL } from '../content/contacts';
import { useSession } from '../stores/session';
import ClipArt from '../ui/ClipArt.vue';
import { showToast } from '../ui/feedback';
import SiteFooter from '../ui/SiteFooter.vue';
import SiteHeader from '../ui/SiteHeader.vue';
import SupportSheet from '../ui/SupportSheet.vue';
import { useTitle } from '../ui/title';

const content = useContent();
const session = useSession();
const writing = ref(false);
useTitle(() => content.value?.support.title);

async function copy(): Promise<void> {
  try {
    await navigator.clipboard.writeText(SUPPORT_EMAIL);
    showToast(content.value!.support.copied, 'success');
  } catch {
    // Буфер запрещён — адрес и так виден, его можно выделить.
  }
}
</script>

<template>
  <SiteHeader />
  <div v-if="content" class="page support">
    <header>
      <ClipArt class="face" clip="helper" :size="200" />
      <div class="stack">
        <h1>{{ content.support.title }}</h1>
        <p class="intro">{{ content.support.intro }}</p>
        <!-- Письмо из формы сервер принимает только от вошедших. -->
        <button v-if="session.signedIn" class="btn primary write" type="button" @click="writing = true">{{ content.support.write }}</button>
      </div>
    </header>
    <section class="card mail">
      <PhEnvelopeSimple :size="28" aria-hidden="true" />
      <div class="grow">
        <h2 class="small muted">{{ content.support.email }}</h2>
        <a :href="`mailto:${SUPPORT_EMAIL}`">{{ SUPPORT_EMAIL }}</a>
        <p class="small muted">{{ content.support.emailHint }}</p>
      </div>
      <button class="icon-btn" type="button" :aria-label="content.support.copy" @click="copy"><PhCopy :size="24" /></button>
    </section>
    <section class="stack">
      <h2>{{ content.support.faqTitle }}</h2>
      <div class="rows">
        <details v-for="item in content.support.faq" :key="item.question">
          <summary class="line"><span class="grow">{{ item.question }}</span><PhCaretDown :size="18" aria-hidden="true" /></summary>
          <p>{{ item.answer }}</p>
        </details>
      </div>
    </section>
  </div>
  <div v-else class="spinner" role="status" />
  <SiteFooter />
  <SupportSheet v-if="writing" @close="writing = false" />
</template>

<style scoped>
.support { display: grid; grid-template-columns: minmax(0, 1fr); gap: 32px; max-width: 760px; min-height: 70dvh; padding-bottom: 72px; align-content: start; }
.support > header { display: grid; gap: 8px; }
.face { margin: 0; }
h1 { font-size: clamp(2rem, 6vw, 3.25rem); }
.intro { max-width: 46ch; font-size: 1.125rem; }
.write { justify-self: start; }
.mail { display: flex; align-items: flex-start; gap: 14px; padding: 20px; }
.mail svg { flex: none; }
.mail .grow { min-width: 0; }
.mail h2 { font-weight: 400; }
.mail a { display: inline-block; overflow-wrap: anywhere; margin: 2px 0 6px; font-size: 1.375rem; font-weight: 500; text-decoration: underline; text-underline-offset: 4px; }
summary { list-style: none; cursor: pointer; }
summary::-webkit-details-marker { display: none; }
summary svg { flex: none; transition: transform 0.3s var(--ease-out); }
details[open] summary svg { transform: rotate(180deg); }
details p { max-width: 62ch; padding: 0 16px 18px; line-height: 1.5; animation: rise 0.35s var(--ease-out); }
@media (hover: hover) { summary:hover { background: var(--surface-alt); } }
@media (min-width: 700px) { .support > header { grid-template-columns: 200px 1fr; align-items: center; gap: 32px; } }
</style>
