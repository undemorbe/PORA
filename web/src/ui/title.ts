import { onBeforeUnmount, watchEffect } from 'vue';

/** Заголовок вкладки, пока страница открыта. */
export function useTitle(title: () => string | undefined): void {
  const before = document.title;
  watchEffect(() => {
    const text = title();
    if (text) document.title = `${text} · Pora`;
  });
  onBeforeUnmount(() => (document.title = before));
}
