<script setup lang="ts">
import { computed, nextTick, watch } from 'vue';
import { useRoute } from 'vue-router';
import { useContent } from '../content';
import { LEGAL_UPDATED, LICENSE_URL, SUPPORT_EMAIL } from '../content/contacts';
import { formatDate } from '../i18n';
import SiteFooter from '../ui/SiteFooter.vue';
import SiteHeader from '../ui/SiteHeader.vue';
import { useTitle } from '../ui/title';

const props = defineProps<{ doc: 'privacy' | 'terms' | 'rights' }>();
const route = useRoute();
const content = useContent();
const text = computed(() => content.value?.[props.doc]);
useTitle(() => text.value?.title);

/** Ссылка на раздел: к моменту открытия текст мог ещё не загрузиться. */
watch(text, async (loaded) => {
  if (!loaded || !route.hash) return;
  await nextTick();
  document.getElementById(route.hash.slice(1))?.scrollIntoView?.();
}, { immediate: true });
</script>

<template>
  <SiteHeader />
  <article v-if="content && text" class="page legal">
    <header>
      <h1>{{ text.title }}</h1>
      <p class="muted">{{ content.legal.updated }} {{ formatDate(LEGAL_UPDATED, { day: 'numeric', month: 'long', year: 'numeric' }) }}</p>
      <p class="intro">{{ text.intro }}</p>
      <a v-if="doc === 'rights'" class="btn" :href="LICENSE_URL" target="_blank" rel="noopener noreferrer">{{ content.legal.license }}</a>
    </header>
    <nav class="contents" :aria-label="content.legal.contents">
      <h2>{{ content.legal.contents }}</h2>
      <ol><li v-for="(section, i) in text.sections" :key="i"><RouterLink :to="{ hash: `#s${i + 1}` }">{{ section.title }}</RouterLink></li></ol>
    </nav>
    <div class="text">
      <section v-for="(section, i) in text.sections" :id="`s${i + 1}`" :key="i">
        <h2>{{ section.title }}</h2>
        <template v-for="(paragraph, n) in section.body" :key="n">
          <p>
            <template v-for="(part, k) in paragraph.split(SUPPORT_EMAIL)" :key="k"><a v-if="k" :href="`mailto:${SUPPORT_EMAIL}`">{{ SUPPORT_EMAIL }}</a>{{ part }}</template>
          </p>
          <ul v-if="n === 0 && section.list"><li v-for="line in section.list" :key="line">{{ line }}</li></ul>
        </template>
      </section>
    </div>
  </article>
  <div v-else class="spinner" role="status" />
  <SiteFooter />
</template>

<style scoped>
.legal { display: grid; grid-template-columns: minmax(0, 1fr); gap: 32px; max-width: 1080px; min-height: 70dvh; padding: 24px 20px 72px; line-height: 1.55; }
h1 { margin-bottom: 8px; font-size: clamp(1.5rem, 7.4vw, 3.25rem); }
.intro { max-width: 62ch; margin: 20px 0; font-size: 1.125rem; }
.contents h2 { margin-bottom: 8px; font-size: 1rem; }
ol { margin: 0; padding: 0 0 0 1.4em; color: var(--muted); }
ol a { display: inline-block; padding: 5px 0; line-height: 1.3; }
.text { display: grid; grid-template-columns: minmax(0, 1fr); gap: 36px; overflow-wrap: anywhere; max-width: 68ch; }
section { display: grid; grid-template-columns: minmax(0, 1fr); gap: 12px; scroll-margin-top: 24px; }
section h2 { line-height: 1.25; }
section ul { display: grid; gap: 6px; padding-left: 1.2em; list-style: disc; }
section a { text-decoration: underline; text-underline-offset: 3px; }
@media (hover: hover) { ol a:hover { color: var(--primary-dark); } }
@media (min-width: 900px) {
  .legal { grid-template-columns: 260px minmax(0, 1fr); gap: 40px 72px; padding: 40px 40px 96px; }
  .legal > header { grid-column: 1 / -1; }
  .contents { position: sticky; top: 24px; align-self: start; max-height: calc(100dvh - 48px); overflow-y: auto; }
}
</style>
