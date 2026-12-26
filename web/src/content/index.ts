/** Тексты лендинга, поддержки и документов. Грузятся отдельно от приложения. */
import { effectScope, shallowRef, watch, type ShallowRef } from 'vue';
import { locale, type Locale } from '../i18n';
import type { SiteContent } from './types';

const files: Record<Locale, () => Promise<{ default: SiteContent }>> = {
  ru: () => import('./ru'),
  en: () => import('./en'),
  de: () => import('./de'),
  fr: () => import('./fr'),
  zh: () => import('./zh'),
};

export const loadContent = async (code: Locale): Promise<SiteContent> => (await files[code]()).default;

const content = shallowRef<SiteContent>();
let watching = false;

export function useContent(): ShallowRef<SiteContent | undefined> {
  if (!watching) {
    watching = true;
    // Свой scope: иначе слежение умрёт вместе с первой страницей, которая его начала.
    effectScope(true).run(() => watch(locale, async (code) => {
      const next = await loadContent(code);
      // Пока файл грузился, язык могли сменить ещё раз.
      if (locale.value === code) content.value = next;
    }, { immediate: true }));
  }
  return content;
}
