export const EVENT_LABELS: Record<string, string> = {
  user_signed_up: 'Регистрация',
  list_created: 'Список создан',
  item_added: 'Товар добавлен',
  item_bought: 'Товар куплен',
  item_deleted: 'Товар удалён',
  family_created: 'Семья создана',
  family_joined: 'Вступление в семью',
  shopping_trip_started: 'Семью позвали в магазин',
  session_start: 'Сессия',
  screen_view: 'Экран',
  ai_chat_opened: 'AI-чат открыт',
  ai_message_sent: 'AI-сообщение',
  ai_tip_generated: 'AI-совет',
  recipe_import: 'Импорт рецепта',
  support_message_sent: 'Поддержка',
  view_mode_changed: 'Режим отображения',
  paywall_viewed: 'Экран подписки',
  subscription_started: 'Подписка началась',
  subscription_expired: 'Подписка закончилась',
};

export const FUNNEL_LABELS: Record<string, string> = {
  signed_up: 'Зарегистрировались',
  created_list: 'Создали список',
  added_item: 'Добавили товар',
  bought_item: 'Купили товар',
  joined_family: 'В семье',
};

export const FEATURE_LABELS: Record<string, string> = {
  ai_chat: 'AI-чат',
  recipes: 'Импорт рецептов',
  families: 'Семьи',
};

export const SUBSCRIPTION_LABELS: Record<string, string> = {
  none: 'нет',
  active: 'действует',
  grace_period: 'не прошла оплата, доступ пока есть',
  canceled: 'отменена, действует до конца периода',
  on_hold: 'не прошла оплата, доступа нет',
  paused: 'приостановлена',
  pending: 'ждёт оплаты',
  expired: 'закончилась',
};

export const PLATFORM_LABELS: Record<string, string> = {
  ios: 'iOS',
  android: 'Android',
};
