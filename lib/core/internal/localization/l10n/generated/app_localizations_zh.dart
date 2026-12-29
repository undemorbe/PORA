// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get language => '语言';

  @override
  String sendAgainAfter(int seconds) {
    return '$seconds 秒后可重新发送';
  }

  @override
  String get authPrivatePolicy => '继续即表示你同意\n《服务条款》和《隐私政策》';

  @override
  String get authTitle => '登录';

  @override
  String get authSubtitle => '输入手机号或邮箱，我们会发送验证码。';

  @override
  String get authJoinButton => '获取验证码';

  @override
  String get userCreateProfileNameRequired => '能告诉我们你的名字吗？';

  @override
  String get authEmailSubtitle => '输入邮箱，我们会发送验证码。';

  @override
  String get authErrorInvalidEmail => '邮箱地址无效';

  @override
  String get authErrorInvalidPhone => '手机号或邮箱无效！';

  @override
  String authPhoneSendOtp(String isPhone) {
    String _temp0 = intl.Intl.selectLogic(isPhone, {
      'true': 'Telegram',
      'false': '邮箱',
      'other': '该地址',
    });
    return '验证码将发送到$_temp0';
  }

  @override
  String get otpTitle => '输入验证码';

  @override
  String get otpEnterCodeSentTo => '已发送至';

  @override
  String get otpResend => '重新发送';

  @override
  String get otpVerifyButton => '登录';

  @override
  String get otpValidationLength => '请输入 6 位验证码';

  @override
  String get otpValidationDigits => '验证码只能包含数字';

  @override
  String get authSwitchToEmail => '使用邮箱登录';

  @override
  String get listUrgent => '紧急';

  @override
  String get listAdd => '添加';

  @override
  String get predictionsAddToList => '加入清单';

  @override
  String get predictionsDismiss => '不用了';

  @override
  String get itemDetailMarkBought => '标记为已购买';

  @override
  String get itemDetailDelete => '从清单中移除';

  @override
  String get settingsNotifications => '通知';

  @override
  String get settingsPrivacy => '隐私与数据';

  @override
  String get settingsAboutPora => '关于 Pora';

  @override
  String get settingsLogout => '退出登录';

  @override
  String get settingsInvitePill => '邀请';

  @override
  String get householdInviteTitle => '邀请加入清单';

  @override
  String get householdInviteDescription => '发送链接。打开链接的人可以添加和勾选商品。';

  @override
  String get householdShareLink => '分享链接';

  @override
  String get householdCopyCode => '已复制到剪贴板！';

  @override
  String get householdInviteCodeLabel => '邀请码';

  @override
  String get householdCopyPill => '复制';

  @override
  String get notificationsTitle => '通知';

  @override
  String get notificationsReadAll => '全部已读';

  @override
  String get userCreateProfileTitle => '你叫什么名字？';

  @override
  String get userCreateProfileSubtitle => '与你共享清单的人会看到。';

  @override
  String get userCreateProfileNameHint => '你的名字';

  @override
  String get userCreateProfileSkip => '跳过';

  @override
  String get userCreateProfileNext => '完成';

  @override
  String get searchHint => '商品或食谱…';

  @override
  String get searchNothingFound => '未找到内容';

  @override
  String get insightsTitle => '洞察';

  @override
  String get recipeImportTitle => '从链接导入食谱';

  @override
  String get recipeIngredients => '食材';

  @override
  String recipeAddToListCta(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    return '添加到清单：$countString';
  }

  @override
  String get recipeParseButton => '解析';

  @override
  String get navList => '清单';

  @override
  String get navPora => 'Pora';

  @override
  String get navProfile => '个人资料';

  @override
  String peopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 人',
    );
    return '$_temp0';
  }

  @override
  String productsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件商品',
    );
    return '$_temp0';
  }

  @override
  String listsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个清单',
    );
    return '$_temp0';
  }

  @override
  String get update => '刷新';

  @override
  String get connectionSuccess => '已加入';

  @override
  String get familiesNoUrgent => '暂无紧急事项';

  @override
  String get errorDuringLoading => '无法加载数据';

  @override
  String get familiesCreate => '创建';

  @override
  String get familiesConnect => '加入';

  @override
  String get newList => '新清单';

  @override
  String get listNamePlaceholder => '清单名称';

  @override
  String get cancel => '取消';

  @override
  String get personal => '个人';

  @override
  String get notify => '通知';

  @override
  String get notifyEveryone => '所有人';

  @override
  String get notifyRecipients => '发送给';

  @override
  String get notifyAddCustom => '添加姓名';

  @override
  String get notifyMessageLabel => '消息';

  @override
  String notifyHint(String itemName) {
    return '紧急购买 $itemName';
  }

  @override
  String get notifySend => '发送';

  @override
  String get notifySent => '通知已发送';

  @override
  String get advancedSettings => 'Pora 助手';

  @override
  String get appearance => '主题';

  @override
  String get themeLight => '浅色';

  @override
  String get themeDark => '深色';

  @override
  String get themeSystem => '跟随系统';

  @override
  String get granted => '已允许';

  @override
  String get denied => '已拒绝';

  @override
  String get requestPermission => '允许';

  @override
  String get askBeforeDelete => '删除前询问';

  @override
  String get about => '关于';

  @override
  String get version => '版本';

  @override
  String get deleteItemTitle => '删除此商品？';

  @override
  String get deleteItemBody => '此操作无法撤销。';

  @override
  String get dontAskAgain => '不再询问';

  @override
  String get delete => '删除';

  @override
  String get returnToList => '返回清单';

  @override
  String get nooneToNotify => '没有可通知的人';

  @override
  String get notFound => '未找到';

  @override
  String get recipeEmptyHint => '粘贴食谱链接并点按“解析”，然后取消勾选家里已有的。';

  @override
  String get done => '完成';

  @override
  String get pushToken => '推送令牌';

  @override
  String get resync => '同步';

  @override
  String get membersScreenTitle => '成员';

  @override
  String get owner => '所有者';

  @override
  String get member => '成员';

  @override
  String get productName => '名称';

  @override
  String get section => '分类';

  @override
  String get unit => '单位';

  @override
  String get priorityHigh => '高';

  @override
  String get priorityMed => '中';

  @override
  String get priorityLow => '低';

  @override
  String get urgent => '紧急';

  @override
  String get remindEvery => '提醒周期';

  @override
  String get days => '天';

  @override
  String get customValue => '自定义…';

  @override
  String get save => '保存';

  @override
  String addedByName(String name) {
    return '添加者：$name';
  }

  @override
  String get splashLoadingSlow => '快完成了…';

  @override
  String get groupDeletionTitle => '删除清单？所有成员都将看不到它。';

  @override
  String get retry => '重试';

  @override
  String get supportMessage => '反馈与支持';

  @override
  String get supportMessageBottomSheetTopDescription =>
      '你的消息将发送给客服团队。请尽可能详细地描述问题。';

  @override
  String get supportMessageBottomSheetSendButton => '发送';

  @override
  String get supportMessageBottomSheetUnderButtonText => '我们会尽快通过邮件或应用内消息回复你！';

  @override
  String get predictionsNothingSoon => '目前什么都不缺。需要再次购买的商品会显示在这里。';

  @override
  String get predictionsSectionSoon => '即将用完';

  @override
  String get refresh => '刷新';

  @override
  String get fallbackTip1 => '像插花一样保存香草：插进一杯水里，再用袋子罩住，可保鲜 2 周。';

  @override
  String get fallbackTip2 => '最后再往面团里加盐，因为盐会抑制酵母。';

  @override
  String get fallbackTip3 => '切洋葱前先放进冷冻室冰 15 分钟，就不会辣眼睛了。';

  @override
  String get fallbackTip4 => '汤太咸了？放一个生土豆煮 10 分钟，能吸走多余的盐分。';

  @override
  String get fallbackTip5 => '把鸡蛋放进水里检验新鲜度：下沉的新鲜，浮起的就扔掉。';

  @override
  String get fallbackTip6 => '用加盖的平底锅加热披萨，饼皮会重新变脆。';

  @override
  String get fallbackTip7 => '冷冻过的肉更容易切薄：切之前放冷冻室 20 分钟。';

  @override
  String get fallbackTip8 => '切柠檬前先在台面上滚一滚，能挤出更多汁。';

  @override
  String get fallbackTip9 => '番茄酱汁里加一小撮糖，可以中和酸味。';

  @override
  String get fallbackTip10 => '面包放冷冻室可以保存一个月，烤的时候无需解冻，直接烤即可。';

  @override
  String get aiTipOfDayLabel => '今日提示';

  @override
  String get aiTipOfDayTopic => '今天';

  @override
  String get aiCtaTitle => '问问助手';

  @override
  String get chatSample1 => '鸡肉和米饭能做什么菜？';

  @override
  String get chatSample2 => '面团里的酸奶油可以用什么代替？';

  @override
  String get chatSample3 => '香草怎么保存才不会蔫？';

  @override
  String get chatSample4 => '20 分钟快手晚餐食谱';

  @override
  String get chatSample5 => '怎样在蔬菜变质前把它们用完？';

  @override
  String get chatSample6 => '帮我列一份 3 种简单早餐的购物清单';

  @override
  String get chatSample7 => '预算不多，两个人做什么吃好？';

  @override
  String get chatSample8 => '熟米饭在冰箱里能放多久？';

  @override
  String get chatSample9 => '推荐一份高蛋白的素食晚餐';

  @override
  String get chatSample10 => '这道菜里的黄油可以用什么代替？';

  @override
  String get chatSample11 => '用我现有的食材安排三顿晚餐';

  @override
  String get chatSample12 => '剩菜 15 分钟内能做什么？';

  @override
  String get chatSample13 => '根据我的清单推荐一道不含过敏原的菜';

  @override
  String get chatSample14 => '怎样让这顿饭更省钱？';

  @override
  String get chatTyping => 'PORA 正在输入…';

  @override
  String get chatInputHint => '随便问…';

  @override
  String get tipTopicHerbs => '香草';

  @override
  String get tipTopicBaking => '烘焙';

  @override
  String get tipTopicSoups => '汤';

  @override
  String get tipTopicMeat => '肉类';

  @override
  String get tipTopicFish => '鱼类';

  @override
  String get tipTopicVegetables => '蔬菜';

  @override
  String get tipTopicStorage => '食物保存';

  @override
  String get tipTopicKitchenHacks => '厨房技巧';

  @override
  String get tipTopicSpices => '香料';

  @override
  String get tipTopicDough => '面团';

  @override
  String get tipTopicBreakfast => '早餐';

  @override
  String get tipTopicDinner => '晚餐';

  @override
  String get tipTopicsSectionTitle => '小贴士主题';

  @override
  String get tipTopicsSectionDescription => '选择小贴士的主题范围';

  @override
  String get tipTopicsAddCustom => '添加自定义主题';

  @override
  String get tipTopicsCustomLabel => '自定义';

  @override
  String get tipTopicsPredefinedLabel => '预设';

  @override
  String get tipTopicsEmpty => '未选择主题，将显示通用小贴士';

  @override
  String get insightsChampionKicker => '最常购买';

  @override
  String insightsChampionSubtitle(int count) {
    return '已购买 $count 次';
  }

  @override
  String insightsStreakDays(int days) {
    return '连续 $days 天';
  }

  @override
  String get insightsStreakSubtitle => '状态正佳，继续保持';

  @override
  String insightsFreqEvery(int days) {
    return '~每 $days 天';
  }

  @override
  String get insightsPopular => '你经常购买';

  @override
  String get insightsStatsProducts => '件商品';

  @override
  String get insightsEmpty => '暂无数据，先添加一些商品吧';

  @override
  String get notificationsClearAll => '全部清除';

  @override
  String get notificationsDelete => '删除';

  @override
  String get notificationsGroupToday => '今天';

  @override
  String get notificationsGroupYesterday => '昨天';

  @override
  String get notificationsEmptyTitle => '一切安静';

  @override
  String get notificationsEmptyBody => '新通知会显示在这里';

  @override
  String get offlineWriteBlocked => '无网络，此更改不会保存';

  @override
  String get offlineSavedQueued => '已保存。联网后将自动发送';

  @override
  String offlineSyncDropped(int count) {
    return '$count 项更改同步失败';
  }

  @override
  String get offlineReadBanner => '离线。显示上次保存的清单。';

  @override
  String get chatImportRecipeCta => '导入食谱';

  @override
  String get listsEmptyTitle => '你还没有任何清单';

  @override
  String get aiConfigRow => '自定义 Pora-AI 模型';

  @override
  String get aiConfigRowSubtitle => '使用你自己的 OpenRouter 密钥和模型';

  @override
  String get aiConfigTitle => 'Pora-AI 模型';

  @override
  String get aiConfigIntro =>
      '连接你自己的 OpenRouter API 密钥并选择 Pora-AI 使用的模型。留空则使用应用默认值。';

  @override
  String get aiConfigApiKeyLabel => 'OpenRouter API 密钥';

  @override
  String get aiConfigApiKeyHint => 'sk-or-...';

  @override
  String get aiConfigModelsSection => '模型';

  @override
  String get aiConfigPoraModelLabel => 'PORA-AI 模型';

  @override
  String get aiConfigPoraModelHint => '例如 openai/gpt-4o-mini';

  @override
  String get aiConfigTipsModelLabel => '小贴士 (Tips) 模型';

  @override
  String get aiConfigTipsModelHint => '留空 — 与应用默认相同';

  @override
  String get aiConfigNeedKeyNote => '输入 API 密钥后才能选择自定义模型';

  @override
  String get aiConfigReset => '恢复默认';

  @override
  String get aiConfigSaved => '已保存 Pora-AI 设置';

  @override
  String get aiConfigResetDone => '已恢复 Pora-AI 默认设置';

  @override
  String get aiConfigInfoTitle => '如何连接你的模型';

  @override
  String get aiConfigInfoBody =>
      '1. 在 openrouter.ai 注册一个免费账户。\n2. 打开 Keys，创建一个新的 API 密钥并粘贴到这里。\n3. 在 openrouter.ai/models 复制一个模型 ID（例如 openai/gpt-4o-mini 或 anthropic/claude-3.5-sonnet）。\n4. 将 ID 粘贴到 PORA-AI 字段。Tips 字段可选——留空即可用你的密钥调用应用默认模型。\n\n你的密钥仅存储在本设备上，且仅用于你的 Pora-AI 请求。';

  @override
  String get aiConfigInfoClose => '知道了';

  @override
  String get supportEmptyError => '请先填写消息内容';

  @override
  String get supportSent => '消息已发送——我们会尽快回复';

  @override
  String get supportFailed => '无法发送消息';

  @override
  String get feedbackKindProblem => '问题';

  @override
  String get feedbackKindIdea => '建议';

  @override
  String get feedbackKindOther => '其他';

  @override
  String get feedbackHintProblem => '请描述出了什么问题以及复现步骤……';

  @override
  String get feedbackHintIdea => '请描述你希望增加的功能……';

  @override
  String get supportSheetHint => '描述你的问题或反馈……';

  @override
  String get shortcutAddItem => '添加商品';

  @override
  String importantReminderTitle(String product) {
    return '购买 $product';
  }

  @override
  String importantReminderFrom(String user) {
    return '来自 $user';
  }

  @override
  String get importantReminderBody => '买到后请标记「已购买」';

  @override
  String get importantReminderMarkBought => '已购买';

  @override
  String get liveActivityTestRow => '测试 Live Activity';

  @override
  String get liveActivityTestSample => '牛奶';

  @override
  String get listPickerTitle => '添加到哪个清单？';

  @override
  String get listPickerEmpty => '还没有清单——请先创建一个';

  @override
  String get predictionsAdded => '已加入清单';

  @override
  String get tripNext => '接下来';

  @override
  String get tripChannel => '购物行程';

  @override
  String get shortcutOpenLists => '打开清单';

  @override
  String get shortcutOpenPora => '问 Pora-AI';

  @override
  String insightsPeriodDays(int days) {
    return '$days天';
  }

  @override
  String insightsStreakBest(int days) {
    return '最长纪录：$days';
  }

  @override
  String get insightsStreakStart => '每天打开 Pora，开启连续记录';

  @override
  String get insightsKpiAdded => '已添加';

  @override
  String get insightsKpiBought => '已购买';

  @override
  String get insightsKpiCompletion => '添加后已购买';

  @override
  String get insightsKpiActiveDays => '活跃天数';

  @override
  String get insightsKpiMinutes => '使用分钟数';

  @override
  String get insightsKpiSessions => '次会话';

  @override
  String insightsAvgSession(String minutes) {
    return '每次约 $minutes 分钟';
  }

  @override
  String get insightsActivityTitle => '添加与购买';

  @override
  String get insightsActivityEmpty => '该时段暂无活动';

  @override
  String get insightsHeatmapTitle => '近 4 周活跃度';

  @override
  String get insightsLess => '少';

  @override
  String get insightsMore => '多';

  @override
  String get insightsRhythmTitle => '你的节奏';

  @override
  String get insightsPartMorning => '早上';

  @override
  String get insightsPartAfternoon => '下午';

  @override
  String get insightsPartEvening => '晚上';

  @override
  String get insightsPartNight => '夜间';

  @override
  String get insightsPeakMorning => '你在早上最活跃';

  @override
  String get insightsPeakAfternoon => '你在下午最活跃';

  @override
  String get insightsPeakEvening => '你在晚上最活跃';

  @override
  String get insightsPeakNight => '你在夜间最活跃';

  @override
  String insightsPeakWeekday(String day) {
    return '最活跃的一天：$day';
  }

  @override
  String get insightsCategoriesTitle => '你常添加的类别';

  @override
  String get insightsDueSoonTitle => '该补货了';

  @override
  String get insightsDueNow => '现在';

  @override
  String insightsDueInDays(int days) {
    return '约 $days 天后';
  }

  @override
  String get insightsTopBoughtTitle => '本时段购买最多';

  @override
  String get insightsEngagementTitle => '你如何使用 Pora';

  @override
  String get insightsKpiListsOpened => '打开清单';

  @override
  String get insightsKpiListsCreated => '新建清单';

  @override
  String get insightsKpiRecipes => '导入食谱';

  @override
  String get insightsKpiAi => '发给 Pora 的消息';

  @override
  String get insightsKpiDeleted => '已删除';

  @override
  String get insightsAllTimeTitle => '累计';

  @override
  String get insightsKpiReminders => '设有提醒';

  @override
  String get insightsKpiUrgent => '紧急';

  @override
  String get insightsLocalNote => '此页面的使用统计在你的设备上计算';

  @override
  String get insightsNoUsageYet => '使用 Pora 后将显示统计';

  @override
  String get settingsDeleteAccount => '删除账户';

  @override
  String get deleteAccountTitle => '删除账户？';

  @override
  String get deleteAccountBody =>
      '你会立即在所有设备上退出登录。7 天后，你的个人资料、个人清单和使用数据将被永久删除。如需取消，请在这 7 天内重新登录。共享的家庭清单会保留在家庭中；如果你是家庭所有者，所有权将转给加入最早的成员。Google Play 订阅的自动续订将被关闭。';

  @override
  String get deleteAccountConfirmTitle => '确定要删除账户吗？';

  @override
  String get deleteAccountConfirmBody => '7 天后，账户和数据将无法恢复。';

  @override
  String get deleteAccountScheduled => '账户将在 7 天后删除。重新登录即可取消';

  @override
  String get deleteAccountFailed => '无法删除账号';

  @override
  String get chatReportAi => '举报';

  @override
  String get chatReportSent => '谢谢，我们会审核这条回答。';

  @override
  String get chatReportFailed => '无法发送举报';

  @override
  String get aiDisclaimer => 'Pora AI 可能会出错，请核实重要信息。';

  @override
  String get groupLeaveTitle => '退出清单？其他成员会保留它。';

  @override
  String get groupDeleteOwnerOnly => '只有所有者可以删除此清单';

  @override
  String get groupDeleteFailed => '无法删除清单';

  @override
  String get groupLeaveFailed => '无法退出清单';

  @override
  String get listNoProductsTitle => '还没有商品';

  @override
  String get listNoProductsSubtitle => '在下方输入要买的东西';

  @override
  String get unitPcs => '个';

  @override
  String get unitG => '克';

  @override
  String get unitKg => '千克';

  @override
  String get unitMl => '毫升';

  @override
  String get unitL => '升';

  @override
  String get unitPack => '包';

  @override
  String get sectionProduce => '蔬菜水果';

  @override
  String get sectionDairy => '乳制品';

  @override
  String get sectionMeat => '肉类和鱼类';

  @override
  String get sectionPantry => '粮油干货';

  @override
  String get sectionDrinks => '饮品';

  @override
  String get sectionBread => '面包';

  @override
  String get sectionMisc => '杂项';

  @override
  String get sectionOther => '其他';

  @override
  String get predictionBoughtRegularly => '经常购买';

  @override
  String get predictionBoughtToday => '今天买过';

  @override
  String get predictionBoughtYesterday => '昨天买过';

  @override
  String predictionBoughtDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days天前买过',
    );
    return '$_temp0';
  }

  @override
  String get homeTitle => '清单';

  @override
  String itemsLeft(int count) {
    return '还剩 $count 件';
  }

  @override
  String get allBought => '全部买好了';

  @override
  String get listEmpty => '空';

  @override
  String get haveInviteCode => '我有邀请码';

  @override
  String get sharedList => '共享清单';

  @override
  String get sharedListHint => '可以邀请其他人';

  @override
  String get quickAddHint => '牛奶 2 升，面包';

  @override
  String get quickAddFailed => '无法添加';

  @override
  String get changeFailed => '无法保存';

  @override
  String get more => '更多';

  @override
  String editItem(String name) {
    return '编辑：$name';
  }

  @override
  String get search => '搜索';

  @override
  String get addFromRecipe => '从食谱添加';

  @override
  String get deleteList => '删除清单';

  @override
  String get leaveList => '退出清单';

  @override
  String get shopMode => '去购物';

  @override
  String get shopTaken => '拿到了';

  @override
  String shopLater(String name) {
    return '稍后，先拿$name';
  }

  @override
  String shopUndo(String name) {
    return '撤回：$name';
  }

  @override
  String get shopBack => '返回清单';

  @override
  String get callFamily => '问问家人';

  @override
  String get callFamilySent => '已通知家人';

  @override
  String get callFamilyNobody => '家人都没有开启通知';

  @override
  String get callFamilyRecent => '家人已经知道了';

  @override
  String get callFamilyFailed => '无法通知家人';

  @override
  String shopAdded(String names) {
    return '新增：$names';
  }

  @override
  String get itemSetsAdd => '添加组合';

  @override
  String get itemSetsSave => '保存为组合';

  @override
  String get itemSetsTitle => '组合';

  @override
  String get itemSetsMine => '我的组合';

  @override
  String get itemSetsBuiltin => '现成组合';

  @override
  String get itemSetsPersonal => '个人';

  @override
  String get itemSetsAlready => '已在清单中';

  @override
  String itemSetsAddCount(int count) {
    return '添加 $count 项';
  }

  @override
  String itemSetsAdded(int count) {
    return '已添加：$count';
  }

  @override
  String get itemSetsName => '名称';

  @override
  String get itemSetsItems => '商品，用逗号分隔';

  @override
  String get itemSetsSaveAction => '保存';

  @override
  String get itemSetsEdit => '编辑';

  @override
  String get itemSetsDelete => '删除';

  @override
  String itemSetsDeleteConfirm(String name) {
    return '删除组合“$name”？';
  }

  @override
  String get itemSetsLimit => '组合已有 50 个：请删除不需要的';

  @override
  String get itemSetsSaved => '组合已保存';

  @override
  String get itemSetsEmpty => '还没有自己的组合';

  @override
  String get itemSetsLoadFailed => '无法加载组合';

  @override
  String get setBbqName => '烧烤';

  @override
  String get setBbqItems => '肉 1 公斤, 洋葱 500 克, 木炭 1 包, 番茄酱, 饼, 蔬菜';

  @override
  String get setBreakfastName => '一周早餐';

  @override
  String get setBreakfastItems => '鸡蛋 10 个, 牛奶 2 升, 面包, 奶酪, 酸奶, 水果';

  @override
  String get setCleaningName => '打扫';

  @override
  String get setCleaningItems => '洗洁精, 海绵 1 包, 垃圾袋 1 包, 厨房纸, 地板清洁剂';

  @override
  String get setBakingName => '烘焙';

  @override
  String get setBakingItems => '面粉 1 公斤, 糖 1 公斤, 鸡蛋 10 个, 黄油, 泡打粉';

  @override
  String get setTripName => '出行';

  @override
  String get setTripItems => '水 2 升, 三明治, 水果, 湿巾, 零食';

  @override
  String get joinListTitle => '邀请码';

  @override
  String get joinListHint => '邀请你的人可在清单菜单的“邀请”中找到。';

  @override
  String get joinListFailed => '邀请码无效';

  @override
  String get loadFailed => '无法加载清单';

  @override
  String get itemRemind => '提醒我';

  @override
  String get notifyAboutItem => '提醒其他人';

  @override
  String get homeWidgetEmpty => '暂无清单';

  @override
  String get premiumTitle => 'Pora Premium';

  @override
  String get premiumHeadline => '让购物更轻松';

  @override
  String get premiumActive => 'Premium 已开通';

  @override
  String get premiumSettingsSubtitle => 'AI Pora 与无限清单';

  @override
  String get premiumFeatureAi => 'AI Pora';

  @override
  String get premiumFeatureAiSub => '聊天与个性化建议';

  @override
  String get premiumFeatureLists => '无限清单';

  @override
  String premiumListsUsage(int used, int limit) {
    return '已使用 $used/$limit 个免费清单';
  }

  @override
  String get premiumFeatureRecipes => '食谱导入';

  @override
  String get premiumFeatureRecipesSub => '链接中的配料会加入清单，并由 AI 整理和翻译';

  @override
  String get premiumSubscribe => '订阅';

  @override
  String get premiumTryFree => '免费试用';

  @override
  String premiumTrial(String period) {
    return '免费试用：$period';
  }

  @override
  String premiumTerms(String price) {
    return '$price。订阅会自动续订，直到你在 Google Play 中取消。';
  }

  @override
  String premiumTermsTrial(String trial, String price) {
    return '免费试用：$trial，之后 $price。订阅会自动续订。在试用结束前于 Google Play 取消则不会扣费。';
  }

  @override
  String get premiumRestore => '恢复购买';

  @override
  String get premiumManage => '在 Google Play 中管理';

  @override
  String premiumRenewsOn(String date) {
    return '将于 $date 续订';
  }

  @override
  String premiumActiveUntil(String date) {
    return '有效期至 $date';
  }

  @override
  String get premiumPaymentProblem => '付款出现问题';

  @override
  String get premiumPaymentProblemSub => '请在 Google Play 更新付款方式以保留 Premium';

  @override
  String get premiumUnavailable => '此设备暂不支持订阅';

  @override
  String get premiumPlansFailed => '无法从 Google Play 加载价格';

  @override
  String get premiumNoticeActivated => 'Premium 已开通，谢谢！';

  @override
  String get premiumNoticePending => '付款处理中，完成后将开通 Premium';

  @override
  String get premiumNoticeDelayed => '暂时无法确认购买，连接恢复后将开通 Premium';

  @override
  String get premiumNoticeOtherAccount => '此订阅已关联其他 Pora 账户';

  @override
  String get premiumNoticeNothing => '未找到有效订阅';

  @override
  String get premiumNoticeFailed => '购买未成功，请重试';

  @override
  String get premiumFeatureWeekMenu => '一周菜单';

  @override
  String get premiumFeatureWeekMenuSub => 'AI 规划餐食并列出需要购买的食材';

  @override
  String get premiumFreeKept => '无需订阅也可使用家庭清单、购物模式和多设备同步。';

  @override
  String get premiumHowTitle => '订阅说明';

  @override
  String get premiumHowCancel => '随时取消';

  @override
  String get premiumHowCancelSub => '在 Google Play 中取消，Premium 可用至已付费周期结束';

  @override
  String get premiumHowAccount => '与 Pora 账户绑定';

  @override
  String get premiumHowAccountSub => '在新设备上登录，Premium 会自动开启';

  @override
  String get premiumHowPersonal => '个人或家庭 Premium';

  @override
  String get premiumHowPersonalSub => '家庭套餐也适用于你的家庭成员。无论哪种套餐，共享清单始终免费';

  @override
  String periodDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天',
    );
    return '$_temp0';
  }

  @override
  String periodMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个月',
      one: '月',
    );
    return '$_temp0';
  }

  @override
  String periodYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 年',
      one: '年',
    );
    return '$_temp0';
  }

  @override
  String get weekMenuTitle => '一周菜单';

  @override
  String get weekMenuCuisine => '菜系';

  @override
  String get weekMenuCuisineHint => '不限';

  @override
  String get weekMenuWishes => '偏好';

  @override
  String get weekMenuWishesHint => '例如：不要鱼，快手菜';

  @override
  String get weekMenuPeople => '份数';

  @override
  String get weekMenuGenerate => '生成菜单';

  @override
  String get weekMenuContinue => '继续';

  @override
  String get weekMenuFailed => '菜单尚未完成';

  @override
  String weekMenuPortion(String size) {
    return '每份 $size';
  }

  @override
  String get weekMenuToBuy => '需购买';

  @override
  String get weekMenuHave => '已购买或已在清单中';

  @override
  String weekMenuDishes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 道菜',
    );
    return '$_temp0';
  }

  @override
  String get mealBreakfast => '早餐';

  @override
  String get mealLunch => '午餐';

  @override
  String get mealDinner => '晚餐';

  @override
  String get listActionsApply => '应用';

  @override
  String listActionsCreate(String name) {
    return '新清单：$name';
  }

  @override
  String listActionsBought(String name) {
    return '已购买：$name';
  }

  @override
  String listActionsNotBought(String name) {
    return '重新购买：$name';
  }

  @override
  String listActionsDelete(String name) {
    return '删除：$name';
  }

  @override
  String get exitConfirmTitle => '退出 Pora？';

  @override
  String get exitConfirmAction => '退出';

  @override
  String get askBeforeExit => '退出前询问';

  @override
  String get settingsSounds => '声音';

  @override
  String get settingsHaptics => '振动';

  @override
  String get hintsNext => '下一步';

  @override
  String get hintsDone => '知道了';

  @override
  String get hintsSkip => '跳过';

  @override
  String hintsStep(int current, int total) {
    return '$current / $total';
  }

  @override
  String get hintHomeNewListTitle => '创建清单';

  @override
  String get hintHomeNewListBody => '可以为日常采购、家居用品或聚会分别建清单，每个清单都能与家人共享。';

  @override
  String get hintHomeListTitle => '你的清单';

  @override
  String get hintHomeListBody => '点按即可打开。图片显示还需要买的东西。通过三点菜单可以邀请家人或删除清单。';

  @override
  String get hintHomeBellTitle => '通知';

  @override
  String get hintHomeBellBody => '关于清单和家人的提醒与动态都会汇集在这里。';

  @override
  String get hintListAddTitle => '添加商品';

  @override
  String get hintListAddBody => '输入要买的东西并按回车。多个商品用逗号分隔：牛奶 2 升，面包。';

  @override
  String get hintListTileTitle => '标记已购买';

  @override
  String get hintListTileBody => '商品放进购物车后点按一下，再点一次可撤销。长按可编辑商品。';

  @override
  String get hintListShopTitle => '在商店里';

  @override
  String get hintListShopBody => '每次只显示一件商品和一个大按钮，单手就能勾选。';

  @override
  String get hintListMoreTitle => '更多操作';

  @override
  String get hintListMoreBody => '搜索清单、使用商品组合、邀请家人。';

  @override
  String get hintListRecipeTitle => '从食谱添加商品';

  @override
  String get hintListRecipeBody => '粘贴食谱链接，配料就会加入清单。属于 Premium 功能。';

  @override
  String get hintShopTakeTitle => '拿到商品了？';

  @override
  String get hintShopTakeBody => '点按“拿到了”，就会显示下一件。如果点错了，可用上方出现的按钮撤回。屏幕会一直保持常亮。';

  @override
  String get hintShopLaterTitle => '还没走到货架？';

  @override
  String get hintShopLaterBody => '先推迟这件商品：它会排到最后，屏幕显示下一件。';

  @override
  String get hintPoraSoonTitle => '快用完的商品';

  @override
  String get hintPoraSoonBody => 'Pora 会留意您购买商品的频率，并提醒该买什么。购买几次之后就会出现建议。';

  @override
  String get hintPoraInsightsTitle => '洞察';

  @override
  String get hintPoraInsightsBody => '查看您最常买什么、多久买一次。并非所有 Premium 套餐都包含。';

  @override
  String get hintPoraChatTitle => '助手';

  @override
  String get hintPoraChatBody =>
      '建议做什么菜，并把商品加入清单。它可能出错，重要内容请自行核对。属于 Premium 功能。';

  @override
  String get hintPoraMenuTitle => '一周菜单';

  @override
  String get hintPoraMenuBody =>
      'Pora 会安排七天的菜单，并把缺少的商品加入清单。并非所有 Premium 套餐都包含。';

  @override
  String get helpTitle => '帮助';

  @override
  String get helpReplayHints => '重新显示提示';

  @override
  String get helpReplayHintsSubtitle => '在清单、购物模式和 Pora 标签页中';

  @override
  String get helpReplayHintsDone => '再次打开这些页面时会显示提示';

  @override
  String get helpFaqTitle => '常见问题';

  @override
  String get helpFaqAddManyQ => '如何一次添加多件商品？';

  @override
  String get helpFaqAddManyA => '在一行里用逗号分隔输入，例如：牛奶 2 升，面包，鸡蛋 10。数量和单位会自动识别。';

  @override
  String get helpFaqBoughtQ => '如何把商品标记为已购买？';

  @override
  String get helpFaqBoughtA => '点按清单中的商品卡片，再点一次可撤销。要修改数量或其他信息，请长按卡片。';

  @override
  String get helpFaqShareQ => '如何与家人共享清单？';

  @override
  String get helpFaqShareA =>
      '打开清单，点按三点菜单并选择“邀请”，把邀请码或链接发给家人。要加入别人的清单，请在清单页面点按“我有邀请码”。';

  @override
  String get helpFaqShopModeQ => '什么是购物模式？';

  @override
  String get helpFaqShopModeA =>
      '专为逛店设计：屏幕上每次一件商品，配一个大按钮用来勾选。在清单内点按“去购物”按钮即可打开。';

  @override
  String get helpFaqPoraQ => 'Pora 标签页显示什么？';

  @override
  String get helpFaqPoraA => '根据你的购买频率，显示快要用完的商品。点一下就能把它们加入清单。';

  @override
  String get helpFaqRecipeQ => '如何从食谱添加商品？';

  @override
  String get helpFaqRecipeA =>
      '打开清单，点按“从食谱添加”，粘贴链接并点按“解析”。取消勾选家里已有的，再添加其余的。在 Android 上，可以从浏览器把链接分享给 Pora：打开导入时会自动填入。食谱导入属于 Premium 功能。';

  @override
  String get helpFaqPremiumQ => '哪些免费，哪些属于 Premium？';

  @override
  String get helpFaqPremiumA =>
      '免费：家庭清单、提醒、购物模式和多设备同步。Premium：无限清单、食谱导入和助手。一周菜单和洞察并非所有套餐都包含。';

  @override
  String get helpFaqBoughtGoneQ => '已购买的商品去哪了？';

  @override
  String get helpFaqBoughtGoneA =>
      '购买约一天后，它们会自动从清单中消失。设有重复提醒的商品会保留，并重新回到待买商品中。';

  @override
  String get helpFaqSetsQ => '如何快速添加相同的商品？';

  @override
  String get helpFaqSetsA => '把它们保存为组合：打开清单，点按三点菜单，选择“保存为组合”。之后用“添加组合”一次全部添加。';

  @override
  String get helpFaqOfflineQ => '没有网络能用 Pora 吗？';

  @override
  String get helpFaqOfflineA =>
      '打开过的清单在离线时仍可查看。您可以勾选、修改和删除商品：恢复联网后会自动发送更改。添加新商品需要联网。';

  @override
  String get helpFaqDeleteAccountQ => '如何删除账户？';

  @override
  String get helpFaqDeleteAccountA =>
      '打开“个人资料”标签页，点按底部的“删除账户”。数据会在 7 天后删除，在此之前登录即可取消。';

  @override
  String get authPasswordSignIn => '使用用户名和密码登录';

  @override
  String get passwordSignInTitle => '用户名和密码';

  @override
  String get passwordSignInSubtitle => '输入用户名和密码。';

  @override
  String get passwordSignInButton => '登录';

  @override
  String get passwordRegisterTitle => '新账号';

  @override
  String get passwordRegisterSubtitle => '设置用户名和密码，无需手机号或邮箱。';

  @override
  String get passwordRegisterButton => '注册';

  @override
  String get passwordToRegister => '没有账号？去注册';

  @override
  String get passwordToSignIn => '已有账号？去登录';

  @override
  String get passwordNoRecovery => '请保存好密码：忘记密码后无法找回此账号。';

  @override
  String get socialDivider => '或使用以下方式登录';

  @override
  String socialSignInWith(String provider) {
    return '通过 $provider 登录';
  }

  @override
  String get passwordForgot => '忘记密码？';

  @override
  String get passwordRecoverHint =>
      '请保存好密码。为便于日后找回账号，请随后绑定 Telegram：个人资料 - 用户名和密码。';

  @override
  String get socialTelegramSubtitle =>
      '在 Pora 机器人中点击“开始”。它会发送验证码：点击机器人中的按钮返回，或在此输入验证码。';

  @override
  String get socialWaitSubtitle => '请在浏览器中确认登录，之后会返回这里。';

  @override
  String socialOpenAgain(String provider) {
    return '再次打开 $provider';
  }

  @override
  String get socialRecoverTitle => '找回账号';

  @override
  String get socialRecoverButton => '保存并登录';

  @override
  String get socialLinkTitle => '绑定 Telegram';

  @override
  String get socialLinkButton => '绑定';

  @override
  String get socialContinue => '继续';

  @override
  String get socialCodeInvalid => '验证码错误或已过期。请检查或重新开始';

  @override
  String get socialTaken => '该账号已绑定其他 Pora 用户';

  @override
  String get socialNotLinked => '此 Telegram 未绑定 Pora 账号。请用其他方式登录或创建账号';

  @override
  String get socialUnavailable => '此登录方式暂不可用';

  @override
  String get socialCancelled => '登录已取消';

  @override
  String get telegramRecovery => '通过 Telegram 找回账号';

  @override
  String get telegramLinkHint => '绑定 Telegram，以便重置忘记的密码';

  @override
  String get telegramLinkedHint => '点击可更换账号';

  @override
  String get telegramLinkedBadge => '已绑定';

  @override
  String get telegramLinked => 'Telegram 已绑定';

  @override
  String get passwordLoginLabel => '用户名';

  @override
  String get passwordLabel => '密码';

  @override
  String get passwordNewLabel => '新密码';

  @override
  String get passwordCurrentLabel => '当前密码';

  @override
  String get passwordShow => '显示密码';

  @override
  String get passwordHide => '隐藏密码';

  @override
  String get passwordLoginInvalid => '3 到 32 个字符：拉丁字母、数字、点、连字符、下划线';

  @override
  String get passwordTooShort => '至少 8 个字符';

  @override
  String get passwordTooLong => '密码过长';

  @override
  String get passwordSameAsLogin => '密码不能与用户名相同';

  @override
  String get passwordRequired => '请输入密码';

  @override
  String get passwordWrong => '用户名或密码错误';

  @override
  String get passwordCurrentWrong => '当前密码错误';

  @override
  String get passwordLoginTaken => '该用户名已被占用';

  @override
  String get signInFailed => '无法登录';

  @override
  String get passwordSettingsSubtitle => '无需验证码登录';

  @override
  String get passwordSaved => '密码已保存';

  @override
  String get quickSignInTitle => '快捷登录';

  @override
  String quickSignInMethod(String method) {
    String _temp0 = intl.Intl.selectLogic(method, {
      'faceId': '面容 ID',
      'touchId': '触控 ID',
      'screenLock': '屏幕锁定',
      'other': '指纹或面部',
    });
    return '$_temp0';
  }

  @override
  String quickSignInButton(String method) {
    String _temp0 = intl.Intl.selectLogic(method, {
      'faceId': '使用面容 ID 登录',
      'touchId': '使用触控 ID 登录',
      'screenLock': '使用屏幕锁定登录',
      'other': '使用指纹或面部登录',
    });
    return '$_temp0';
  }

  @override
  String get quickSignInReason => '请验证身份以登录 Pora';

  @override
  String get quickSignInExpired => '已保存的登录已过期，请用常规方式登录';

  @override
  String get quickSignInLocked => '尝试次数过多，请先用密码解锁屏幕再重试';

  @override
  String get quickSignInUnavailable => '无法在此设备上验证身份';

  @override
  String get logoutTitle => '要退出登录吗？';

  @override
  String get logoutKeepBody => '快捷登录已开启：无需密码或验证码即可重新登录。如果其他人将使用此设备，请忘记此账号。';

  @override
  String get logoutKeep => '退出';

  @override
  String get logoutForget => '退出并忘记账号';

  @override
  String premiumActivePlan(String plan) {
    return 'Premium 已开通：$plan';
  }

  @override
  String premiumAiLeft(int percent) {
    return 'AI 剩余额度：$percent%';
  }

  @override
  String get premiumAiLeftSub => '下月 1 日恢复';

  @override
  String premiumPlanAi(int count) {
    return '每月约 $count 次 AI 请求';
  }

  @override
  String get insightsEntrySubtitle => '您最常买什么、多久买一次';

  @override
  String searchAddItem(String name) {
    return '添加“$name”';
  }

  @override
  String get renameList => '重命名清单';

  @override
  String get premiumHowCancelSubNeutral => '在你订阅的地方取消，Premium 可用至已付费周期结束';

  @override
  String get premiumPaymentProblemSubNeutral => '请在你订阅的地方更新付款方式以保留 Premium';

  @override
  String get deleteAccountBodyNeutral =>
      '你会立即在所有设备上退出登录。7 天后，你的个人资料、个人清单和使用数据将被永久删除。如需取消，请在这 7 天内重新登录。共享的家庭清单会保留在家庭中；如果你是家庭所有者，所有权将转给加入最早的成员。订阅的自动续订将被关闭。';

  @override
  String premiumPlanFamily(int count) {
    return '家庭 Premium：最多 $count 人，共享 AI 额度';
  }

  @override
  String get premiumShared => '此订阅由你的家庭成员支付';

  @override
  String get premiumChangePlan => '更换套餐';

  @override
  String get premiumChangePlanHint => '新套餐立即生效，Google Play 会折算已付费的剩余时间';

  @override
  String premiumNotInPlan(String feature) {
    return '你的套餐不包含“$feature”';
  }

  @override
  String premiumOnlyInPlans(String plans) {
    return '仅限套餐：$plans';
  }

  @override
  String get premiumNoticeOtherGoogle => '此订阅属于另一个 Google 账号，只能使用该账号更换套餐';

  @override
  String get premiumPopular => '最受欢迎';

  @override
  String get legalTerms => '服务条款';

  @override
  String get legalRights => '版权';

  @override
  String errorLine(String title, String hint) {
    return '$title。$hint';
  }

  @override
  String get errorNetwork => '没有网络连接';

  @override
  String get errorNetworkHint => '请检查网络后重试';

  @override
  String get errorTimeout => '服务器响应超时';

  @override
  String get errorTimeoutHint => '请一分钟后重试';

  @override
  String get errorServer => 'Pora 暂时不可用';

  @override
  String get errorServerHint => '请过几分钟再试';

  @override
  String get errorUnknown => '出了点问题';

  @override
  String get errorUnknownHint => '请重试。如果仍然不行，请联系客服';

  @override
  String get errorSession => '需要重新登录';

  @override
  String get errorSessionHint => '请退出账号后重新登录';

  @override
  String get errorForbidden => '没有权限';

  @override
  String get errorForbiddenHint => '请向清单所有者申请权限';

  @override
  String get errorNotFound => '内容已不存在';

  @override
  String get errorNotFoundHint => '可能已被其他成员删除';

  @override
  String get errorConflict => '数据已发生变化';

  @override
  String get errorConflictHint => '请刷新页面后重试';

  @override
  String get errorInvalid => '填写的内容有误';

  @override
  String get errorInvalidHint => '请检查后重试';

  @override
  String get errorFile => '文件太大';

  @override
  String get errorFileHint => '请选择更小的文件';

  @override
  String get errorRate => '尝试次数过多';

  @override
  String get errorRateHint => '请稍等片刻再试';

  @override
  String get errorStorage => '无法在设备上保存';

  @override
  String get errorStorageHint => '请检查可用空间并重启应用';

  @override
  String get errorNotSaved => '内容尚未下载';

  @override
  String get errorNotSavedHint => '连接网络后即可查看';

  @override
  String get errorListLimit => '无法再创建清单';

  @override
  String get errorListLimitHint => '请删除不需要的清单或选择 Premium 方案';

  @override
  String get errorAiLimit => '今天的 AI Pora 次数已用完';

  @override
  String get errorAiLimitHint => '明天可以继续使用';

  @override
  String get errorAiBudget => '本月的 AI Pora 额度已用完';

  @override
  String get errorAiBudgetHint => '将于下月一日更新';

  @override
  String get errorAiDown => 'AI Pora 暂时没有响应';

  @override
  String get errorAiKey => 'AI 服务未接受您的密钥';

  @override
  String get errorAiKeyHint => '请在 AI 设置中检查密钥和余额';

  @override
  String get errorPremium => '此功能需要 Premium';

  @override
  String get errorPremiumHint => '选择方案即可继续';

  @override
  String get errorPlan => '您的方案不包含此功能';

  @override
  String get errorPlanHint => '更换方案即可继续';

  @override
  String get errorSeePlans => '查看方案';

  @override
  String get errorPurchase => 'Google Play 未确认此次购买';

  @override
  String get errorPurchaseHint => '请稍后恢复购买';

  @override
  String get errorPurchaseTaken => '此订阅属于其他 Pora 账号';

  @override
  String get errorPurchaseTakenHint => '请登录购买时使用的账号';

  @override
  String get errorBilling => '支付暂时不可用';

  @override
  String get errorRecipeLink => '这不像是有效链接';

  @override
  String get errorRecipeLinkHint => '请复制食谱页面的完整地址';

  @override
  String get errorRecipePage => '无法打开食谱页面';

  @override
  String get errorRecipePageHint => '请检查链接或换一个';

  @override
  String get errorRecipeEmpty => '未在此页面找到食材';

  @override
  String get errorRecipeEmptyHint => '请粘贴包含完整食谱的页面链接';

  @override
  String get errorRecipeVideo => '无法读取视频中的食谱';

  @override
  String get errorRecipeVideoHint => '请选择简介中列有食材的视频';

  @override
  String get errorCodeWrong => '验证码不正确';

  @override
  String get errorCodeWrongHint => '请检查或重新获取';

  @override
  String get errorCodeExpired => '验证码已过期';

  @override
  String get errorCodeExpiredHint => '请重新获取验证码';

  @override
  String get errorPhone => '电话号码有误';

  @override
  String get errorRecipePartly => '部分商品未能添加';

  @override
  String get errorRecipePartlyHint => '请检查清单并补充缺少的商品';

  @override
  String get chatApplyRetryHint => '请再次点击按钮完成';

  @override
  String get errorChatApply => '部分更改未生效';

  @override
  String get errorNotify => '无法发送通知';

  @override
  String get errorNotifications => '无法加载通知';

  @override
  String get errorInviteCode => '无法创建邀请';

  @override
  String get errorInviteCodeHint => '请检查邀请码，或索取新的邀请码';

  @override
  String get errorCodeSend => '无法发送验证码';

  @override
  String get errorCodeSent => '验证码已重新发送';

  @override
  String get friendsTitle => '好友';

  @override
  String get friendsLoadFailed => '无法加载好友';

  @override
  String get friendsEmptyTitle => '添加第一位好友';

  @override
  String get friendsEmptyHint => '无需链接或代码即可邀请好友加入清单，还能看到他们多久采购一次。';

  @override
  String get friendsIncomingTitle => '好友申请';

  @override
  String get friendsInvitationsTitle => '清单邀请';

  @override
  String friendsInvitedBy(String name) {
    return '$name 邀请你';
  }

  @override
  String get friendsAccept => '接受';

  @override
  String get friendsDecline => '拒绝';

  @override
  String friendsWeek(int added, int bought) {
    return '近 7 天添加 $added 件，购买 $bought 件';
  }

  @override
  String get friendsWeekNone => '近 7 天没有动态';

  @override
  String get friendsSuggestionsTitle => '清单中的成员';

  @override
  String get friendsAdd => '添加';

  @override
  String get friendsAddAsFriend => '加为好友';

  @override
  String get friendsWaitingTitle => '等待回复';

  @override
  String get friendsCancelRequest => '撤回';

  @override
  String get friendsMyCode => '你的好友码';

  @override
  String get friendsMyCodeHint => '发送给好友，只需输入一次，之后不再需要代码。';

  @override
  String get friendsShareCode => '分享好友码';

  @override
  String friendsShareText(String code) {
    return '在 Pora 中加我为好友：打开“好友”，输入 $code';
  }

  @override
  String get friendsAddTitle => '通过好友码添加';

  @override
  String get friendsCodePlaceholder => '好友码';

  @override
  String get friendsCodeWrong => '没有这个好友码';

  @override
  String get friendsRequestSent => '申请已发送';

  @override
  String get friendsNowFriends => '你们已成为好友';

  @override
  String get friendsRequestExists => '已发送过申请或已是好友';

  @override
  String get friendsOwnCode => '这是你自己的好友码';

  @override
  String get friendsOwnCodeHint => '请输入好友的代码';

  @override
  String get friendsShareActivity => '向好友显示我的动态';

  @override
  String get friendsShareActivityHint =>
      '好友能看到你添加和购买的数量。商品名称仅共享清单成员可见，他们始终能看到该清单中的动态。';

  @override
  String get friendsNoName => '未命名';

  @override
  String get friendsInvite => '邀请加入清单';

  @override
  String get friendsInviteTitle => '邀请好友';

  @override
  String get friendsInviteSent => '邀请已发送';

  @override
  String get friendsInviteExists => '已邀请或已在清单中';

  @override
  String get friendsAlreadyInList => '已在清单中';

  @override
  String get friendsNoSharedLists => '还没有共享清单';

  @override
  String get friendsRemove => '删除好友';

  @override
  String get friendsRemoveTitle => '删除好友？共享清单会保留。';

  @override
  String get friendActivitySharedOnly => '仅统计你们的共享清单';

  @override
  String get friendActivityRecent => '共享清单最新动态';

  @override
  String get friendActivityRecentEmpty => '共享清单中暂无动态';

  @override
  String friendActivityAdded(String list) {
    return '已添加，$list';
  }

  @override
  String friendActivityBought(String list) {
    return '已购买，$list';
  }

  @override
  String get friendActivityFailed => '无法加载动态';

  @override
  String get friendActivityClosed => '动态不可见';

  @override
  String get friendActivityClosedHint => '仅好友和共享清单成员可见';
}
