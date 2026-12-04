import { createApp, type Component } from 'vue';
import { vi } from 'vitest';
import { router } from './router';

let unmount: (() => void) | undefined;

/** Монтирует компонент в чистый документ и возвращает его корень. */
export async function render(component: Component, path = '/', props = {}): Promise<HTMLElement> {
  unmount?.();
  document.body.innerHTML = '<div></div>';
  const root = document.body.firstElementChild as HTMLElement;
  const app = createApp(component, props).use(router);
  await router.push(path);
  app.mount(root);
  unmount = () => app.unmount();
  return root;
}

/** Отвечает на запросы по таблице «МЕТОД путь» → [статус, тело]. */
export function mockApi(routes: Record<string, [number, unknown]>) {
  const fetchMock = vi.fn(async (url: string, init: RequestInit = {}) => {
    const path = url.replace(/^\./, '').replace(/\?.*/, '');
    const [status, body] = routes[`${init.method ?? 'GET'} ${path}`] ?? [404, { message: `нет мока: ${path}` }];
    return new Response(JSON.stringify(body), { status });
  });
  vi.stubGlobal('fetch', fetchMock);
  return fetchMock;
}

export function type(root: HTMLElement, selector: string, value: string): void {
  const input = root.querySelector<HTMLInputElement>(selector)!;
  input.value = value;
  input.dispatchEvent(new Event('input'));
}

export function click(root: HTMLElement, text: string): void {
  const button = [...root.querySelectorAll('button')].find((item) => item.textContent?.includes(text));
  if (!button) throw new Error(`нет кнопки «${text}»`);
  button.click();
}

export function submit(root: HTMLElement, selector = 'form'): void {
  root.querySelector(selector)!.dispatchEvent(new Event('submit', { cancelable: true }));
}
