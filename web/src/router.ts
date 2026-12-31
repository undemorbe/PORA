import { createRouter, createWebHistory, type RouteLocationNormalized } from 'vue-router';
import { trackMetrikaHit } from './analytics/metrika';
import { track } from './api/events';
import { hasSession } from './api/client';
import { trackGuestPage } from './api/visits';
import { syncRouteSeo } from './ui/seo';

/** Имена маршрутов — как у экранов приложения: по ним считается статистика. */
export const router = createRouter({
  history: createWebHistory(),
  scrollBehavior: (to, _from, saved) => saved ?? (to.hash ? { el: to.hash, top: 24 } : { top: 0 }),
  routes: [
    { path: '/about', name: 'LandingRoute', component: () => import('./pages/LandingPage.vue'), meta: { public: true, bare: true, indexable: true } },
    ...(['privacy', 'terms', 'rights'] as const).map((doc) => ({
      path: `/${doc}`, name: `${doc[0]!.toUpperCase()}${doc.slice(1)}Route`, component: () => import('./pages/LegalPage.vue'), props: { doc }, meta: { public: true, bare: true, indexable: true },
    })),
    { path: '/support', name: 'SupportRoute', component: () => import('./pages/SupportPage.vue'), meta: { public: true, bare: true, indexable: true } },
    { path: '/login', name: 'AuthRoute', component: () => import('./pages/LoginPage.vue'), meta: { public: true, bare: true } },
    { path: '/login/password', name: 'PasswordAuthRoute', component: () => import('./pages/PasswordLoginPage.vue'), meta: { public: true, bare: true } },
    // Сюда возвращают Google, Apple и бот: код приходит в #code.
    { path: '/login/return', name: 'SocialAuthRoute', component: () => import('./pages/SocialAuthPage.vue'), meta: { public: true, bare: true } },
    { path: '/welcome', name: 'UserCreateProfileRoute', component: () => import('./pages/ProfilePage.vue'), meta: { bare: true } },
    { path: '/', name: 'GroupsRoute', component: () => import('./pages/ListsPage.vue') },
    { path: '/lists/:id', name: 'ListRoute', component: () => import('./pages/ListPage.vue'), props: true },
    { path: '/lists/:id/shop', name: 'ShopModeRoute', component: () => import('./pages/ShopPage.vue'), props: true, meta: { bare: true } },
    { path: '/lists/:id/members', name: 'MembersRoute', component: () => import('./pages/MembersPage.vue'), props: true },
    { path: '/lists/:id/recipe', name: 'RecipeImportRoute', component: () => import('./pages/RecipePage.vue'), props: true },
    { path: '/lists/:list/items/:id', name: 'ItemDetailRoute', component: () => import('./pages/ItemPage.vue'), props: true },
    { path: '/join/:code?', name: 'InvitationConnectRoute', component: () => import('./pages/JoinPage.vue'), props: true },
    { path: '/friends', name: 'FriendsRoute', component: () => import('./pages/FriendsPage.vue') },
    { path: '/friends/:id', name: 'FriendActivityRoute', component: () => import('./pages/FriendActivityPage.vue'), props: true },
    { path: '/pora', name: 'PredictionsRoute', component: () => import('./pages/PoraPage.vue') },
    { path: '/pora/chat', name: 'ChatRoute', component: () => import('./pages/ChatPage.vue') },
    { path: '/pora/menu', name: 'WeekMenuRoute', component: () => import('./pages/WeekMenuPage.vue') },
    { path: '/insights', name: 'InsightsRoute', component: () => import('./pages/InsightsPage.vue') },
    { path: '/notifications', name: 'NotificationsRoute', component: () => import('./pages/NotificationsPage.vue') },
    { path: '/settings', name: 'SettingsRoute', component: () => import('./pages/SettingsPage.vue') },
    { path: '/settings/profile', name: 'ProfileEditRoute', component: () => import('./pages/ProfilePage.vue'), props: { editing: true } },
    { path: '/settings/assistant', name: 'AdvancedSettingsRoute', component: () => import('./pages/AssistantSettingsPage.vue') },
    { path: '/settings/password', name: 'PasswordSettingsRoute', component: () => import('./pages/PasswordSettingsPage.vue') },
    { path: '/settings/help', name: 'HelpRoute', component: () => import('./pages/HelpPage.vue') },
    { path: '/premium', name: 'PremiumRoute', component: () => import('./pages/PremiumPage.vue') },
    { path: '/:path(.*)*', name: 'NotFound', component: () => import('./pages/NotFoundPage.vue') },
  ],
});

/** Проверяет, что путь ведёт строго на страницу этого сайта (без //, \, управляющих символов). */
export function safeInternalPath(raw: unknown): string {
  if (typeof raw !== 'string') return '/';
  if (/[\x00-\x1f\x7f\\]/.test(raw) || !raw.startsWith('/') || raw.startsWith('//')) return '/';
  try {
    const base = typeof location !== 'undefined' && location.origin && location.origin !== 'null' ? location.origin : 'https://pora.local';
    const resolved = new URL(raw, base);
    if (resolved.origin !== base || !resolved.pathname.startsWith('/')) return '/';
    return `${resolved.pathname}${resolved.search}${resolved.hash}`;
  } catch {
    return '/';
  }
}

/** Куда вернуться после входа: только страница этого сайта. */
export function nextPath(route: Pick<RouteLocationNormalized, 'query'>): string {
  return safeInternalPath(route.query.next);
}

router.beforeEach((to) => {
  if (!to.meta.public && !hasSession()) {
    // Гостю главная рассказывает, что такое Pora; остальное — после входа.
    // Сохраняем query-параметры (UTM, _ym_status-check и т.п.) при переходе на /about.
    if (to.path === '/') return { name: 'LandingRoute', query: to.query, hash: to.hash };
    return { name: 'AuthRoute', query: { next: to.fullPath } };
  }
  if ((to.name === 'AuthRoute' || to.name === 'PasswordAuthRoute') && hasSession()) return nextPath(to);
  return true;
});

router.afterEach((to, from, failure) => {
  if (failure) return;
  syncRouteSeo(to);
  if (from.matched.length && to.fullPath !== from.fullPath) {
    trackMetrikaHit(to.fullPath, {
      title: document.title,
      referer: `${location.origin}${from.fullPath}`,
    });
  }
  if (to.name === from.name) return;
  const page = String(to.name);
  track('screen_view', { screen: page });
  trackGuestPage(page);
});
