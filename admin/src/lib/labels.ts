export const EVENT_LABELS: Record<string, string> = {
  user_signed_up: 'Регистрация',
  list_created: 'Список создан',
  item_added: 'Товар добавлен',
  item_bought: 'Товар куплен',
  item_deleted: 'Товар удалён',
  family_created: 'Семья создана',
  family_joined: 'Вступление в семью',
  shopping_trip_started: 'Семью позвали в магазин',
  item_set_created: 'Набор создан',
  item_set_applied: 'Набор добавлен в список',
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
  guest_visit: 'Визит на сайт без входа',
  guest_page_view: 'Страница сайта без входа',
};

/** Страницы сайта, которые видит гость, по именам маршрутов. */
export const SITE_PAGE_LABELS: Record<string, string> = {
  LandingRoute: 'Главная',
  AuthRoute: 'Вход',
  PasswordAuthRoute: 'Вход по паролю',
  SupportRoute: 'Поддержка',
  PrivacyRoute: 'Конфиденциальность',
  TermsRoute: 'Условия',
  RightsRoute: 'Права',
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

export const AI_ALIAS_LABELS: Record<string, string> = {
  'pora-chat': 'Чат',
  'pora-tips': 'Советы к списку',
  'pora-icons': 'Картинки и разделы товаров',
};

/** Картинки приложения (ProductCatalog.kinds) по их кодам. */
export const PRODUCT_ICON_LABELS: Record<string, string> = {
  apple: 'Яблоко',
  avocado: 'Авокадо',
  bag: 'Пакет (ничего не подошло)',
  banana: 'Банан',
  beer: 'Пиво',
  berry: 'Ягоды',
  bottle_milk: 'Молоко в бутылке',
  bread: 'Хлеб',
  butter: 'Масло сливочное',
  cabbage: 'Капуста',
  can: 'Консервы',
  candy: 'Конфеты',
  carrot: 'Морковь',
  cheese: 'Сыр',
  chicken: 'Курица',
  chocolate: 'Шоколад',
  coffee: 'Кофе',
  cookie: 'Печенье',
  croissant: 'Круассан',
  cucumber: 'Огурец',
  detergent: 'Бытовая химия',
  egg: 'Яйца',
  fish: 'Рыба',
  flour: 'Мука',
  frozen: 'Заморозка',
  garlic: 'Чеснок',
  grain: 'Крупа',
  grape: 'Виноград',
  greens: 'Зелень',
  honey: 'Мёд',
  icecream: 'Мороженое',
  juice: 'Сок',
  lemon: 'Лимон',
  meat: 'Мясо',
  milk: 'Молоко',
  mushroom: 'Грибы',
  nuts: 'Орехи',
  oil: 'Масло растительное',
  onion: 'Лук',
  orange: 'Апельсин',
  paper: 'Бумага',
  pasta: 'Макароны',
  pear: 'Груша',
  pepper: 'Перец',
  pet: 'Корм для животных',
  potato: 'Картофель',
  salt: 'Соль и специи',
  sauce: 'Соус',
  sausage: 'Колбаса',
  soap: 'Мыло и гигиена',
  soda: 'Газировка',
  sugar: 'Сахар',
  tea: 'Чай',
  tomato: 'Помидор',
  water: 'Вода',
  watermelon: 'Арбуз',
  wine: 'Вино',
  yogurt: 'Йогурт',
};

export const AI_EFFORT_LABELS: Record<string, string> = {
  none: 'выключены',
  minimal: 'минимальные',
  low: 'короткие',
  medium: 'средние',
  high: 'долгие',
};

export const EXPENSE_LABELS: Record<string, string> = {
  month: 'каждый месяц',
  year: 'каждый год',
  once: 'один раз',
};

export const AUDIT_LABELS: Record<string, string> = {
  login: 'Вход',
  login_failed: 'Неудачный вход',
  login_blocked: 'Вход заблокирован: много попыток',
  totp_enabled: 'Подключена 2FA',
  'POST /api/admin/logout': 'Выход',
  'POST /api/admin/push': 'Рассылка всем',
  'POST /api/admin/users/:user_id/subscription': 'Выдан Premium',
  'DELETE /api/admin/users/:user_id/subscription': 'Отозван Premium',
  'POST /api/admin/users/:user_id/ai-budget': 'Изменён бюджет ИИ',
  'PUT /api/admin/ai/models/:alias': 'Смена модели AI',
  'PUT /api/admin/ai/decisions': 'Картинка и раздел товара заданы вручную',
  'DELETE /api/admin/ai/decisions': 'Сброшено решение о товаре',
  'PUT /api/admin/plans/:code': 'Изменён тариф',
  'PUT /api/admin/finance/settings': 'Изменены ставки',
  'POST /api/admin/finance/expenses': 'Добавлен расход',
  'PUT /api/admin/finance/expenses/:expense_id': 'Изменён расход',
  'DELETE /api/admin/finance/expenses/:expense_id': 'Удалён расход',
};
