import { onBeforeUnmount, watchEffect } from 'vue';
import { setPageSeoTitle } from './seo';

/** Заголовок вкладки, пока страница открыта. */
export function useTitle(title: () => string | undefined): void {
  const before = document.title;
  watchEffect(() => {
    const text = title();
    if (text) {
      const full = `${text} · Pora`;
      document.title = full;
      setPageSeoTitle(full);
    }
  });
  onBeforeUnmount(() => (document.title = before));
}
