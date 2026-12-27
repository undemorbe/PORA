// Зеркало backend/internal/dto/responses/admin.go.
// Go отдаёт null вместо пустого слайса там, где он не инициализирован, — такие поля `| null`.

export interface DayCount {
  date: string;
  count: number;
}

export interface NameCount {
  name: string;
  count: number;
}

/** Код из письма или Telegram принят. secret и setup-url приходят, только пока 2FA не подключена. */
export interface AdminChallenge {
  challenge: string;
  secret?: string;
  'setup-url'?: string;
}

export interface AdminSession {
  'access-token': string;
  'refresh-token': string;
  'recovery-codes'?: string[];
}

/**
 * `GET /api/admin/me` отдаёт ту же форму, что и `GetMyInfo` приложения
 * (`id, name, surname, email?, phone?, image-url?, lists`); здесь — только используемые поля.
 */
export interface AdminMe {
  id: string;
  name: string;
  surname: string;
  email?: string;
  phone?: string;
  'image-url'?: string;
}

export interface AdminOverview {
  'total-users': number;
  'new-users': number;
  'new-users-prev': number;
  dau: number;
  wau: number;
  mau: number;
  'items-added': number;
  'items-added-prev': number;
  'items-bought': number;
  'items-bought-prev': number;
}

export interface AdminActiveUsers {
  days: DayCount[];
  wau: number;
  mau: number;
}

export interface AdminSeries {
  days: DayCount[];
}

export interface CohortRow {
  week: string;
  size: number;
  retained: (number | null)[];
}

export interface DayNRetention {
  day: number;
  eligible: number;
  retained: number;
}

export interface AdminRetention {
  cohorts: CohortRow[] | null;
  'day-n': DayNRetention[] | null;
}

export interface AdminFunnel {
  steps: { step: string; users: number }[];
}

export interface AdminFeatures {
  mau: number;
  features: { feature: string; users: number; share: number }[] | null;
}

/** Если в `names` только неизвестные события — `{points: []}`. */
export interface AdminEventSeries {
  points: { date: string; name: string; count: number }[] | null;
}

export interface AdminTopProducts {
  kind: 'added' | 'bought';
  items: NameCount[] | null;
  /** null, пока нет событий покупки с временем добавления (считается только по разовым товарам). */
  'median-hours-to-buy': number | null;
}

export interface AdminSections {
  sections: NameCount[] | null;
}

export interface AdminPlatforms {
  platforms: NameCount[] | null;
  versions: NameCount[] | null;
}

/** Источник: метка `utm_source`, без неё сайт, с которого пришли; пустой — прямой заход. */
export interface SiteSource {
  source: string;
  medium: string;
  campaign: string;
  visits: number;
  signups: number;
}

export interface AdminSite {
  visits: number;
  'new-visitors': number;
  signups: number;
  days: DayCount[];
  sources: SiteSource[];
  pages: NameCount[];
}

export interface AdminUserRow {
  id: string;
  email: string;
  phone: string;
  name: string;
  surname: string;
  status: string;
  'is-admin': boolean;
  'created-at': string;
  'last-active-at': string | null;
  lists: number;
  items: number;
  families: number;
}

export interface AdminUsersPage {
  users: AdminUserRow[];
  total: number;
  page: number;
  'page-size': number;
}

export interface AdminEvent {
  id: string;
  name: string;
  props: Record<string, unknown>;
  platform: string;
  'app-version': string;
  source: 'server' | 'client';
  'occurred-at': string;
}

export interface AdminSubscription {
  premium: boolean;
  state: string;
  provider?: string;
  'auto-renewing': boolean;
  'expires-at'?: string;
  'plan-name'?: string;
  'lists-used': number;
  'lists-limit': number | null;
}

export interface AdminUserDetail {
  user: AdminUserRow;
  events: AdminEvent[];
}

export interface AdminSubscriptions {
  buyers: number;
  paying: number;
  canceling: number;
  granted: number;
  new: number;
  'new-prev': number;
  days: DayCount[];
  plans: NameCount[];
  latest: {
    'user-id': string | null;
    email: string;
    provider: string;
    'plan-id': string;
    state: string;
    'auto-renewing': boolean;
    'is-test': boolean;
    'created-at': string;
    'expires-at': string;
  }[];
}

export interface AdminAiUsage {
  requests: number;
  failed: number;
  tokens: number;
  users: number;
  'avg-ms': number;
  'cost-micros': number;
  days: DayCount[];
  models: { model: string; requests: number; failed: number; tokens: number; 'cost-micros': number }[];
  'top-users': { 'user-id': string; name: string; requests: number; 'cost-micros': number }[];
}

export interface AdminAiSettings {
  'key-configured': boolean;
  models: AiModelSetting[];
}

/** Какие модели отвечают на один вид запросов. */
export interface AiRouteRequest {
  model: string;
  fallbacks: string[];
  free: string[];
  'free-every': number;
  rotate: boolean;
  effort: string;
}

export interface AiModelSetting extends AiRouteRequest {
  alias: string;
  /** Модель из настроек сервера. */
  default: string;
}

/** Миллионные доли доллара. */
export interface AdminAiBudget {
  /** Пустой, если подписки нет. */
  plan: string;
  'limit-micros': number;
  'spent-micros': number;
  'extra-micros': number;
  'left-micros': number;
}

/** Евроценты, возможно дробные. */
export interface FinanceTotals {
  gross: number;
  tax: number;
  'store-fee': number;
  net: number;
  ai: number;
  fixed: number;
  profit: number;
}

export type BroadcastChannel = 'push' | 'in_app' | 'email';

export type AudienceActivity = '' | 'active' | 'inactive' | 'never_logged_in';
export type AudienceSubscription = '' | 'premium' | 'paid' | 'free' | 'expired';
export type AudienceLists = '' | 'has_lists' | 'no_lists';
export type AudienceFamily = '' | 'in_family' | 'solo';

export interface BroadcastAudience {
  activity?: AudienceActivity;
  'activity-days'?: number;
  subscription?: AudienceSubscription;
  lists?: AudienceLists;
  family?: AudienceFamily;
  'registered-days'?: number;
  'has-email'?: boolean;
}

export interface AudiencePreview {
  total: number;
  'with-email': number;
  'with-push': number;
}

export interface BroadcastRequest {
  title: string;
  body: string;
  channels?: BroadcastChannel[];
  deeplink?: string;
  'action-label'?: string;
  'email-subject'?: string;
  audience?: BroadcastAudience;
}

export interface BroadcastItem {
  id: string;
  title: string;
  body: string;
  deeplink?: string;
  'action-label'?: string;
  'email-subject'?: string;
  channels: BroadcastChannel[];
  audience?: BroadcastAudience;
  'push-sent': number;
  'email-sent': number;
  'email-failed': number;
  'in-app-count': number;
  'created-at': string;
}

export interface AdminBroadcasts {
  broadcasts: BroadcastItem[] | null;
}

export interface FinanceDay {
  date: string;
  net: number;
  expense: number;
  profit: number;
}

export interface PlanRequest {
  name: string;
  'price-cents': number;
  'ai-budget-micros': number;
  'play-ids': string[];
  'week-menu': boolean;
  insights: boolean;
  /** На сколько человек действует подписка: покупатель и его семья. */
  members: number;
  default: boolean;
}

export interface PlanEconomics extends PlanRequest {
  code: string;
  net: number;
  ai: number;
  profit: number;
  'ai-requests': number;
  /** null — тариф убыточен. */
  'break-even': number | null;
  paying: number;
}

export interface FinanceSettings {
  'tax-percent': number;
  'store-fee-percent': number;
  'ai-fee-percent': number;
  'usd-per-eur': number;
}

export type ExpensePeriod = 'month' | 'year' | 'once';

export interface Expense {
  id: string;
  name: string;
  'amount-cents': number;
  period: ExpensePeriod;
  /** 'YYYY-MM-DD' или пустая строка. */
  'started-on': string;
  'ended-on': string;
}

export interface AdminFinance {
  totals: FinanceTotals;
  previous: FinanceTotals;
  days: FinanceDay[];
  payments: number;
  estimated: number;
  refunded: number;
  'ai-micros': number;
  'fixed-monthly': number;
  plans: PlanEconomics[];
  expenses: Expense[];
  settings: FinanceSettings;
}

/** Цены — доллары за токен строкой, как их отдаёт OpenRouter. */
export interface AiCatalogModel {
  id: string;
  name: string;
  'context-length': number;
  'prompt-price': string;
  'completion-price': string;
}

export interface AdminAiCatalog {
  models: AiCatalogModel[];
}

export interface AdminAudit {
  entries: {
    email: string;
    action: string;
    details: string;
    success: boolean;
    ip: string;
    'created-at': string;
  }[];
}

/** Картинка и раздел товара, который не узнало приложение. Пустой section — ещё не выбран. */
export interface ProductDecision {
  name: string;
  icon: string;
  section: string;
  model: string;
  manual: boolean;
  'updated-at': string;
}

export interface AdminProductDecisions {
  decisions: ProductDecision[];
  icons: string[];
  sections: string[];
  total: number;
  page: number;
  'page-size': number;
}
