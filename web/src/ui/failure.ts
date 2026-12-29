/** Ошибка словами для человека. Те же правила, что `FailureText` в приложении; текст сервера сюда не попадает. */
import { ApiError } from '../api/client';
import type { RecipeError } from '../domain/assistant';
import { t, type MessageKey } from '../i18n';
import type { Clip } from './ClipArt.vue';

/** Что можно сделать сразу: повторить или выбрать тариф. Нет — надо исправить ввод или подождать. */
export type Remedy = 'retry' | 'plans';

export interface Failure {
  /** Что случилось. */
  title: string;
  /** Что делать. */
  hint?: string;
  remedy?: Remedy;
  /** Картинка, если ошибка занимает всю страницу. */
  clip?: Clip;
}

type Rule = [title: MessageKey, hint?: MessageKey, remedy?: Remedy, clip?: Clip];

const rate: Rule = ['errorRate', 'errorRateHint', 'retry'];
const session: Rule = ['errorSession', 'errorSessionHint'];
const aiDown: Rule = ['errorAiDown', 'errorTimeoutHint', 'retry'];
const gone: Rule = ['errorNotFound', 'errorNotFoundHint', undefined, 'search'];
const invite: Rule = ['joinListFailed', 'errorInviteCodeHint'];

const byCode: Record<string, Rule> = {
  NETWORK: ['errorNetwork', 'errorNetworkHint', 'retry', 'offline'],
  QUERY_TIMEOUT: ['errorTimeout', 'errorTimeoutHint', 'retry'],
  INVALID_INPUT: ['errorInvalid', 'errorInvalidHint'],
  INVALID_PHONE: ['errorPhone', 'errorInvalidHint'],
  OTP_EXPIRED: ['errorCodeExpired', 'errorCodeExpiredHint'],
  OTP_INCORRECT: ['errorCodeWrong', 'errorCodeWrongHint'],
  INVALID_CREDENTIALS: ['passwordWrong'],
  LOGIN_TAKEN: ['passwordLoginTaken'],
  SOCIAL_CODE_INVALID: ['socialCodeInvalid'],
  SOCIAL_TAKEN: ['socialTaken'],
  SOCIAL_NOT_LINKED: ['socialNotLinked'],
  SOCIAL_UNAVAILABLE: ['socialUnavailable'],
  UNAUTHORIZED: session,
  ACCESS_TOKEN_EXPIRED: session,
  REFRESH_TOKEN_EXPIRED: session,
  FRIEND_SELF: ['friendsOwnCode', 'friendsOwnCodeHint'],
  NOT_FOUND: gone,
  FORBIDDEN: ['errorForbidden', 'errorForbiddenHint', undefined, 'search'],
  CONFLICT: ['errorConflict', 'errorConflictHint', 'retry'],
  PREMIUM_REQUIRED: ['errorPremium', 'errorPremiumHint', 'plans'],
  PLAN_UPGRADE_REQUIRED: ['errorPlan', 'errorPlanHint', 'plans'],
  LIST_LIMIT_REACHED: ['errorListLimit', 'errorListLimitHint', 'plans'],
  AI_LIMIT_REACHED: ['errorAiLimit', 'errorAiLimitHint'],
  AI_BUDGET_EXCEEDED: ['errorAiBudget', 'errorAiBudgetHint'],
  AI_UNAVAILABLE: aiDown,
  AI_KEY: ['errorAiKey', 'errorAiKeyHint'],
  MENU_INCOMPLETE: ['weekMenuFailed', 'errorTimeoutHint', 'retry'],
  TOO_MANY_REQUESTS: rate,
};

/** Код не прислали: ответил прокси или чужой сервер. */
const byStatus: Record<number, Rule> = {
  0: byCode.NETWORK!,
  400: byCode.INVALID_INPUT!,
  401: session,
  402: byCode.PREMIUM_REQUIRED!,
  403: byCode.FORBIDDEN!,
  404: gone,
  409: byCode.CONFLICT!,
  413: ['errorFile', 'errorFileHint'],
  422: byCode.INVALID_INPUT!,
  429: rate,
};

const say = ([title, hint, remedy, clip]: Rule): Failure => ({ title: t(title), hint: hint && t(hint), remedy, clip });
const ruleOf = (error: unknown): Rule | undefined => (error instanceof ApiError ? (byCode[error.code] ?? byStatus[error.status]) : undefined);

/** Причину не узнали: для человека она ничего не значит, а в журнале пригодится. */
function log(error: unknown): void {
  console.error(error);
}

/** `title` — что не получилось здесь («Не удалось сохранить»): нужен, когда причина неизвестна. */
export function failureText(error: unknown, title?: MessageKey): Failure {
  const rule = ruleOf(error);
  if (rule) return say(rule);
  log(error);
  const server = error instanceof ApiError && error.status >= 500;
  return say(server ? [title ?? 'errorServer', 'errorServerHint', 'retry'] : [title ?? 'errorUnknown', 'errorUnknownHint', 'retry']);
}

/** Ответ пришёл, но нужного в нём нет. */
export const missing = (): Failure => say(gone);

/** Страница не открылась. Испорченный адрес сервер называет неверным вводом, для человека это «такого нет». */
export const loadFailure = (error: unknown, title: MessageKey = 'errorDuringLoading'): Failure =>
  error instanceof ApiError && error.status === 400 ? missing() : failureText(error, title);

/** Непонятный сбой в разговоре с AI — это «AI не отвечает». */
export function aiFailure(error: unknown): Failure {
  const rule = ruleOf(error);
  if (!rule) log(error);
  return say(rule ?? aiDown);
}

const recipes: Record<Exclude<RecipeError, 'ai'>, Rule> = {
  invalidUrl: ['errorRecipeLink', 'errorRecipeLinkHint'],
  http: ['errorRecipePage', 'errorRecipePageHint', 'retry'],
  noIngredients: ['errorRecipeEmpty', 'errorRecipeEmptyHint'],
  youtube: ['errorRecipeVideo', 'errorRecipeVideoHint'],
};

/** Виноват не сайт с рецептом, а связь, вход или тариф. */
const ownCodes = ['NETWORK', 'UNAUTHORIZED', 'ACCESS_TOKEN_EXPIRED', 'REFRESH_TOKEN_EXPIRED', 'PREMIUM_REQUIRED', 'PLAN_UPGRADE_REQUIRED', 'TOO_MANY_REQUESTS'];

/** `cause` — ответ сервера Pora, из-за которого разбор остановился. */
export function recipeFailure(kind: RecipeError, cause?: unknown): Failure {
  if (kind === 'ai') return cause ? aiFailure(cause) : say(aiDown);
  if (kind === 'http' && cause instanceof ApiError && ownCodes.includes(cause.code)) return failureText(cause);
  return say(recipes[kind]);
}

/** Код приглашения не разобрали или сервер его не знает. */
export const badInvite = (): Failure => say(invite);
export const inviteFailure = (error: unknown): Failure =>
  error instanceof ApiError && [400, 404].includes(error.status) ? badInvite() : failureText(error);

/** Кода друга нет или он написан неверно. */
export const badFriendCode = (): Failure => say(['friendsCodeWrong', 'errorInviteCodeHint']);
export const friendCodeFailure = (error: unknown): Failure =>
  error instanceof ApiError && (error.code === 'NOT_FOUND' || error.code === 'INVALID_INPUT') ? badFriendCode() : friendFailure(error, 'friendsRequestExists');
/** 409 у каждого действия с друзьями значит своё: общее «данные изменились» ничего не объясняет. */
export const friendFailure = (error: unknown, conflict: MessageKey = 'errorConflict'): Failure =>
  error instanceof ApiError && error.status === 409 ? say([conflict]) : failureText(error, 'changeFailed');
/** Активность видят только друзья и участники общих списков. */
export const activityFailure = (error: unknown): Failure =>
  error instanceof ApiError && error.status === 403 ? say(['friendActivityClosed', 'friendActivityClosedHint', undefined, 'bag']) : loadFailure(error, 'friendActivityFailed');

/** Подсказка, когда запроса не было: поле пустое или заполнено не до конца. */
export const note = (key: MessageKey): Failure => ({ title: t(key) });

/** Одной строкой — для короткого сообщения. */
export const failureLine = ({ title, hint }: Failure): string => (hint ? t('errorLine', { title, hint }) : title);
