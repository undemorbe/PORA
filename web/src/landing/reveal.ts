import type { Directive } from 'vue';

let observer: IntersectionObserver | undefined;

/** Проявляет блок, когда до него долистали. Сам вид — `[data-reveal]` в styles.css. */
export const vReveal: Directive<HTMLElement> = {
  mounted(el) {
    if (!('IntersectionObserver' in window)) return;
    el.dataset.reveal = 'wait';
    observer ??= new IntersectionObserver((entries) => {
      for (const { isIntersecting, target } of entries) {
        if (!isIntersecting) continue;
        (target as HTMLElement).dataset.reveal = 'in';
        observer!.unobserve(target);
      }
    }, { rootMargin: '0px 0px -12% 0px' });
    observer.observe(el);
  },
  unmounted: (el) => observer?.unobserve(el),
};
