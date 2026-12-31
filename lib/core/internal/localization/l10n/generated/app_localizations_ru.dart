// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get language => 'Язык';

  @override
  String sendAgainAfter(int seconds) {
    return 'Отправить ещё раз через $seconds с';
  }

  @override
  String get authPrivatePolicy =>
      'Продолжая, вы соглашаетесь с\nУсловиями и Политикой конфиденциальности';

  @override
  String get authTitle => 'Вход';

  @override
  String get authSubtitle => 'Введите телефон или почту — пришлём код.';

  @override
  String get authJoinButton => 'Получить код';

  @override
  String get userCreateProfileNameRequired => 'Может все-же скажете имя?';

  @override
  String get authEmailSubtitle => 'Введите почту — пришлём код.';

  @override
  String get authErrorInvalidEmail => 'Неверный адрес почты';

  @override
  String get authErrorInvalidPhone => 'Неверный телефон или email!';

  @override
  String authPhoneSendOtp(String isPhone) {
    String _temp0 = intl.Intl.selectLogic(isPhone, {
      'true': 'в Telegram',
      'false': 'на почту',
      'other': 'на указанный адрес',
    });
    return 'Код придёт $_temp0';
  }

  @override
  String get otpTitle => 'Введите код';

  @override
  String get otpEnterCodeSentTo => 'Отправили на';

  @override
  String get otpResend => 'Отправить еще раз';

  @override
  String get otpVerifyButton => 'Войти';

  @override
  String get otpValidationLength => 'Введите 6-значный код';

  @override
  String get otpValidationDigits => 'Код состоит только из цифр';

  @override
  String get authSwitchToEmail => 'Войти по почте';

  @override
  String get listUrgent => 'Срочно';

  @override
  String get listAdd => 'Добавить';

  @override
  String get predictionsAddToList => 'В список';

  @override
  String get predictionsDismiss => 'Не надо';

  @override
  String get itemDetailMarkBought => 'Отметить купленным';

  @override
  String get itemDetailDelete => 'Удалить из списка';

  @override
  String get settingsNotifications => 'Уведомления';

  @override
  String get settingsPrivacy => 'Приватность и данные';

  @override
  String get settingsAboutPora => 'О Pora';

  @override
  String get settingsLogout => 'Выйти';

  @override
  String get settingsInvitePill => 'Пригласить';

  @override
  String get householdInviteTitle => 'Пригласить в список';

  @override
  String get householdInviteDescription =>
      'Отправьте ссылку. Кто откроет её, сможет добавлять и отмечать покупки.';

  @override
  String get householdShareLink => 'Поделиться ссылкой';

  @override
  String get householdCopyCode => 'Скопировали в буфер обмена!';

  @override
  String get householdInviteCodeLabel => 'Код приглашения';

  @override
  String get householdCopyPill => 'Копировать';

  @override
  String get notificationsTitle => 'Уведомления';

  @override
  String get notificationsReadAll => 'Прочитать все';

  @override
  String get userCreateProfileTitle => 'Как вас зовут?';

  @override
  String get userCreateProfileSubtitle =>
      'Имя увидят те, с кем у вас общий список.';

  @override
  String get userCreateProfileNameHint => 'Ваше имя';

  @override
  String get userCreateProfileSkip => 'Пропустить';

  @override
  String get userCreateProfileNext => 'Готово';

  @override
  String get searchHint => 'Название продукта…';

  @override
  String get searchNothingFound => 'Ничего не найдено';

  @override
  String get insightsTitle => 'Инсайты';

  @override
  String get recipeImportTitle => 'Рецепт по ссылке';

  @override
  String get recipeIngredients => 'Ингредиенты';

  @override
  String recipeAddToListCta(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    return 'Добавить в список: $countString';
  }

  @override
  String get recipeParseButton => 'Разобрать';

  @override
  String get navList => 'Списки';

  @override
  String get navPora => 'Пора';

  @override
  String get navProfile => 'Профиль';

  @override
  String peopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count человека',
      many: '$count человек',
      few: '$count человека',
      one: '$count человек',
    );
    return '$_temp0';
  }

  @override
  String productsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count продукта',
      many: '$count продуктов',
      few: '$count продукта',
      one: '$count продукт',
    );
    return '$_temp0';
  }

  @override
  String listsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count списка',
      many: '$count списков',
      few: '$count списка',
      one: '$count список',
    );
    return '$_temp0';
  }

  @override
  String get update => 'Обновить';

  @override
  String get connectionSuccess => 'Присоединились';

  @override
  String get familiesNoUrgent => 'Нет срочного';

  @override
  String get errorDuringLoading => 'Не удалось загрузить данные';

  @override
  String get familiesCreate => 'Создать';

  @override
  String get familiesConnect => 'Присоединиться';

  @override
  String get newList => 'Новый список';

  @override
  String get listNamePlaceholder => 'Название списка';

  @override
  String get cancel => 'Отмена';

  @override
  String get personal => 'Личное';

  @override
  String get notify => 'Уведомить';

  @override
  String get notifyEveryone => 'Всем';

  @override
  String get notifyRecipients => 'Кому';

  @override
  String get notifyAddCustom => 'Добавить имя';

  @override
  String get notifyMessageLabel => 'Сообщение';

  @override
  String notifyHint(String itemName) {
    return 'Срочно купи $itemName';
  }

  @override
  String get notifySend => 'Отправить';

  @override
  String get notifySent => 'Уведомление отправлено';

  @override
  String get advancedSettings => 'Помощник Pora';

  @override
  String get appearance => 'Тема';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get themeSystem => 'Как в системе';

  @override
  String get granted => 'Разрешено';

  @override
  String get denied => 'Запрещено';

  @override
  String get requestPermission => 'Разрешить';

  @override
  String get askBeforeDelete => 'Спрашивать перед удалением';

  @override
  String get about => 'О приложении';

  @override
  String get version => 'Версия';

  @override
  String get deleteItemTitle => 'Удалить продукт?';

  @override
  String get deleteItemBody => 'Действие нельзя отменить.';

  @override
  String get dontAskAgain => 'Не спрашивать снова';

  @override
  String get delete => 'Удалить';

  @override
  String get returnToList => 'Вернуть в список';

  @override
  String get nooneToNotify => 'Некого уведомлять';

  @override
  String get notFound => 'Не найдено';

  @override
  String get recipeEmptyHint =>
      'Вставьте ссылку на рецепт и нажмите «Разобрать». Потом снимите отметки с того, что уже есть дома.';

  @override
  String get done => 'Готово';

  @override
  String get pushToken => 'Токен push-уведомлений';

  @override
  String get resync => 'Синхронизировать';

  @override
  String get membersScreenTitle => 'Участники';

  @override
  String get owner => 'Владелец';

  @override
  String get member => 'Участник';

  @override
  String get productName => 'Название';

  @override
  String get section => 'Раздел';

  @override
  String get unit => 'Единица';

  @override
  String get priorityHigh => 'Высокий';

  @override
  String get priorityMed => 'Средний';

  @override
  String get priorityLow => 'Низкий';

  @override
  String get urgent => 'Срочно';

  @override
  String get remindEvery => 'Напоминать каждые';

  @override
  String get days => 'дн.';

  @override
  String get customValue => 'Своё…';

  @override
  String get save => 'Сохранить';

  @override
  String addedByName(String name) {
    return 'Добавил(а): $name';
  }

  @override
  String get splashLoadingSlow => 'Уже почти загрузились…';

  @override
  String get groupDeletionTitle =>
      'Удалить список? Он исчезнет у всех участников.';

  @override
  String get retry => 'Повторить';

  @override
  String get supportMessage => 'Отзывы и поддержка';

  @override
  String get supportMessageBottomSheetTopDescription =>
      'Ваше сообщение будет отправлено в службу поддержки. Пожалуйста, укажите как можно больше подробностей.';

  @override
  String get supportMessageBottomSheetSendButton => 'Отправить';

  @override
  String get supportMessageBottomSheetUnderButtonText =>
      'Мы ответим как можно скорее на вашу почту Gmail или прямо в приложении!';

  @override
  String get predictionsNothingSoon =>
      'Сейчас всё есть. Когда продукт пора будет купить снова, он появится здесь.';

  @override
  String get predictionsSectionSoon => 'Скоро закончится';

  @override
  String get refresh => 'Обновить';

  @override
  String get fallbackTip1 =>
      'Храните зелень как букет: в стакане с водой, накрыв пакетом — стоит 2 недели.';

  @override
  String get fallbackTip2 =>
      'Соль в тесто добавляйте в конце — она замедляет работу дрожжей.';

  @override
  String get fallbackTip3 =>
      'Чтобы лук не жёгся при резке — подержите его 15 минут в морозилке.';

  @override
  String get fallbackTip4 =>
      'Пересоленный суп спасает сырой картофель: положите на 10 минут, вытащите.';

  @override
  String get fallbackTip5 =>
      'Проверяйте свежесть яиц в воде: тонет — свежее, всплывает — на выброс.';

  @override
  String get fallbackTip6 =>
      'Разогревайте пиццу на сковороде под крышкой — корочка снова хрустит.';

  @override
  String get fallbackTip7 =>
      'Замороженное мясо режется тоньше — за 20 минут до нарезки в морозилку.';

  @override
  String get fallbackTip8 =>
      'Лимон отдаёт больше сока если катать его ладонью по столу перед резкой.';

  @override
  String get fallbackTip9 =>
      'Сахар в томатный соус убирает лишнюю кислоту — щепотки достаточно.';

  @override
  String get fallbackTip10 =>
      'Хлеб в морозилке живёт месяц; тост из замороженного — как свежий.';

  @override
  String get aiTipOfDayLabel => 'Совет дня';

  @override
  String get aiTipOfDayTopic => 'сегодня';

  @override
  String get aiCtaTitle => 'Спросить помощника';

  @override
  String get chatSample1 => 'Что приготовить из курицы и риса?';

  @override
  String get chatSample2 => 'Чем заменить сметану в тесте?';

  @override
  String get chatSample3 => 'Как хранить зелень чтобы не вяла?';

  @override
  String get chatSample4 => 'Рецепт быстрого ужина на 20 минут';

  @override
  String get chatSample5 => 'Как использовать овощи, пока они не испортились?';

  @override
  String get chatSample6 => 'Составь список для 3 простых завтраков';

  @override
  String get chatSample7 => 'Что приготовить на двоих при небольшом бюджете?';

  @override
  String get chatSample8 => 'Сколько хранится готовый рис в холодильнике?';

  @override
  String get chatSample9 => 'Посоветуй вегетарианский ужин с белком';

  @override
  String get chatSample10 => 'Чем заменить сливочное масло в этом рецепте?';

  @override
  String get chatSample11 => 'Составь три ужина из того, что уже есть';

  @override
  String get chatSample12 => 'Что приготовить из остатков за 15 минут?';

  @override
  String get chatSample13 => 'Предложи рецепт без продуктов-аллергенов';

  @override
  String get chatSample14 => 'Как сделать это блюдо дешевле?';

  @override
  String get chatTyping => 'PORA печатает…';

  @override
  String get chatInputHint => 'Спросите что-нибудь…';

  @override
  String get tipTopicHerbs => 'зелень';

  @override
  String get tipTopicBaking => 'выпечка';

  @override
  String get tipTopicSoups => 'супы';

  @override
  String get tipTopicMeat => 'мясо';

  @override
  String get tipTopicFish => 'рыба';

  @override
  String get tipTopicVegetables => 'овощи';

  @override
  String get tipTopicStorage => 'хранение продуктов';

  @override
  String get tipTopicKitchenHacks => 'кухонные лайфхаки';

  @override
  String get tipTopicSpices => 'специи';

  @override
  String get tipTopicDough => 'тесто';

  @override
  String get tipTopicBreakfast => 'завтраки';

  @override
  String get tipTopicDinner => 'ужины';

  @override
  String get tipTopicsSectionTitle => 'Темы советов';

  @override
  String get tipTopicsSectionDescription =>
      'Выберите какие темы совета появляются';

  @override
  String get tipTopicsAddCustom => 'Добавить свою тему';

  @override
  String get tipTopicsCustomLabel => 'Свои темы';

  @override
  String get tipTopicsPredefinedLabel => 'Предустановленные';

  @override
  String get tipTopicsEmpty => 'Ни одной темы не выбрано — совет будет общий';

  @override
  String get insightsChampionKicker => 'Чаще всего берёте';

  @override
  String insightsChampionSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count раза',
      many: '$count раз',
      few: '$count раза',
      one: '$count раз',
    );
    return 'куплено $_temp0';
  }

  @override
  String insightsStreakDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days дня подряд',
      many: '$days дней подряд',
      few: '$days дня подряд',
      one: '$days день подряд',
    );
    return '$_temp0';
  }

  @override
  String get insightsStreakSubtitle => 'ведёте список — не сбавляйте';

  @override
  String insightsFreqEvery(int days) {
    return '~раз в $days дн.';
  }

  @override
  String get insightsPopular => 'Часто покупаете';

  @override
  String get insightsStatsProducts => 'продуктов';

  @override
  String get insightsEmpty => 'Пока нет данных — начните добавлять продукты';

  @override
  String get notificationsClearAll => 'Очистить все';

  @override
  String get notificationsDelete => 'Удалить';

  @override
  String get notificationsGroupToday => 'Сегодня';

  @override
  String get notificationsGroupYesterday => 'Вчера';

  @override
  String get notificationsEmptyTitle => 'Тишина';

  @override
  String get notificationsEmptyBody => 'Новые уведомления появятся здесь';

  @override
  String get offlineWriteBlocked => 'Нет интернета — изменение не сохранится';

  @override
  String get offlineSavedQueued => 'Сохранено. Отправим, когда появится сеть';

  @override
  String offlineSyncDropped(int count) {
    return 'Не синхронизировано изменений: $count';
  }

  @override
  String get offlineReadBanner =>
      'Нет сети. Показан последний сохранённый список.';

  @override
  String get chatImportRecipeCta => 'Импортировать рецепт';

  @override
  String get listsEmptyTitle => 'Списков у вас пока нет';

  @override
  String get aiConfigRow => 'Своя модель Pora-AI';

  @override
  String get aiConfigRowSubtitle => 'Свой ключ OpenRouter и модели';

  @override
  String get aiConfigTitle => 'Модель Pora-AI';

  @override
  String get aiConfigIntro =>
      'Подключите свой ключ OpenRouter и выберите модели для Pora-AI. Оставьте поле пустым, чтобы использовать значение по умолчанию.';

  @override
  String get aiConfigApiKeyLabel => 'API-ключ OpenRouter';

  @override
  String get aiConfigApiKeyHint => 'sk-or-...';

  @override
  String get aiConfigModelsSection => 'Модели';

  @override
  String get aiConfigPoraModelLabel => 'Модель PORA-AI';

  @override
  String get aiConfigPoraModelHint => 'например, openai/gpt-4o-mini';

  @override
  String get aiConfigTipsModelLabel => 'Модель подсказок (Tips)';

  @override
  String get aiConfigTipsModelHint => 'Пусто — как в приложении';

  @override
  String get aiConfigNeedKeyNote =>
      'Введите API-ключ, чтобы задать свои модели';

  @override
  String get aiConfigReset => 'Сбросить к значениям по умолчанию';

  @override
  String get aiConfigSaved => 'Настройки Pora-AI сохранены';

  @override
  String get aiConfigResetDone =>
      'Восстановлены настройки Pora-AI по умолчанию';

  @override
  String get aiConfigInfoTitle => 'Как подключить свою модель';

  @override
  String get aiConfigInfoBody =>
      '1. Создайте бесплатный аккаунт на openrouter.ai.\n2. Откройте раздел Keys, создайте новый API-ключ и вставьте его сюда.\n3. На странице openrouter.ai/models скопируйте идентификатор модели (например, openai/gpt-4o-mini или anthropic/claude-3.5-sonnet).\n4. Вставьте идентификатор в поле PORA-AI. Поле Tips необязательно — оставьте пустым, чтобы использовать модель приложения по умолчанию с вашим ключом.\n\nКлюч хранится только на этом устройстве и используется только для ваших запросов к Pora-AI.';

  @override
  String get aiConfigInfoClose => 'Понятно';

  @override
  String get supportEmptyError => 'Сначала напишите сообщение';

  @override
  String get supportSent => 'Сообщение отправлено — скоро ответим';

  @override
  String get supportFailed => 'Не удалось отправить сообщение';

  @override
  String get feedbackKindProblem => 'Проблема';

  @override
  String get feedbackKindIdea => 'Идея';

  @override
  String get feedbackKindOther => 'Другое';

  @override
  String get feedbackHintProblem =>
      'Опишите, что пошло не так и как это повторить...';

  @override
  String get feedbackHintIdea => 'Опишите функцию, которую хотели бы видеть...';

  @override
  String get supportSheetHint => 'Опишите проблему или пожелание...';

  @override
  String get shortcutAddItem => 'Добавить товар';

  @override
  String importantReminderTitle(String product) {
    return 'Купи $product';
  }

  @override
  String importantReminderFrom(String user) {
    return 'от $user';
  }

  @override
  String get importantReminderBody => 'Отметьте «Куплено», когда купите';

  @override
  String get importantReminderMarkBought => 'Куплено';

  @override
  String get liveActivityTestRow => 'Тест Live Activity';

  @override
  String get liveActivityTestSample => 'Молоко';

  @override
  String get listPickerTitle => 'В какой список добавить?';

  @override
  String get listPickerEmpty => 'Списков пока нет — сначала создайте';

  @override
  String get predictionsAdded => 'Добавлено в список';

  @override
  String get tripNext => 'Дальше';

  @override
  String get tripChannel => 'Поход в магазин';

  @override
  String get shortcutOpenLists => 'Открыть списки';

  @override
  String get shortcutOpenPora => 'Спросить Pora-AI';

  @override
  String insightsPeriodDays(int days) {
    return '$days дн.';
  }

  @override
  String insightsStreakBest(int days) {
    return 'Рекорд: $days';
  }

  @override
  String get insightsStreakStart => 'Заходите каждый день, чтобы начать серию';

  @override
  String get insightsKpiAdded => 'добавлено';

  @override
  String get insightsKpiBought => 'куплено';

  @override
  String get insightsKpiCompletion => 'добавленного куплено';

  @override
  String get insightsKpiActiveDays => 'активных дней';

  @override
  String get insightsKpiMinutes => 'минут в приложении';

  @override
  String get insightsKpiSessions => 'сессий';

  @override
  String insightsAvgSession(String minutes) {
    return '≈$minutes мин за сессию';
  }

  @override
  String get insightsActivityTitle => 'Добавлено и куплено';

  @override
  String get insightsActivityEmpty => 'За этот период активности пока нет';

  @override
  String get insightsHeatmapTitle => 'Активность за 4 недели';

  @override
  String get insightsLess => 'меньше';

  @override
  String get insightsMore => 'больше';

  @override
  String get insightsRhythmTitle => 'Ваш ритм';

  @override
  String get insightsPartMorning => 'Утро';

  @override
  String get insightsPartAfternoon => 'День';

  @override
  String get insightsPartEvening => 'Вечер';

  @override
  String get insightsPartNight => 'Ночь';

  @override
  String get insightsPeakMorning => 'Чаще всего вы активны утром';

  @override
  String get insightsPeakAfternoon => 'Чаще всего вы активны днём';

  @override
  String get insightsPeakEvening => 'Чаще всего вы активны вечером';

  @override
  String get insightsPeakNight => 'Чаще всего вы активны ночью';

  @override
  String insightsPeakWeekday(String day) {
    return 'Самый активный день — $day';
  }

  @override
  String get insightsCategoriesTitle => 'Что вы добавляете';

  @override
  String get insightsDueSoonTitle => 'Пора докупить';

  @override
  String get insightsDueNow => 'уже пора';

  @override
  String insightsDueInDays(int days) {
    return 'через ~$days дн.';
  }

  @override
  String get insightsTopBoughtTitle => 'Чаще всего покупали за период';

  @override
  String get insightsEngagementTitle => 'Как вы пользуетесь Pora';

  @override
  String get insightsKpiListsOpened => 'открытий списков';

  @override
  String get insightsKpiListsCreated => 'списков создано';

  @override
  String get insightsKpiRecipes => 'рецептов импортировано';

  @override
  String get insightsKpiAi => 'сообщений Pora';

  @override
  String get insightsKpiDeleted => 'удалено позиций';

  @override
  String get insightsAllTimeTitle => 'За всё время';

  @override
  String get insightsKpiReminders => 'с напоминанием';

  @override
  String get insightsKpiUrgent => 'срочных';

  @override
  String get insightsLocalNote =>
      'Статистика пользования считается на этом устройстве';

  @override
  String get insightsNoUsageYet => 'Статистика появится по мере использования';

  @override
  String get settingsDeleteAccount => 'Удалить аккаунт';

  @override
  String get deleteAccountTitle => 'Удалить аккаунт?';

  @override
  String get deleteAccountBody =>
      'Вы сразу выйдете на всех устройствах, а через 7 дней профиль, личные списки и статистика удалятся безвозвратно. Чтобы отменить удаление, войдите в аккаунт в течение этих 7 дней. Общие семейные списки останутся у семьи; если вы владелец семьи, права перейдут самому давнему участнику. Автопродление подписки Google Play будет отключено.';

  @override
  String get deleteAccountConfirmTitle => 'Точно удалить аккаунт?';

  @override
  String get deleteAccountConfirmBody =>
      'Через 7 дней вернуть аккаунт и данные будет нельзя.';

  @override
  String get deleteAccountScheduled =>
      'Аккаунт удалится через 7 дней. Чтобы отменить, войдите снова';

  @override
  String get deleteAccountFailed => 'Не удалось удалить аккаунт';

  @override
  String get chatReportAi => 'Пожаловаться';

  @override
  String get chatReportSent => 'Спасибо, мы проверим этот ответ.';

  @override
  String get chatReportFailed => 'Не удалось отправить жалобу';

  @override
  String get aiDisclaimer =>
      'Pora AI может ошибаться. Проверяйте важную информацию.';

  @override
  String get groupLeaveTitle => 'Выйти из списка? У остальных он останется.';

  @override
  String get groupDeleteOwnerOnly => 'Удалить список может только владелец';

  @override
  String get groupDeleteFailed => 'Не удалось удалить список';

  @override
  String get groupLeaveFailed => 'Не удалось выйти из списка';

  @override
  String get listNoProductsTitle => 'Пока нет продуктов';

  @override
  String get listNoProductsSubtitle => 'Напишите внизу, что купить';

  @override
  String get unitPcs => 'шт';

  @override
  String get unitG => 'г';

  @override
  String get unitKg => 'кг';

  @override
  String get unitMl => 'мл';

  @override
  String get unitL => 'л';

  @override
  String get unitPack => 'уп';

  @override
  String get sectionProduce => 'Овощи и фрукты';

  @override
  String get sectionDairy => 'Молочное';

  @override
  String get sectionMeat => 'Мясо и рыба';

  @override
  String get sectionPantry => 'Бакалея';

  @override
  String get sectionDrinks => 'Напитки';

  @override
  String get sectionBread => 'Хлеб';

  @override
  String get sectionMisc => 'Разное';

  @override
  String get sectionOther => 'Прочее';

  @override
  String get predictionBoughtRegularly => 'Покупаете регулярно';

  @override
  String get predictionBoughtToday => 'куплено сегодня';

  @override
  String get predictionBoughtYesterday => 'куплено вчера';

  @override
  String predictionBoughtDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'куплено $days дня назад',
      many: 'куплено $days дней назад',
      few: 'куплено $days дня назад',
      one: 'куплено $days день назад',
    );
    return '$_temp0';
  }

  @override
  String get homeTitle => 'Списки';

  @override
  String itemsLeft(int count) {
    return 'осталось $count';
  }

  @override
  String get allBought => 'Всё куплено';

  @override
  String get listEmpty => 'Пусто';

  @override
  String get haveInviteCode => 'У меня есть код приглашения';

  @override
  String get sharedList => 'Общий список';

  @override
  String get sharedListHint => 'Можно пригласить других людей';

  @override
  String get quickAddHint => 'Молоко 2 л, хлеб';

  @override
  String get quickAddFailed => 'Не удалось добавить';

  @override
  String get changeFailed => 'Не удалось сохранить';

  @override
  String get more => 'Ещё';

  @override
  String editItem(String name) {
    return 'Изменить: $name';
  }

  @override
  String get search => 'Поиск';

  @override
  String get addFromRecipe => 'Добавить из рецепта';

  @override
  String get deleteList => 'Удалить список';

  @override
  String get leaveList => 'Выйти из списка';

  @override
  String get shopMode => 'В магазин';

  @override
  String get shopTaken => 'Взято';

  @override
  String shopLater(String name) {
    return 'Позже, сначала $name';
  }

  @override
  String shopUndo(String name) {
    return 'Вернуть: $name';
  }

  @override
  String get shopBack => 'К списку';

  @override
  String get callFamily => 'Позвать семью';

  @override
  String get callFamilySent => 'Семья получила уведомление';

  @override
  String get callFamilyNobody => 'Ни у кого в семье не включены уведомления';

  @override
  String get callFamilyRecent => 'Семья уже знает';

  @override
  String get callFamilyFailed => 'Не удалось позвать семью';

  @override
  String shopAdded(String names) {
    return 'Добавили: $names';
  }

  @override
  String get itemSetsAdd => 'Добавить набор';

  @override
  String get itemSetsSave => 'Сохранить как набор';

  @override
  String get itemSetsTitle => 'Наборы';

  @override
  String get itemSetsMine => 'Мои наборы';

  @override
  String get itemSetsBuiltin => 'Готовые наборы';

  @override
  String get itemSetsPersonal => 'Личный';

  @override
  String get itemSetsAlready => 'Уже в списке';

  @override
  String itemSetsAddCount(int count) {
    return 'Добавить $count';
  }

  @override
  String itemSetsAdded(int count) {
    return 'Добавлено товаров: $count';
  }

  @override
  String get itemSetsName => 'Название';

  @override
  String get itemSetsItems => 'Товары через запятую';

  @override
  String get itemSetsSaveAction => 'Сохранить';

  @override
  String get itemSetsEdit => 'Изменить';

  @override
  String get itemSetsDelete => 'Удалить';

  @override
  String itemSetsDeleteConfirm(String name) {
    return 'Удалить набор «$name»?';
  }

  @override
  String get itemSetsLimit => 'Наборов уже 50: удалите ненужные';

  @override
  String get itemSetsSaved => 'Набор сохранён';

  @override
  String get itemSetsEmpty => 'Своих наборов пока нет';

  @override
  String get itemSetsLoadFailed => 'Не удалось загрузить наборы';

  @override
  String get setBbqName => 'Шашлыки';

  @override
  String get setBbqItems =>
      'Мясо 1 кг, Лук 500 г, Уголь 1 уп, Кетчуп, Лаваш, Овощи';

  @override
  String get setBreakfastName => 'Завтраки на неделю';

  @override
  String get setBreakfastItems =>
      'Яйца 10 шт, Молоко 2 л, Хлеб, Сыр, Творог, Фрукты';

  @override
  String get setCleaningName => 'Уборка';

  @override
  String get setCleaningItems =>
      'Средство для посуды, Губки 1 уп, Мусорные пакеты 1 уп, Бумажные полотенца, Средство для пола';

  @override
  String get setBakingName => 'Выпечка';

  @override
  String get setBakingItems =>
      'Мука 1 кг, Сахар 1 кг, Яйца 10 шт, Масло сливочное, Разрыхлитель';

  @override
  String get setTripName => 'В дорогу';

  @override
  String get setTripItems =>
      'Вода 2 л, Бутерброды, Фрукты, Влажные салфетки, Перекус';

  @override
  String get joinListTitle => 'Код приглашения';

  @override
  String get joinListHint =>
      'Его показывает тот, кто приглашает: в меню списка, «Пригласить».';

  @override
  String get joinListFailed => 'Код приглашения не подошёл';

  @override
  String get loadFailed => 'Не удалось загрузить списки';

  @override
  String get itemRemind => 'Напоминать';

  @override
  String get notifyAboutItem => 'Напомнить другим';

  @override
  String get homeWidgetEmpty => 'Списков пока нет';

  @override
  String get premiumTitle => 'Pora Premium';

  @override
  String get premiumHeadline => 'Больше помощи с покупками';

  @override
  String get premiumActive => 'Premium подключён';

  @override
  String get premiumSettingsSubtitle => 'AI Pora и списки без ограничений';

  @override
  String get premiumFeatureAi => 'AI Pora';

  @override
  String get premiumFeatureAiSub => 'Чат и персональные советы';

  @override
  String get premiumFeatureLists => 'Списки без ограничений';

  @override
  String premiumListsUsage(int used, int limit) {
    return 'Использовано бесплатных списков: $used из $limit';
  }

  @override
  String get premiumFeatureRecipes => 'Импорт рецептов';

  @override
  String get premiumFeatureRecipesSub =>
      'Ингредиенты по ссылке попадают в список, а AI приводит их в порядок и переводит';

  @override
  String get premiumSubscribe => 'Оформить подписку';

  @override
  String get premiumTryFree => 'Попробовать бесплатно';

  @override
  String premiumTrial(String period) {
    return 'Пробный период: $period';
  }

  @override
  String premiumTerms(String price) {
    return '$price. Подписка продлевается автоматически, пока вы не отмените её в Google Play.';
  }

  @override
  String premiumTermsTrial(String trial, String price) {
    return 'Пробный период: $trial, затем $price. Подписка продлевается автоматически. Если отменить её в Google Play до конца пробного периода, деньги не спишутся.';
  }

  @override
  String get premiumRestore => 'Восстановить покупки';

  @override
  String get premiumManage => 'Управлять в Google Play';

  @override
  String premiumRenewsOn(String date) {
    return 'Продлится $date';
  }

  @override
  String premiumActiveUntil(String date) {
    return 'Действует до $date';
  }

  @override
  String get premiumPaymentProblem => 'Проблема с оплатой';

  @override
  String get premiumPaymentProblemSub =>
      'Обновите способ оплаты в Google Play, чтобы сохранить Premium';

  @override
  String get premiumUnavailable =>
      'На этом устройстве оформить подписку пока нельзя';

  @override
  String get premiumPlansFailed => 'Не удалось загрузить цены из Google Play';

  @override
  String get premiumNoticeActivated => 'Premium подключён. Спасибо!';

  @override
  String get premiumNoticePending =>
      'Платёж обрабатывается. Premium включится после оплаты';

  @override
  String get premiumNoticeDelayed =>
      'Пока не удалось подтвердить покупку. Premium включится, когда восстановится связь';

  @override
  String get premiumNoticeOtherAccount =>
      'Эта подписка привязана к другому аккаунту Pora';

  @override
  String get premiumNoticeNothing => 'Действующая подписка не найдена';

  @override
  String get premiumNoticeFailed => 'Покупка не удалась. Попробуйте ещё раз';

  @override
  String get premiumFeatureWeekMenu => 'Меню на неделю';

  @override
  String get premiumFeatureWeekMenuSub =>
      'AI составит меню и список того, что купить';

  @override
  String get premiumFreeKept =>
      'Без подписки остаются семейные списки, режим «В магазин» и синхронизация между устройствами.';

  @override
  String get premiumHowTitle => 'Как устроена подписка';

  @override
  String get premiumHowCancel => 'Отмена в любой момент';

  @override
  String get premiumHowCancelSub =>
      'В Google Play. Premium работает до конца оплаченного периода';

  @override
  String get premiumHowAccount => 'Привязана к аккаунту Pora';

  @override
  String get premiumHowAccountSub =>
      'Войдите на новом устройстве — Premium включится сам';

  @override
  String get premiumHowPersonal => 'Premium — личный или семейный';

  @override
  String get premiumHowPersonalSub =>
      'Семейный тариф действует и на участников вашей семьи. Общими списками семья пользуется бесплатно с любым тарифом';

  @override
  String periodDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня',
      many: '$count дней',
      few: '$count дня',
      one: '$count день',
    );
    return '$_temp0';
  }

  @override
  String periodMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count месяца',
      many: '$count месяцев',
      few: '$count месяца',
      one: 'месяц',
    );
    return '$_temp0';
  }

  @override
  String periodYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count года',
      many: '$count лет',
      few: '$count года',
      one: 'год',
    );
    return '$_temp0';
  }

  @override
  String get weekMenuTitle => 'Меню на неделю';

  @override
  String get weekMenuCuisine => 'Кухня';

  @override
  String get weekMenuCuisineHint => 'Любая';

  @override
  String get weekMenuWishes => 'Пожелания';

  @override
  String get weekMenuWishesHint => 'Например, без рыбы, быстро';

  @override
  String get weekMenuPeople => 'Порций';

  @override
  String get weekMenuGenerate => 'Составить меню';

  @override
  String get weekMenuContinue => 'Продолжить';

  @override
  String get weekMenuFailed => 'Не удалось составить меню до конца';

  @override
  String weekMenuPortion(String size) {
    return 'Порция $size';
  }

  @override
  String get weekMenuToBuy => 'Купить';

  @override
  String get weekMenuHave => 'Уже куплено или в списке';

  @override
  String weekMenuDishes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count блюд',
      few: '$count блюда',
      one: '$count блюдо',
    );
    return '$_temp0';
  }

  @override
  String get mealBreakfast => 'Завтрак';

  @override
  String get mealLunch => 'Обед';

  @override
  String get mealDinner => 'Ужин';

  @override
  String get listActionsApply => 'Применить';

  @override
  String listActionsCreate(String name) {
    return 'Новый список: $name';
  }

  @override
  String listActionsBought(String name) {
    return 'Куплено: $name';
  }

  @override
  String listActionsNotBought(String name) {
    return 'Снова купить: $name';
  }

  @override
  String listActionsDelete(String name) {
    return 'Удалить: $name';
  }

  @override
  String get exitConfirmTitle => 'Выйти из Pora?';

  @override
  String get exitConfirmAction => 'Выйти';

  @override
  String get askBeforeExit => 'Спрашивать перед выходом';

  @override
  String get settingsSounds => 'Звуки';

  @override
  String get settingsHaptics => 'Вибрация';

  @override
  String get hintsNext => 'Дальше';

  @override
  String get hintsDone => 'Понятно';

  @override
  String get hintsSkip => 'Пропустить';

  @override
  String hintsStep(int current, int total) {
    return '$current / $total';
  }

  @override
  String get hintHomeNewListTitle => 'Создайте список';

  @override
  String get hintHomeNewListBody =>
      'Заведите отдельные списки для продуктов, дома или праздника. Любым можно поделиться с семьёй.';

  @override
  String get hintHomeListTitle => 'Ваш список';

  @override
  String get hintHomeListBody =>
      'Нажмите, чтобы открыть. Картинки показывают, что осталось купить. В меню с тремя точками можно позвать семью или удалить список.';

  @override
  String get hintHomeBellTitle => 'Уведомления';

  @override
  String get hintHomeBellBody =>
      'Здесь собираются напоминания и новости о ваших списках и семье.';

  @override
  String get hintListAddTitle => 'Добавляйте товары';

  @override
  String get hintListAddBody =>
      'Напишите, что купить, и нажмите Enter. Несколько товаров — через запятую: молоко 2 л, хлеб.';

  @override
  String get hintListTileTitle => 'Отмечайте купленное';

  @override
  String get hintListTileBody =>
      'Нажмите на товар, когда он в корзине, ещё раз — чтобы вернуть. Долгое нажатие — изменить товар.';

  @override
  String get hintListShopTitle => 'В магазине';

  @override
  String get hintListShopBody =>
      'Показывает по одному товару и одну большую кнопку — удобно отмечать одной рукой.';

  @override
  String get hintListMoreTitle => 'Ещё действия';

  @override
  String get hintListMoreBody =>
      'Поиск по списку, наборы товаров и приглашение семьи.';

  @override
  String get hintListRecipeTitle => 'Товары из рецепта';

  @override
  String get hintListRecipeBody =>
      'Вставьте ссылку на рецепт, и ингредиенты попадут в список. Входит в Premium.';

  @override
  String get hintShopTakeTitle => 'Взяли товар?';

  @override
  String get hintShopTakeBody =>
      'Нажмите «Взято», и появится следующий. Если ошиблись, товар можно вернуть кнопкой, которая появится выше. Экран в это время не гаснет.';

  @override
  String get hintShopLaterTitle => 'Ещё не дошли до полки?';

  @override
  String get hintShopLaterBody =>
      'Отложите товар: он уйдёт в конец, а на экране появится следующий.';

  @override
  String get hintPoraSoonTitle => 'Что скоро закончится';

  @override
  String get hintPoraSoonBody =>
      'Pora замечает, как часто вы покупаете продукты, и подсказывает, что пора купить. Подсказки появятся после нескольких покупок.';

  @override
  String get hintPoraInsightsTitle => 'Инсайты';

  @override
  String get hintPoraInsightsBody =>
      'Здесь видно, что вы покупаете чаще всего и как часто. Входят не во все тарифы Premium.';

  @override
  String get hintPoraChatTitle => 'Помощник';

  @override
  String get hintPoraChatBody =>
      'Подскажет, что приготовить, и добавит продукты в список. Он может ошибаться, поэтому важное проверяйте. Входит в Premium.';

  @override
  String get hintPoraMenuTitle => 'Меню на неделю';

  @override
  String get hintPoraMenuBody =>
      'Pora составит меню на семь дней, а недостающие продукты добавит в список. Входит не во все тарифы Premium.';

  @override
  String get helpTitle => 'Помощь';

  @override
  String get helpReplayHints => 'Показать подсказки снова';

  @override
  String get helpReplayHintsSubtitle =>
      'В списках, в режиме «В магазине» и на вкладке Pora';

  @override
  String get helpReplayHintsDone =>
      'Подсказки появятся, когда вы снова откроете эти экраны';

  @override
  String get helpFaqTitle => 'Вопросы и ответы';

  @override
  String get helpFaqAddManyQ => 'Как добавить сразу несколько товаров?';

  @override
  String get helpFaqAddManyA =>
      'Напишите их в одну строку через запятую, например: молоко 2 л, хлеб, яйца 10. Количество и единицы распознаются сами.';

  @override
  String get helpFaqBoughtQ => 'Как отметить товар купленным?';

  @override
  String get helpFaqBoughtA =>
      'Нажмите на его плитку в списке. Повторное нажатие вернёт товар. Чтобы изменить количество или другие детали, нажмите на плитку и подержите.';

  @override
  String get helpFaqShareQ => 'Как поделиться списком с семьёй?';

  @override
  String get helpFaqShareA =>
      'Откройте список, нажмите меню с тремя точками и выберите «Пригласить». Отправьте код или ссылку семье. Чтобы присоединиться к чужому списку, нажмите «У меня есть код приглашения» на экране списков.';

  @override
  String get helpFaqShopModeQ => 'Что такое режим «В магазине»?';

  @override
  String get helpFaqShopModeA =>
      'Экран для похода в магазин: один товар и одна большая кнопка, чтобы его отметить. Открывается кнопкой «В магазин» в списке.';

  @override
  String get helpFaqPoraQ => 'Что показывает вкладка Pora?';

  @override
  String get helpFaqPoraA =>
      'Товары, которые скоро закончатся, — по тому, как часто вы их покупаете. Любой можно добавить в список одним нажатием.';

  @override
  String get helpFaqRecipeQ => 'Как добавить продукты из рецепта?';

  @override
  String get helpFaqRecipeA =>
      'Откройте список, нажмите «Добавить из рецепта», вставьте ссылку и нажмите «Разобрать». Снимите отметки с того, что уже есть дома, и добавьте остальное. На Android ссылкой можно поделиться с Pora из браузера: она подставится, когда вы откроете импорт. Импорт рецептов входит в Premium.';

  @override
  String get helpFaqPremiumQ => 'Что бесплатно, а что входит в Premium?';

  @override
  String get helpFaqPremiumA =>
      'Бесплатно: семейные списки, напоминания, режим «В магазине» и синхронизация между устройствами. В Premium: списки без ограничений, импорт рецептов и помощник. Меню на неделю и инсайты входят не во все тарифы.';

  @override
  String get helpFaqBoughtGoneQ => 'Куда пропадают купленные товары?';

  @override
  String get helpFaqBoughtGoneA =>
      'Примерно через сутки после покупки они сами исчезают из списка. Товары с повторяющимся напоминанием остаются и снова попадают в покупки.';

  @override
  String get helpFaqSetsQ => 'Как быстро добавить одни и те же товары?';

  @override
  String get helpFaqSetsA =>
      'Сохраните их как набор: откройте список, нажмите меню с тремя точками и выберите «Сохранить как набор». Потом добавляйте их все сразу через «Добавить набор».';

  @override
  String get helpFaqOfflineQ => 'Работает ли Pora без интернета?';

  @override
  String get helpFaqOfflineA =>
      'Списки, которые вы уже открывали, видны и без сети. Товары можно отмечать, менять и удалять: изменения отправятся, когда появится интернет. Чтобы добавить новый товар, нужна сеть.';

  @override
  String get helpFaqDeleteAccountQ => 'Как удалить аккаунт?';

  @override
  String get helpFaqDeleteAccountA =>
      'Откройте вкладку «Профиль» и нажмите «Удалить аккаунт» внизу. Данные удалятся через 7 дней. Чтобы отменить удаление, войдите в аккаунт за это время.';

  @override
  String get authPasswordSignIn => 'Войти по логину и паролю';

  @override
  String get passwordSignInTitle => 'Логин и пароль';

  @override
  String get passwordSignInSubtitle => 'Введите логин и пароль.';

  @override
  String get passwordSignInButton => 'Войти';

  @override
  String get passwordRegisterTitle => 'Новый аккаунт';

  @override
  String get passwordRegisterSubtitle =>
      'Придумайте логин и пароль. Телефон и почта не нужны.';

  @override
  String get passwordRegisterButton => 'Зарегистрироваться';

  @override
  String get passwordToRegister => 'Нет аккаунта? Создать';

  @override
  String get passwordToSignIn => 'Уже есть аккаунт? Войти';

  @override
  String get passwordNoRecovery =>
      'Сохраните пароль: без него этот аккаунт не восстановить.';

  @override
  String get socialDivider => 'Или войдите через';

  @override
  String socialSignInWith(String provider) {
    return 'Вход через $provider';
  }

  @override
  String get passwordForgot => 'Забыли пароль?';

  @override
  String get passwordRecoverHint =>
      'Сохраните пароль. Чтобы можно было восстановить доступ, потом привяжите Telegram: «Профиль», «Логин и пароль».';

  @override
  String get socialTelegramSubtitle =>
      'Нажмите «Запустить» в боте Pora. Он пришлёт код: вернитесь по кнопке из бота или введите код здесь.';

  @override
  String get socialWaitSubtitle =>
      'Подтвердите вход в браузере. Потом вы вернётесь сюда.';

  @override
  String socialOpenAgain(String provider) {
    return 'Открыть $provider ещё раз';
  }

  @override
  String get socialRecoverTitle => 'Восстановление доступа';

  @override
  String get socialRecoverButton => 'Сохранить и войти';

  @override
  String get socialLinkTitle => 'Привязать Telegram';

  @override
  String get socialLinkButton => 'Привязать';

  @override
  String get socialContinue => 'Продолжить';

  @override
  String get socialCodeInvalid =>
      'Код неверный или устарел. Проверьте его или начните заново';

  @override
  String get socialTaken =>
      'Этот аккаунт уже привязан к другому пользователю Pora';

  @override
  String get socialNotLinked =>
      'Этот Telegram не привязан к аккаунту Pora. Войдите другим способом или создайте аккаунт';

  @override
  String get socialUnavailable => 'Этот способ входа сейчас недоступен';

  @override
  String get socialCancelled => 'Вход отменён';

  @override
  String get telegramRecovery => 'Восстановление через Telegram';

  @override
  String get telegramLinkHint =>
      'Привяжите Telegram, чтобы сбросить забытый пароль';

  @override
  String get telegramLinkedHint => 'Нажмите, чтобы привязать другой аккаунт';

  @override
  String get telegramLinkedBadge => 'Привязан';

  @override
  String get telegramLinked => 'Telegram привязан';

  @override
  String get passwordLoginLabel => 'Логин';

  @override
  String get passwordLabel => 'Пароль';

  @override
  String get passwordNewLabel => 'Новый пароль';

  @override
  String get passwordCurrentLabel => 'Текущий пароль';

  @override
  String get passwordShow => 'Показать пароль';

  @override
  String get passwordHide => 'Скрыть пароль';

  @override
  String get passwordLoginInvalid =>
      'От 3 до 32 символов: латинские буквы, цифры, точка, дефис, подчёркивание';

  @override
  String get passwordTooShort => 'Не меньше 8 символов';

  @override
  String get passwordTooLong => 'Слишком длинный пароль';

  @override
  String get passwordSameAsLogin => 'Пароль не должен совпадать с логином';

  @override
  String get passwordRequired => 'Введите пароль';

  @override
  String get passwordWrong => 'Неверный логин или пароль';

  @override
  String get passwordCurrentWrong => 'Текущий пароль неверный';

  @override
  String get passwordLoginTaken => 'Этот логин уже занят';

  @override
  String get signInFailed => 'Не удалось войти';

  @override
  String get passwordSettingsSubtitle => 'Чтобы входить без кода';

  @override
  String get passwordSaved => 'Пароль сохранён';

  @override
  String get quickSignInTitle => 'Быстрый вход';

  @override
  String quickSignInMethod(String method) {
    String _temp0 = intl.Intl.selectLogic(method, {
      'faceId': 'Face ID',
      'touchId': 'Touch ID',
      'screenLock': 'Блокировка экрана',
      'other': 'Отпечаток или лицо',
    });
    return '$_temp0';
  }

  @override
  String quickSignInButton(String method) {
    String _temp0 = intl.Intl.selectLogic(method, {
      'faceId': 'Войти с Face ID',
      'touchId': 'Войти с Touch ID',
      'screenLock': 'Войти по коду экрана',
      'other': 'Войти по отпечатку или лицу',
    });
    return '$_temp0';
  }

  @override
  String get quickSignInReason =>
      'Подтвердите, что это вы, чтобы входить в Pora';

  @override
  String get quickSignInExpired =>
      'Сохранённый вход устарел. Войдите обычным способом';

  @override
  String get quickSignInLocked =>
      'Слишком много попыток. Разблокируйте экран кодом и попробуйте снова';

  @override
  String get quickSignInUnavailable =>
      'Не удалось проверить вас на этом устройстве';

  @override
  String get logoutTitle => 'Выйти?';

  @override
  String get logoutKeepBody =>
      'Быстрый вход включён: вернуться можно без пароля и кода. Если устройством будет пользоваться кто-то другой, забудьте аккаунт.';

  @override
  String get logoutKeep => 'Выйти';

  @override
  String get logoutForget => 'Выйти и забыть аккаунт';

  @override
  String premiumActivePlan(String plan) {
    return 'Premium подключён: $plan';
  }

  @override
  String premiumAiLeft(int percent) {
    return 'Осталось лимита AI: $percent%';
  }

  @override
  String get premiumAiLeftSub => 'Обновится первого числа следующего месяца';

  @override
  String premiumPlanAi(int count) {
    return 'Около $count запросов к AI в месяц';
  }

  @override
  String get insightsEntrySubtitle => 'Что вы покупаете чаще всего и как часто';

  @override
  String searchAddItem(String name) {
    return 'Добавить «$name»';
  }

  @override
  String get renameList => 'Переименовать список';

  @override
  String get premiumHowCancelSubNeutral =>
      'Там же, где оформляли подписку. Premium работает до конца оплаченного периода';

  @override
  String get premiumPaymentProblemSubNeutral =>
      'Обновите способ оплаты там, где оформляли подписку, чтобы сохранить Premium';

  @override
  String get deleteAccountBodyNeutral =>
      'Вы сразу выйдете на всех устройствах, а через 7 дней профиль, личные списки и статистика удалятся безвозвратно. Чтобы отменить удаление, войдите в аккаунт в течение этих 7 дней. Общие семейные списки останутся у семьи; если вы владелец семьи, права перейдут самому давнему участнику. Автопродление подписки будет отключено.';

  @override
  String premiumPlanFamily(int count) {
    return 'Premium для семьи: до $count человек, лимит AI общий';
  }

  @override
  String get premiumShared => 'Подписку оформил участник вашей семьи';

  @override
  String get premiumChangePlan => 'Сменить тариф';

  @override
  String get premiumChangePlanHint =>
      'Новый тариф начнёт действовать сразу. Остаток оплаченного времени Google Play зачтёт';

  @override
  String premiumNotInPlan(String feature) {
    return '«$feature» не входит в ваш тариф';
  }

  @override
  String premiumOnlyInPlans(String plans) {
    return 'Только в тарифах: $plans';
  }

  @override
  String get premiumNoticeOtherGoogle =>
      'Подписка оформлена с другого аккаунта Google. Сменить тариф можно только с него';

  @override
  String get premiumPopular => 'Самый популярный';

  @override
  String get legalTerms => 'Условия использования';

  @override
  String get legalRights => 'Авторские права';

  @override
  String errorLine(String title, String hint) {
    return '$title. $hint';
  }

  @override
  String get errorNetwork => 'Нет интернета';

  @override
  String get errorNetworkHint => 'Проверьте подключение и попробуйте ещё раз';

  @override
  String get errorTimeout => 'Сервер долго не отвечает';

  @override
  String get errorTimeoutHint => 'Попробуйте ещё раз через минуту';

  @override
  String get errorServer => 'Pora временно недоступна';

  @override
  String get errorServerHint => 'Попробуйте ещё раз через пару минут';

  @override
  String get errorUnknown => 'Что-то пошло не так';

  @override
  String get errorUnknownHint =>
      'Попробуйте ещё раз. Если не поможет, напишите в поддержку';

  @override
  String get errorSession => 'Нужно войти заново';

  @override
  String get errorSessionHint => 'Выйдите из аккаунта и войдите снова';

  @override
  String get errorForbidden => 'Нет доступа';

  @override
  String get errorForbiddenHint => 'Попросите доступ у владельца списка';

  @override
  String get errorNotFound => 'Этого больше нет';

  @override
  String get errorNotFoundHint => 'Возможно, его удалил кто-то из участников';

  @override
  String get errorConflict => 'Данные уже изменились';

  @override
  String get errorConflictHint => 'Обновите экран и попробуйте ещё раз';

  @override
  String get errorInvalid => 'Что-то заполнено неверно';

  @override
  String get errorInvalidHint => 'Проверьте данные и попробуйте ещё раз';

  @override
  String get errorFile => 'Файл слишком большой';

  @override
  String get errorFileHint => 'Выберите файл поменьше';

  @override
  String get errorRate => 'Слишком много попыток';

  @override
  String get errorRateHint => 'Подождите немного и попробуйте ещё раз';

  @override
  String get errorStorage => 'Не удалось сохранить на устройстве';

  @override
  String get errorStorageHint =>
      'Проверьте, есть ли свободное место, и перезапустите приложение';

  @override
  String get errorNotSaved => 'Эти данные ещё не загружены';

  @override
  String get errorNotSavedHint => 'Подключитесь к интернету, чтобы их увидеть';

  @override
  String get errorListLimit => 'Больше списков создать нельзя';

  @override
  String get errorListLimitHint =>
      'Удалите ненужный список или выберите тариф Premium';

  @override
  String get errorAiLimit => 'Лимит AI Pora на сегодня исчерпан';

  @override
  String get errorAiLimitHint => 'Завтра можно будет продолжить';

  @override
  String get errorAiBudget => 'Лимит AI Pora на этот месяц исчерпан';

  @override
  String get errorAiBudgetHint => 'Он обновится первого числа';

  @override
  String get errorAiDown => 'AI Pora сейчас не отвечает';

  @override
  String get errorAiKey => 'Сервис AI не принял ваш ключ';

  @override
  String get errorAiKeyHint => 'Проверьте ключ и баланс в настройках AI';

  @override
  String get errorPremium => 'Это доступно с подпиской Premium';

  @override
  String get errorPremiumHint => 'Выберите тариф, чтобы продолжить';

  @override
  String get errorPlan => 'Это не входит в ваш тариф';

  @override
  String get errorPlanHint => 'Смените тариф, чтобы продолжить';

  @override
  String get errorSeePlans => 'Тарифы';

  @override
  String get errorPurchase => 'Google Play не подтвердил покупку';

  @override
  String get errorPurchaseHint => 'Подождите немного и восстановите покупки';

  @override
  String get errorPurchaseTaken => 'Подписка привязана к другому аккаунту Pora';

  @override
  String get errorPurchaseTakenHint => 'Войдите в тот аккаунт, где её оформили';

  @override
  String get errorBilling => 'Оплата временно недоступна';

  @override
  String get errorRecipeLink => 'Это не похоже на ссылку';

  @override
  String get errorRecipeLinkHint =>
      'Скопируйте адрес страницы с рецептом целиком';

  @override
  String get errorRecipePage => 'Страница с рецептом не открылась';

  @override
  String get errorRecipePageHint => 'Проверьте ссылку или вставьте другую';

  @override
  String get errorRecipeEmpty => 'Ингредиенты на странице не нашлись';

  @override
  String get errorRecipeEmptyHint =>
      'Вставьте ссылку на страницу с полным рецептом';

  @override
  String get errorRecipeVideo => 'Не удалось прочитать рецепт из видео';

  @override
  String get errorRecipeVideoHint =>
      'Выберите видео с ингредиентами в описании';

  @override
  String get errorCodeWrong => 'Код не подошёл';

  @override
  String get errorCodeWrongHint => 'Проверьте его или запросите новый';

  @override
  String get errorCodeExpired => 'Код устарел';

  @override
  String get errorCodeExpiredHint => 'Запросите новый код';

  @override
  String get errorPhone => 'Номер телефона введён неверно';

  @override
  String get errorRecipePartly => 'Часть продуктов не добавилась';

  @override
  String get errorRecipePartlyHint => 'Проверьте список и добавьте недостающие';

  @override
  String get chatApplyRetryHint => 'Нажмите кнопку ещё раз, чтобы закончить';

  @override
  String get errorChatApply => 'Изменения внесены не полностью';

  @override
  String get errorNotify => 'Не удалось отправить уведомление';

  @override
  String get errorNotifications => 'Не удалось загрузить уведомления';

  @override
  String get errorInviteCode => 'Не удалось создать приглашение';

  @override
  String get errorInviteCodeHint => 'Проверьте код или попросите новый';

  @override
  String get errorCodeSend => 'Не удалось отправить код';

  @override
  String get errorCodeSent => 'Код отправлен ещё раз';

  @override
  String get friendsTitle => 'Друзья';

  @override
  String get friendsLoadFailed => 'Не удалось загрузить друзей';

  @override
  String get friendsEmptyTitle => 'Добавьте первого друга';

  @override
  String get friendsEmptyHint =>
      'Друга можно звать в списки без ссылок и кодов и видеть, как часто он покупает.';

  @override
  String get friendsIncomingTitle => 'Хотят добавить вас';

  @override
  String get friendsInvitationsTitle => 'Приглашения в списки';

  @override
  String friendsInvitedBy(String name) {
    return 'Приглашает $name';
  }

  @override
  String get friendsAccept => 'Принять';

  @override
  String get friendsDecline => 'Отклонить';

  @override
  String friendsWeek(int added, int bought) {
    return 'За неделю добавлено $added, куплено $bought';
  }

  @override
  String get friendsWeekNone => 'За неделю ничего нового';

  @override
  String get friendsSuggestionsTitle => 'Вы вместе в списках';

  @override
  String get friendsAdd => 'Добавить';

  @override
  String get friendsAddAsFriend => 'Добавить в друзья';

  @override
  String get friendsWaitingTitle => 'Ждём ответа';

  @override
  String get friendsCancelRequest => 'Отозвать';

  @override
  String get friendsMyCode => 'Ваш код';

  @override
  String get friendsMyCodeHint =>
      'Отправьте его другу: по коду вас добавят один раз, дальше он не нужен.';

  @override
  String get friendsShareCode => 'Отправить код';

  @override
  String friendsShareText(String code) {
    return 'Добавьте меня в друзья в Pora: «Друзья», код $code';
  }

  @override
  String get friendsAddTitle => 'Добавить по коду';

  @override
  String get friendsCodePlaceholder => 'Код друга';

  @override
  String get friendsCodeWrong => 'Такого кода нет';

  @override
  String get friendsRequestSent => 'Заявка отправлена';

  @override
  String get friendsNowFriends => 'Теперь вы друзья';

  @override
  String get friendsRequestExists => 'Вы уже отправили заявку или дружите';

  @override
  String get friendsOwnCode => 'Это ваш код';

  @override
  String get friendsOwnCodeHint => 'Введите код друга';

  @override
  String get friendsShareActivity => 'Показывать друзьям мою активность';

  @override
  String get friendsShareActivityHint =>
      'Друзья видят, сколько вы добавили и купили. Названия товаров видны только участникам общих списков, им активность видна всегда.';

  @override
  String get friendsNoName => 'Без имени';

  @override
  String get friendsInvite => 'Позвать в список';

  @override
  String get friendsInviteTitle => 'Позвать друзей';

  @override
  String get friendsInviteSent => 'Приглашение отправлено';

  @override
  String get friendsInviteExists => 'Человек уже приглашён или в списке';

  @override
  String get friendsAlreadyInList => 'Уже в списке';

  @override
  String get friendsNoSharedLists => 'Общих списков пока нет';

  @override
  String get friendsRemove => 'Удалить из друзей';

  @override
  String get friendsRemoveTitle => 'Удалить из друзей? Общие списки останутся.';

  @override
  String get friendActivitySharedOnly => 'Здесь только ваши общие списки';

  @override
  String get friendActivityRecent => 'Последнее в общих списках';

  @override
  String get friendActivityRecentEmpty => 'В общих списках пока тихо';

  @override
  String friendActivityAdded(String list) {
    return 'Добавлено, $list';
  }

  @override
  String friendActivityBought(String list) {
    return 'Куплено, $list';
  }

  @override
  String get friendActivityFailed => 'Не удалось загрузить активность';

  @override
  String get friendActivityClosed => 'Активность скрыта';

  @override
  String get friendActivityClosedHint =>
      'Её видят друзья и участники общих списков';
}
