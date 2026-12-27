import { flushPromises, mount } from '@vue/test-utils';
import { createPinia, setActivePinia } from 'pinia';
import type { Component } from 'vue';
import { setTokens } from '../api/client';
import type { Item } from '../api/types';
import { setLocale } from '../i18n';
import { router } from '../router';

export const item = (id: string, fields: Partial<Item> = {}): Item => ({
  id, name: `Товар ${id}`, section: 'Разное', quantity: 1, unit: 'шт', priority: 1, urgent: false, checked: false, 'remind-every-days': null, ...fields,
});

type Routes = Record<string, (body: never, url: string) => unknown>;

/** Уходят фоном со страниц гостя: видны только тестам, которые их ждут. */
const background = new Set(['POST /visits', 'GET /authorize/social/providers']);

/** Бэкенд из ответов «МЕТОД /путь»; Response возвращается как есть. */
export function backend(routes: Routes) {
  const calls: { key: string; body: unknown }[] = [];
  vi.stubGlobal('fetch', vi.fn(async (url: string, init: RequestInit = {}) => {
    const key = `${init.method ?? 'GET'} ${url.replace(/^\/api/, '')}`;
    const body = typeof init.body === 'string' ? JSON.parse(init.body) : init.body;
    if (!background.has(key) || routes[key]) calls.push({ key, body });
    const result = routes[key]?.(body as never, url);
    if (result instanceof Response) return result;
    return routes[key] ? Response.json(result ?? {}) : new Response('{}', { status: 404 });
  }));
  return calls;
}

export const signIn = () => setTokens({ 'access-token': 'a', 'refresh-token': 'r' });

export async function open(page: Component, path: string, props: Record<string, unknown> = {}) {
  const pinia = createPinia();
  setActivePinia(pinia);
  await setLocale('ru');
  await router.push(path);
  const wrapper = mount(page, { props, global: { plugins: [pinia, router] }, attachTo: document.body });
  await flushPromises();
  return wrapper;
}
