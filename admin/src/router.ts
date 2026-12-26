import { createRouter, createWebHashHistory, type RouteRecordRaw } from 'vue-router';

interface Section {
  path: string;
  label: string;
  /** Показывать переключатель периода. */
  period?: boolean;
  page: () => Promise<unknown>;
}

export const SECTIONS: Section[] = [
  { path: '/', label: 'Обзор', period: true, page: () => import('./pages/OverviewPage.vue') },
  { path: '/subscriptions', label: 'Подписки', period: true, page: () => import('./pages/SubscriptionsPage.vue') },
  { path: '/finance', label: 'Финансы', period: true, page: () => import('./pages/FinancePage.vue') },
  { path: '/ai', label: 'AI', period: true, page: () => import('./pages/AiPage.vue') },
  { path: '/users', label: 'Пользователи', page: () => import('./pages/UsersPage.vue') },
  { path: '/retention', label: 'Удержание', period: true, page: () => import('./pages/RetentionPage.vue') },
  { path: '/engagement', label: 'Вовлечённость', period: true, page: () => import('./pages/EngagementPage.vue') },
  { path: '/products', label: 'Товары', period: true, page: () => import('./pages/ProductsPage.vue') },
  { path: '/platforms', label: 'Платформы', period: true, page: () => import('./pages/PlatformsPage.vue') },
  { path: '/site', label: 'Сайт', period: true, page: () => import('./pages/SitePage.vue') },
  { path: '/push', label: 'Рассылка', page: () => import('./pages/PushPage.vue') },
  { path: '/audit', label: 'Журнал', page: () => import('./pages/AuditPage.vue') },
];

const routes = [
  ...SECTIONS.map(({ path, period, page }) => ({ path, component: page, meta: { period } })),
  { path: '/users/:id', component: () => import('./pages/UserDetailPage.vue'), props: true },
  { path: '/:rest(.*)', redirect: '/' },
] as RouteRecordRaw[];

// Hash-адреса: путь в адресной строке остаётся случайным адресом админки.
export const router = createRouter({ history: createWebHashHistory(), routes });
