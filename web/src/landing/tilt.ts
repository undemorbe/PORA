import type { Directive } from 'vue';

const stops = new WeakMap<HTMLElement, AbortController>();

/** Предмет поворачивается к указателю, а под пальцем чуть прижимается (`[data-tilt]` в styles.css). */
export const vTilt: Directive<HTMLElement, number | undefined> = {
  mounted(el, { value: degrees = 9 }) {
    const stop = new AbortController();
    stops.set(el, stop);
    el.dataset.tilt = '';
    const turn = (x: number, y: number) => {
      el.style.setProperty('--ry', `${(x * degrees).toFixed(2)}deg`);
      el.style.setProperty('--rx', `${(-y * degrees).toFixed(2)}deg`);
    };
    el.addEventListener('pointermove', (e) => {
      const box = el.getBoundingClientRect();
      if (e.pointerType === 'mouse' && box.width) turn(((e.clientX - box.left) / box.width) * 2 - 1, ((e.clientY - box.top) / box.height) * 2 - 1);
    }, { signal: stop.signal });
    for (const type of ['pointerleave', 'pointercancel'] as const) el.addEventListener(type, () => turn(0, 0), { signal: stop.signal });
  },
  unmounted: (el) => stops.get(el)?.abort(),
};
