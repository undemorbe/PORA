import { apiFetch } from './client';
import type {
  AdminActiveUsers,
  AdminAiBudget,
  AdminAiCatalog,
  AdminAiSettings,
  AdminAiUsage,
  AdminAudit,
  AdminBroadcasts,
  AdminChallenge,
  AdminEventSeries,
  AdminFeatures,
  AdminFinance,
  AdminFunnel,
  AdminMe,
  AdminOverview,
  AdminPlatforms,
  AdminProductDecisions,
  AdminRetention,
  AdminSections,
  AdminSeries,
  AdminSession,
  AdminSite,
  AdminTopProducts,
  AdminSubscription,
  AdminSubscriptions,
  AdminUserDetail,
  AdminUsersPage,
  AiRouteRequest,
  AudiencePreview,
  BroadcastAudience,
  BroadcastItem,
  BroadcastRequest,
  Expense,
  FinanceSettings,
  PlanRequest,
  ProductDecision,
} from './types';

export interface Period {
  from: string;
  to: string;
  tz: string;
}

const userPath = (id: string) => `/api/admin/users/${encodeURIComponent(id)}`;
const subscriptionPath = (id: string) => `${userPath(id)}/subscription`;
const aiBudgetPath = (id: string) => `${userPath(id)}/ai-budget`;
const decisionsPath = '/api/admin/ai/decisions';
const expensesPath = '/api/admin/finance/expenses';

export const adminApi = {
  sendCode: (email: string) =>
    apiFetch<void>('/api/admin/auth/code', { method: 'POST', body: { email }, auth: false }),
  verifyCode: (email: string, code: string) =>
    apiFetch<AdminChallenge>('/api/admin/auth/verify', { method: 'POST', body: { email, code }, auth: false }),
  verifySecondFactor: (challenge: string, code: string) =>
    apiFetch<AdminSession>('/api/admin/auth/totp', { method: 'POST', body: { challenge, code }, auth: false }),

  me: () => apiFetch<AdminMe>('/api/admin/me'),
  logout: () => apiFetch<void>('/api/admin/logout', { method: 'POST' }),

  overview: (p: Period) => apiFetch<AdminOverview>('/api/admin/overview', { query: { ...p } }),
  activeUsers: (p: Period) => apiFetch<AdminActiveUsers>('/api/admin/active-users', { query: { ...p } }),
  signups: (p: Period) => apiFetch<AdminSeries>('/api/admin/signups', { query: { ...p } }),
  retention: (p: Period, weeks: number) =>
    apiFetch<AdminRetention>('/api/admin/retention', { query: { ...p, weeks } }),
  funnel: (p: Period) => apiFetch<AdminFunnel>('/api/admin/funnel', { query: { ...p } }),
  features: (p: Period) => apiFetch<AdminFeatures>('/api/admin/features', { query: { ...p } }),
  eventSeries: (p: Period, names: string[]) =>
    apiFetch<AdminEventSeries>('/api/admin/events/timeseries', { query: { ...p, names: names.join(',') } }),
  topProducts: (p: Period, kind: 'added' | 'bought') =>
    apiFetch<AdminTopProducts>('/api/admin/products/top', { query: { ...p, kind, limit: 20 } }),
  sections: (p: Period) => apiFetch<AdminSections>('/api/admin/products/sections', { query: { ...p } }),
  platforms: (p: Period) => apiFetch<AdminPlatforms>('/api/admin/platforms', { query: { ...p } }),
  site: (p: Period) => apiFetch<AdminSite>('/api/admin/site', { query: { ...p } }),

  users: (q: string, page: number) => apiFetch<AdminUsersPage>('/api/admin/users', { query: { q, page } }),
  user: (id: string) => apiFetch<AdminUserDetail>(userPath(id)),

  subscription: (id: string) => apiFetch<AdminSubscription>(subscriptionPath(id)),
  /** Пустой `plan` оставляет нынешний тариф. */
  grantPremium: (id: string, hours: number, plan: string) =>
    apiFetch<AdminSubscription>(subscriptionPath(id), { method: 'POST', body: { hours, plan } }),
  revokePremium: (id: string) => apiFetch<AdminSubscription>(subscriptionPath(id), { method: 'DELETE' }),
  aiBudget: (id: string) => apiFetch<AdminAiBudget>(aiBudgetPath(id)),
  addAiBudget: (id: string, micros: number) =>
    apiFetch<AdminAiBudget>(aiBudgetPath(id), { method: 'POST', body: { micros } }),

  finance: (p: Period) => apiFetch<AdminFinance>('/api/admin/finance', { query: { ...p } }),
  saveFinanceSettings: (settings: FinanceSettings) =>
    apiFetch<void>('/api/admin/finance/settings', { method: 'PUT', body: settings }),
  savePlan: (code: string, plan: PlanRequest) =>
    apiFetch<void>(`/api/admin/plans/${encodeURIComponent(code)}`, { method: 'PUT', body: plan }),
  /** Без `id` добавляет новый расход. */
  saveExpense: (expense: Omit<Expense, 'id'>, id?: string) =>
    apiFetch<void>(id ? `${expensesPath}/${encodeURIComponent(id)}` : expensesPath, {
      method: id ? 'PUT' : 'POST',
      body: expense,
    }),
  deleteExpense: (id: string) => apiFetch<void>(`${expensesPath}/${encodeURIComponent(id)}`, { method: 'DELETE' }),

  subscriptions: (p: Period) => apiFetch<AdminSubscriptions>('/api/admin/subscriptions', { query: { ...p } }),
  aiUsage: (p: Period) => apiFetch<AdminAiUsage>('/api/admin/ai/usage', { query: { ...p } }),
  aiSettings: () => apiFetch<AdminAiSettings>('/api/admin/ai/settings'),
  aiCatalog: () => apiFetch<AdminAiCatalog>('/api/admin/ai/catalog'),
  productDecisions: (q: string, page: number) =>
    apiFetch<AdminProductDecisions>(decisionsPath, { query: { q, page } }),
  setProductDecision: (decision: Pick<ProductDecision, 'name' | 'icon' | 'section'>) =>
    apiFetch<void>(decisionsPath, { method: 'PUT', body: decision }),
  resetProductDecision: (name: string) => apiFetch<void>(decisionsPath, { method: 'DELETE', query: { name } }),
  setAiRoute: (alias: string, route: AiRouteRequest) =>
    apiFetch<AdminAiSettings>(`/api/admin/ai/models/${encodeURIComponent(alias)}`, { method: 'PUT', body: route }),
  audit: () => apiFetch<AdminAudit>('/api/admin/audit'),

  push: (title: string, body: string, extra?: Omit<BroadcastRequest, 'title' | 'body'>) =>
    apiFetch<BroadcastItem | void>('/api/admin/push', {
      method: 'POST',
      body: extra ? { title, body, ...extra } : { title, body },
    }),
  broadcasts: () => apiFetch<AdminBroadcasts>('/api/admin/broadcasts'),
  broadcastAudience: (audience: BroadcastAudience) =>
    apiFetch<AudiencePreview>('/api/admin/broadcasts/audience', { method: 'POST', body: audience }),
};
