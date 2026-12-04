/** Методы API бэкенда Pora. */
import { api, type Tokens } from './client';
import type { BriefItem, Family, Item, ListInfo, NewItem, Person, PopularProduct, Subscription } from './types';

const id = encodeURIComponent;

/** Телефон и почта уходят в разных полях. */
export function destinationBody(destination: string): { phone: string } | { email: string } {
  return destination.includes('@') ? { email: destination } : { phone: destination };
}

/** Картинки лежат на бэкенде; берём их с адреса сайта, чтобы хватало строгого CSP. */
export function localImage(url: string | undefined): string | undefined {
  const at = url?.indexOf('/uploads/') ?? -1;
  return url && at >= 0 ? url.slice(at) : undefined;
}

export const pora = {
  sendOtp: (destination: string) =>
    api('/authorize/send-otp', { method: 'POST', auth: false, body: destinationBody(destination) }),
  verifyOtp: (destination: string, otp: string) =>
    api<Tokens & { status: string }>('/authorize/verify-otp', {
      method: 'POST',
      auth: false,
      body: { ...destinationBody(destination), otp, client: 'web' },
    }),
  logout: () => api('/authorize/logout', { method: 'POST' }),

  me: () => api<Person>('/user/me'),
  updateMe: (body: { name: string }) => api('/user/update', { method: 'PATCH', body }),
  deleteMe: () => api('/user/me', { method: 'DELETE' }),
  saveImage: (file: Blob) => {
    const form = new FormData();
    form.append('image', file, 'photo.jpg');
    return api('/user/save-image', { method: 'POST', body: form });
  },
  groups: () => api<{ families: Family[] | null; 'personal-lists': ListInfo[] | null }>('/user/groups'),

  createFamily: (name: string) => api<{ id: string }>('/families/create-family', { method: 'POST', body: { name } }),
  deleteFamily: (family: string) => api(`/families/${id(family)}`, { method: 'DELETE' }),
  leaveFamily: (family: string) => api(`/families/${id(family)}/leave`, { method: 'POST' }),
  inviteLink: (family: string) =>
    api<{ 'link-code': string; 'link-url': string }>(`/families/link-code?family-id=${id(family)}`),
  join: (code: string) => api(`/families/join/${id(code)}`, { method: 'POST' }),

  list: (list: string) => api<ListInfo>(`/lists/${id(list)}`),
  createList: (name: string, family?: string) =>
    api<{ id: string }>('/lists/create-list', { method: 'POST', body: { name, 'family-id': family } }),
  deleteList: (list: string) => api(`/lists/${id(list)}`, { method: 'DELETE' }),

  addItem: (list: string, body: NewItem) => api(`/lists/${id(list)}/item`, { method: 'POST', body }),
  item: (item: string) => api<Item>(`/items/${id(item)}`),
  changeItem: (item: string, body: NewItem) => api(`/items/${id(item)}`, { method: 'PUT', body }),
  deleteItem: (item: string) => api(`/items/${id(item)}`, { method: 'DELETE' }),
  setBought: (item: string, checked: boolean) =>
    api(`/items/${id(item)}/bought`, { method: 'PATCH', body: { checked } }),
  notify: (item: string, to: string[], message: string) =>
    api(`/items/${id(item)}/notify`, { method: 'POST', body: { to, message } }),

  products: () => api<{ items: Item[] | null }>('/user/statistics/products'),
  popular: () => api<{ items: PopularProduct[] | null }>('/user/statistics/popular-products'),
  logins: () => api<{ 'login-times': string[] | null }>('/user/statistics/login_times'),
  brief: () => api<{ 'brief-items': BriefItem[] | null }>('/user/statistics/get_brief'),

  subscription: () => api<Subscription>('/subscription'),
  support: (title: string, message: string) => api('/help/message', { method: 'POST', body: { title, message } }),
  aiChat: (body: object) =>
    api<{ choices: { message: { content: string } }[] }>('/ai/chat/completions', { method: 'POST', body }),
  recipePage: (body: object) => api<object>('/recipes/page', { method: 'POST', body }),
  events: (events: object[]) => api('/analytics/events', { method: 'POST', body: { events } }),
};
