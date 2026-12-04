/** Настройки этого браузера. */
import { defineStore } from 'pinia';
import { ref, watch } from 'vue';
import { readJson, writeJson } from '../domain/storage';

export type Theme = 'system' | 'light' | 'dark';

const KEY = 'pora-prefs';

export const usePrefs = defineStore('prefs', () => {
  const saved = readJson<{ theme?: Theme; confirmDelete?: boolean }>(KEY, {});
  const theme = ref<Theme>(saved.theme ?? 'system');
  const confirmDelete = ref(saved.confirmDelete ?? true);

  const system = window.matchMedia('(prefers-color-scheme: dark)');
  const apply = () => {
    const dark = theme.value === 'dark' || (theme.value === 'system' && system.matches);
    document.documentElement.dataset.theme = dark ? 'dark' : 'light';
  };
  system.addEventListener('change', apply);
  watch([theme, confirmDelete], () => writeJson(KEY, { theme: theme.value, confirmDelete: confirmDelete.value }));
  watch(theme, apply, { immediate: true });

  return { theme, confirmDelete };
});
