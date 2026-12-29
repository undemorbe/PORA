// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get language => 'Language';

  @override
  String sendAgainAfter(int seconds) {
    return 'Send again in $seconds s';
  }

  @override
  String get authPrivatePolicy =>
      'By continuing, you agree to the\nTerms and Privacy Policy';

  @override
  String get authTitle => 'Sign in';

  @override
  String get authSubtitle =>
      'Enter your phone or email and we\'ll send a code.';

  @override
  String get authJoinButton => 'Get a code';

  @override
  String get userCreateProfileNameRequired => 'How about telling us your name?';

  @override
  String get authEmailSubtitle => 'Enter your email and we\'ll send a code.';

  @override
  String get authErrorInvalidEmail => 'Invalid email address';

  @override
  String get authErrorInvalidPhone => 'Invalid phone / email!';

  @override
  String authPhoneSendOtp(String isPhone) {
    String _temp0 = intl.Intl.selectLogic(isPhone, {
      'true': 'to Telegram',
      'false': 'by email',
      'other': 'to that address',
    });
    return 'We\'ll send the code $_temp0';
  }

  @override
  String get otpTitle => 'Enter the code';

  @override
  String get otpEnterCodeSentTo => 'Sent to';

  @override
  String get otpResend => 'Send again';

  @override
  String get otpVerifyButton => 'Sign in';

  @override
  String get otpValidationLength => 'Enter the 6-digit code';

  @override
  String get otpValidationDigits => 'The code contains digits only';

  @override
  String get authSwitchToEmail => 'Sign in with email';

  @override
  String get listUrgent => 'Urgent';

  @override
  String get listAdd => 'Add';

  @override
  String get predictionsAddToList => 'Add to list';

  @override
  String get predictionsDismiss => 'No thanks';

  @override
  String get itemDetailMarkBought => 'Mark as bought';

  @override
  String get itemDetailDelete => 'Remove from list';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsPrivacy => 'Privacy and data';

  @override
  String get settingsAboutPora => 'About Pora';

  @override
  String get settingsLogout => 'Sign out';

  @override
  String get settingsInvitePill => 'Invite';

  @override
  String get householdInviteTitle => 'Invite to the list';

  @override
  String get householdInviteDescription =>
      'Send the link. Anyone who opens it can add and tick off items.';

  @override
  String get householdShareLink => 'Share link';

  @override
  String get householdCopyCode => 'Copied to clipboard!';

  @override
  String get householdInviteCodeLabel => 'Invite code';

  @override
  String get householdCopyPill => 'Copy';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsReadAll => 'Read all';

  @override
  String get userCreateProfileTitle => 'What\'s your name?';

  @override
  String get userCreateProfileSubtitle =>
      'People you share lists with will see it.';

  @override
  String get userCreateProfileNameHint => 'Your name';

  @override
  String get userCreateProfileSkip => 'Skip';

  @override
  String get userCreateProfileNext => 'Done';

  @override
  String get searchHint => 'Product or recipe…';

  @override
  String get searchNothingFound => 'Nothing found';

  @override
  String get insightsTitle => 'Insights';

  @override
  String get recipeImportTitle => 'Recipe from a link';

  @override
  String get recipeIngredients => 'Ingredients';

  @override
  String recipeAddToListCta(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    return 'Add to list: $countString';
  }

  @override
  String get recipeParseButton => 'Parse';

  @override
  String get navList => 'Lists';

  @override
  String get navPora => 'Pora';

  @override
  String get navProfile => 'Profile';

  @override
  String peopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people',
      one: '$count person',
    );
    return '$_temp0';
  }

  @override
  String productsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products',
      one: '$count product',
    );
    return '$_temp0';
  }

  @override
  String listsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lists',
      one: '$count list',
    );
    return '$_temp0';
  }

  @override
  String get update => 'Refresh';

  @override
  String get connectionSuccess => 'Joined';

  @override
  String get familiesNoUrgent => 'Nothing urgent';

  @override
  String get errorDuringLoading => 'Couldn’t load the data';

  @override
  String get familiesCreate => 'Create';

  @override
  String get familiesConnect => 'Join';

  @override
  String get newList => 'New list';

  @override
  String get listNamePlaceholder => 'List name';

  @override
  String get cancel => 'Cancel';

  @override
  String get personal => 'Personal';

  @override
  String get notify => 'Notify';

  @override
  String get notifyEveryone => 'Everyone';

  @override
  String get notifyRecipients => 'To';

  @override
  String get notifyAddCustom => 'Add name';

  @override
  String get notifyMessageLabel => 'Message';

  @override
  String notifyHint(String itemName) {
    return 'Grab $itemName urgently';
  }

  @override
  String get notifySend => 'Send';

  @override
  String get notifySent => 'Notification sent';

  @override
  String get advancedSettings => 'Pora assistant';

  @override
  String get appearance => 'Theme';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';

  @override
  String get granted => 'Granted';

  @override
  String get denied => 'Denied';

  @override
  String get requestPermission => 'Allow';

  @override
  String get askBeforeDelete => 'Ask before deleting';

  @override
  String get about => 'About';

  @override
  String get version => 'Version';

  @override
  String get deleteItemTitle => 'Delete item?';

  @override
  String get deleteItemBody => 'This cannot be undone.';

  @override
  String get dontAskAgain => 'Don\'t ask again';

  @override
  String get delete => 'Delete';

  @override
  String get returnToList => 'Return to list';

  @override
  String get nooneToNotify => 'No one to notify';

  @override
  String get notFound => 'Not found';

  @override
  String get recipeEmptyHint =>
      'Paste a recipe link and tap “Parse”. Then untick what you already have at home.';

  @override
  String get done => 'Done';

  @override
  String get pushToken => 'Push token';

  @override
  String get resync => 'Sync';

  @override
  String get membersScreenTitle => 'Members';

  @override
  String get owner => 'Owner';

  @override
  String get member => 'Member';

  @override
  String get productName => 'Name';

  @override
  String get section => 'Section';

  @override
  String get unit => 'Unit';

  @override
  String get priorityHigh => 'High';

  @override
  String get priorityMed => 'Medium';

  @override
  String get priorityLow => 'Low';

  @override
  String get urgent => 'Urgent';

  @override
  String get remindEvery => 'Remind every';

  @override
  String get days => 'd';

  @override
  String get customValue => 'Custom…';

  @override
  String get save => 'Save';

  @override
  String addedByName(String name) {
    return 'Added by: $name';
  }

  @override
  String get splashLoadingSlow => 'Almost there…';

  @override
  String get groupDeletionTitle =>
      'Delete this list? It disappears for everyone.';

  @override
  String get retry => 'Retry';

  @override
  String get supportMessage => 'Feedback & support';

  @override
  String get supportMessageBottomSheetTopDescription =>
      'Your message will be sent to the support team. Please provide as much detail as possible.';

  @override
  String get supportMessageBottomSheetSendButton => 'Send';

  @override
  String get supportMessageBottomSheetUnderButtonText =>
      'We will answer as soon as possible, and mail to your gmail or inapp!';

  @override
  String get predictionsNothingSoon =>
      'Nothing to restock. When it is time to buy a product again, it will show up here.';

  @override
  String get predictionsSectionSoon => 'Running out soon';

  @override
  String get refresh => 'Refresh';

  @override
  String get fallbackTip1 =>
      'Store herbs like a bouquet: in a glass of water covered with a bag — lasts 2 weeks.';

  @override
  String get fallbackTip2 =>
      'Add salt to dough at the end — it slows down yeast.';

  @override
  String get fallbackTip3 =>
      'To stop onions stinging, chill them for 15 minutes in the freezer before cutting.';

  @override
  String get fallbackTip4 =>
      'Oversalted soup? A raw potato for 10 minutes soaks up the extra salt.';

  @override
  String get fallbackTip5 =>
      'Check egg freshness in water: sinks — fresh, floats — discard.';

  @override
  String get fallbackTip6 =>
      'Reheat pizza in a covered skillet — the crust crisps back up.';

  @override
  String get fallbackTip7 =>
      'Frozen meat slices thinner — 20 minutes in the freezer before cutting.';

  @override
  String get fallbackTip8 =>
      'Roll a lemon on the counter before cutting — you\'ll get more juice.';

  @override
  String get fallbackTip9 =>
      'A pinch of sugar in tomato sauce cuts the acidity.';

  @override
  String get fallbackTip10 =>
      'Bread keeps a month in the freezer; toasting it goes straight from frozen.';

  @override
  String get aiTipOfDayLabel => 'Tip of the day';

  @override
  String get aiTipOfDayTopic => 'today';

  @override
  String get aiCtaTitle => 'Ask the assistant';

  @override
  String get chatSample1 => 'What can I cook with chicken and rice?';

  @override
  String get chatSample2 => 'What can substitute sour cream in dough?';

  @override
  String get chatSample3 => 'How do I store herbs so they don\'t wilt?';

  @override
  String get chatSample4 => 'Quick 20-minute dinner recipe';

  @override
  String get chatSample5 => 'How can I use up vegetables before they spoil?';

  @override
  String get chatSample6 => 'Make a shopping list for 3 easy breakfasts';

  @override
  String get chatSample7 => 'What should I cook for two with a small budget?';

  @override
  String get chatSample8 => 'How long can I keep cooked rice in the fridge?';

  @override
  String get chatSample9 => 'Give me a high-protein vegetarian dinner';

  @override
  String get chatSample10 => 'What can replace butter in this recipe?';

  @override
  String get chatSample11 => 'Plan three dinners from what I already have';

  @override
  String get chatSample12 => 'What can I cook with leftovers in 15 minutes?';

  @override
  String get chatSample13 => 'Suggest an allergy-safe recipe from my list';

  @override
  String get chatSample14 => 'How can I make this meal cheaper?';

  @override
  String get chatTyping => 'PORA is typing…';

  @override
  String get chatInputHint => 'Ask anything…';

  @override
  String get tipTopicHerbs => 'herbs';

  @override
  String get tipTopicBaking => 'baking';

  @override
  String get tipTopicSoups => 'soups';

  @override
  String get tipTopicMeat => 'meat';

  @override
  String get tipTopicFish => 'fish';

  @override
  String get tipTopicVegetables => 'vegetables';

  @override
  String get tipTopicStorage => 'food storage';

  @override
  String get tipTopicKitchenHacks => 'kitchen hacks';

  @override
  String get tipTopicSpices => 'spices';

  @override
  String get tipTopicDough => 'dough';

  @override
  String get tipTopicBreakfast => 'breakfasts';

  @override
  String get tipTopicDinner => 'dinners';

  @override
  String get tipTopicsSectionTitle => 'Tip topics';

  @override
  String get tipTopicsSectionDescription =>
      'Pick which topics the tip is drawn from';

  @override
  String get tipTopicsAddCustom => 'Add your own topic';

  @override
  String get tipTopicsCustomLabel => 'Custom';

  @override
  String get tipTopicsPredefinedLabel => 'Predefined';

  @override
  String get tipTopicsEmpty => 'No topics selected — tip will be generic';

  @override
  String get insightsChampionKicker => 'You buy this most';

  @override
  String insightsChampionSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'bought $count times',
      one: 'bought once',
    );
    return '$_temp0';
  }

  @override
  String insightsStreakDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days in a row',
      one: '$days day in a row',
    );
    return '$_temp0';
  }

  @override
  String get insightsStreakSubtitle => 'you\'re on it — keep going';

  @override
  String insightsFreqEvery(int days) {
    return '~every ${days}d';
  }

  @override
  String get insightsPopular => 'You buy often';

  @override
  String get insightsStatsProducts => 'products';

  @override
  String get insightsEmpty => 'No data yet — start adding products';

  @override
  String get notificationsClearAll => 'Clear all';

  @override
  String get notificationsDelete => 'Delete';

  @override
  String get notificationsGroupToday => 'Today';

  @override
  String get notificationsGroupYesterday => 'Yesterday';

  @override
  String get notificationsEmptyTitle => 'All quiet';

  @override
  String get notificationsEmptyBody => 'New notifications will appear here';

  @override
  String get offlineWriteBlocked => 'No internet — change won\'t be saved';

  @override
  String get offlineSavedQueued =>
      'Saved. We\'ll send it when you\'re back online';

  @override
  String offlineSyncDropped(int count) {
    return 'Couldn\'t sync changes: $count';
  }

  @override
  String get offlineReadBanner => 'Offline. Showing the last saved list.';

  @override
  String get chatImportRecipeCta => 'Import recipe';

  @override
  String get listsEmptyTitle => 'You don\'t have any lists yet';

  @override
  String get aiConfigRow => 'Custom Pora-AI model';

  @override
  String get aiConfigRowSubtitle => 'Use your own OpenRouter key and models';

  @override
  String get aiConfigTitle => 'Pora-AI model';

  @override
  String get aiConfigIntro =>
      'Connect your own OpenRouter API key and pick the models that power Pora-AI. Leave a field empty to use the app default.';

  @override
  String get aiConfigApiKeyLabel => 'OpenRouter API key';

  @override
  String get aiConfigApiKeyHint => 'sk-or-...';

  @override
  String get aiConfigModelsSection => 'Models';

  @override
  String get aiConfigPoraModelLabel => 'PORA-AI model';

  @override
  String get aiConfigPoraModelHint => 'e.g. openai/gpt-4o-mini';

  @override
  String get aiConfigTipsModelLabel => 'Tips model';

  @override
  String get aiConfigTipsModelHint => 'Empty — same as app default';

  @override
  String get aiConfigNeedKeyNote =>
      'Enter your API key to choose custom models';

  @override
  String get aiConfigReset => 'Reset to default';

  @override
  String get aiConfigSaved => 'Pora-AI settings saved';

  @override
  String get aiConfigResetDone => 'Restored default Pora-AI settings';

  @override
  String get aiConfigInfoTitle => 'How to connect your model';

  @override
  String get aiConfigInfoBody =>
      '1. Create a free account at openrouter.ai.\n2. Open Keys and create a new API key, then paste it here.\n3. Browse openrouter.ai/models and copy a model id (for example openai/gpt-4o-mini or anthropic/claude-3.5-sonnet).\n4. Paste the id into the PORA-AI field. The Tips field is optional — leave it empty to reuse the app default model with your key.\n\nYour key is stored only on this device and is used solely for your Pora-AI requests.';

  @override
  String get aiConfigInfoClose => 'Got it';

  @override
  String get supportEmptyError => 'Please write a message first';

  @override
  String get supportSent => 'Message sent — we\'ll get back to you soon';

  @override
  String get supportFailed => 'Couldn’t send the message';

  @override
  String get feedbackKindProblem => 'Problem';

  @override
  String get feedbackKindIdea => 'Idea';

  @override
  String get feedbackKindOther => 'Other';

  @override
  String get feedbackHintProblem =>
      'Describe what went wrong and the steps to reproduce it...';

  @override
  String get feedbackHintIdea =>
      'Describe the feature you would like to see...';

  @override
  String get supportSheetHint => 'Describe your issue or feedback...';

  @override
  String get shortcutAddItem => 'Add item';

  @override
  String importantReminderTitle(String product) {
    return 'Buy $product';
  }

  @override
  String importantReminderFrom(String user) {
    return 'from $user';
  }

  @override
  String get importantReminderBody => 'Mark as bought when done';

  @override
  String get importantReminderMarkBought => 'Bought';

  @override
  String get liveActivityTestRow => 'Test Live Activity';

  @override
  String get liveActivityTestSample => 'Milk';

  @override
  String get listPickerTitle => 'Add to which list?';

  @override
  String get listPickerEmpty => 'No lists yet — create one first';

  @override
  String get predictionsAdded => 'Added to list';

  @override
  String get tripNext => 'Next';

  @override
  String get tripChannel => 'Shopping trip';

  @override
  String get shortcutOpenLists => 'Open lists';

  @override
  String get shortcutOpenPora => 'Ask Pora-AI';

  @override
  String insightsPeriodDays(int days) {
    return '${days}d';
  }

  @override
  String insightsStreakBest(int days) {
    return 'Best streak: $days';
  }

  @override
  String get insightsStreakStart => 'Open Pora every day to build a streak';

  @override
  String get insightsKpiAdded => 'added';

  @override
  String get insightsKpiBought => 'bought';

  @override
  String get insightsKpiCompletion => 'of added got bought';

  @override
  String get insightsKpiActiveDays => 'active days';

  @override
  String get insightsKpiMinutes => 'minutes in app';

  @override
  String get insightsKpiSessions => 'sessions';

  @override
  String insightsAvgSession(String minutes) {
    return '≈$minutes min per session';
  }

  @override
  String get insightsActivityTitle => 'Added and bought';

  @override
  String get insightsActivityEmpty => 'No activity in this period yet';

  @override
  String get insightsHeatmapTitle => 'Activity · last 4 weeks';

  @override
  String get insightsLess => 'less';

  @override
  String get insightsMore => 'more';

  @override
  String get insightsRhythmTitle => 'Your rhythm';

  @override
  String get insightsPartMorning => 'Morning';

  @override
  String get insightsPartAfternoon => 'Afternoon';

  @override
  String get insightsPartEvening => 'Evening';

  @override
  String get insightsPartNight => 'Night';

  @override
  String get insightsPeakMorning => 'You\'re most active in the morning';

  @override
  String get insightsPeakAfternoon => 'You\'re most active in the afternoon';

  @override
  String get insightsPeakEvening => 'You\'re most active in the evening';

  @override
  String get insightsPeakNight => 'You\'re most active at night';

  @override
  String insightsPeakWeekday(String day) {
    return 'Busiest day — $day';
  }

  @override
  String get insightsCategoriesTitle => 'What you add';

  @override
  String get insightsDueSoonTitle => 'Time to restock';

  @override
  String get insightsDueNow => 'now';

  @override
  String insightsDueInDays(int days) {
    return 'in ~${days}d';
  }

  @override
  String get insightsTopBoughtTitle => 'Bought most this period';

  @override
  String get insightsEngagementTitle => 'How you use Pora';

  @override
  String get insightsKpiListsOpened => 'lists opened';

  @override
  String get insightsKpiListsCreated => 'lists created';

  @override
  String get insightsKpiRecipes => 'recipes imported';

  @override
  String get insightsKpiAi => 'messages to Pora';

  @override
  String get insightsKpiDeleted => 'items deleted';

  @override
  String get insightsAllTimeTitle => 'All time';

  @override
  String get insightsKpiReminders => 'with reminders';

  @override
  String get insightsKpiUrgent => 'urgent';

  @override
  String get insightsLocalNote =>
      'Usage stats on this screen are calculated on your device';

  @override
  String get insightsNoUsageYet => 'Stats will appear as you use Pora';

  @override
  String get settingsDeleteAccount => 'Delete account';

  @override
  String get deleteAccountTitle => 'Delete account?';

  @override
  String get deleteAccountBody =>
      'You’ll be signed out on all devices right away, and after 7 days your profile, personal lists and usage data will be permanently deleted. To cancel, sign in within those 7 days. Shared family lists stay with the family; if you own a family, it passes to its longest-standing member. Google Play subscription renewal will be turned off.';

  @override
  String get deleteAccountConfirmTitle => 'Really delete your account?';

  @override
  String get deleteAccountConfirmBody =>
      'After 7 days the account and its data can’t be restored.';

  @override
  String get deleteAccountScheduled =>
      'Your account will be deleted in 7 days. Sign in again to cancel';

  @override
  String get deleteAccountFailed => 'Couldn’t delete the account';

  @override
  String get chatReportAi => 'Report';

  @override
  String get chatReportSent => 'Thanks — we\'ll review this answer.';

  @override
  String get chatReportFailed => 'Couldn’t send the report';

  @override
  String get aiDisclaimer =>
      'Pora AI can make mistakes. Check important information.';

  @override
  String get groupLeaveTitle => 'Leave this list? Others keep it.';

  @override
  String get groupDeleteOwnerOnly => 'Only the owner can delete this list';

  @override
  String get groupDeleteFailed => 'Couldn’t delete the list';

  @override
  String get groupLeaveFailed => 'Couldn’t leave the list';

  @override
  String get listNoProductsTitle => 'No products yet';

  @override
  String get listNoProductsSubtitle => 'Type what to buy below';

  @override
  String get unitPcs => 'pcs';

  @override
  String get unitG => 'g';

  @override
  String get unitKg => 'kg';

  @override
  String get unitMl => 'ml';

  @override
  String get unitL => 'l';

  @override
  String get unitPack => 'pack';

  @override
  String get sectionProduce => 'Fruit & vegetables';

  @override
  String get sectionDairy => 'Dairy';

  @override
  String get sectionMeat => 'Meat & fish';

  @override
  String get sectionPantry => 'Pantry';

  @override
  String get sectionDrinks => 'Drinks';

  @override
  String get sectionBread => 'Bread';

  @override
  String get sectionMisc => 'Miscellaneous';

  @override
  String get sectionOther => 'Other';

  @override
  String get predictionBoughtRegularly => 'Bought regularly';

  @override
  String get predictionBoughtToday => 'bought today';

  @override
  String get predictionBoughtYesterday => 'bought yesterday';

  @override
  String predictionBoughtDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'bought $days days ago',
      one: 'bought $days day ago',
    );
    return '$_temp0';
  }

  @override
  String get homeTitle => 'Lists';

  @override
  String itemsLeft(int count) {
    return '$count left';
  }

  @override
  String get allBought => 'All bought';

  @override
  String get listEmpty => 'Empty';

  @override
  String get haveInviteCode => 'I have an invite code';

  @override
  String get sharedList => 'Shared list';

  @override
  String get sharedListHint => 'You can invite other people';

  @override
  String get quickAddHint => 'Milk 2 l, bread';

  @override
  String get quickAddFailed => 'Couldn’t add it';

  @override
  String get changeFailed => 'Couldn’t save';

  @override
  String get more => 'More';

  @override
  String editItem(String name) {
    return 'Edit: $name';
  }

  @override
  String get search => 'Search';

  @override
  String get addFromRecipe => 'Add from a recipe';

  @override
  String get deleteList => 'Delete list';

  @override
  String get leaveList => 'Leave list';

  @override
  String get shopMode => 'Shop';

  @override
  String get shopTaken => 'Got it';

  @override
  String shopLater(String name) {
    return 'Later, $name first';
  }

  @override
  String shopUndo(String name) {
    return 'Undo: $name';
  }

  @override
  String get shopBack => 'Back to the list';

  @override
  String get callFamily => 'Ask the family';

  @override
  String get callFamilySent => 'Your family has been notified';

  @override
  String get callFamilyNobody => 'No one in the family has notifications on';

  @override
  String get callFamilyRecent => 'Your family already knows';

  @override
  String get callFamilyFailed => 'Could not notify the family';

  @override
  String shopAdded(String names) {
    return 'Added: $names';
  }

  @override
  String get itemSetsAdd => 'Add a set';

  @override
  String get itemSetsSave => 'Save as a set';

  @override
  String get itemSetsTitle => 'Sets';

  @override
  String get itemSetsMine => 'My sets';

  @override
  String get itemSetsBuiltin => 'Ready-made sets';

  @override
  String get itemSetsPersonal => 'Personal';

  @override
  String get itemSetsAlready => 'Already in the list';

  @override
  String itemSetsAddCount(int count) {
    return 'Add $count';
  }

  @override
  String itemSetsAdded(int count) {
    return 'Items added: $count';
  }

  @override
  String get itemSetsName => 'Name';

  @override
  String get itemSetsItems => 'Items, separated by commas';

  @override
  String get itemSetsSaveAction => 'Save';

  @override
  String get itemSetsEdit => 'Edit';

  @override
  String get itemSetsDelete => 'Delete';

  @override
  String itemSetsDeleteConfirm(String name) {
    return 'Delete the set “$name”?';
  }

  @override
  String get itemSetsLimit =>
      'You already have 50 sets: delete the ones you don’t need';

  @override
  String get itemSetsSaved => 'Set saved';

  @override
  String get itemSetsEmpty => 'No sets of your own yet';

  @override
  String get itemSetsLoadFailed => 'Couldn’t load your sets';

  @override
  String get setBbqName => 'Barbecue';

  @override
  String get setBbqItems =>
      'Meat 1 kg, Onions 500 g, Charcoal 1 pack, Ketchup, Flatbread, Vegetables';

  @override
  String get setBreakfastName => 'Breakfasts for the week';

  @override
  String get setBreakfastItems =>
      'Eggs 10 pcs, Milk 2 l, Bread, Cheese, Cottage cheese, Fruit';

  @override
  String get setCleaningName => 'Cleaning';

  @override
  String get setCleaningItems =>
      'Dish soap, Sponges 1 pack, Bin bags 1 pack, Paper towels, Floor cleaner';

  @override
  String get setBakingName => 'Baking';

  @override
  String get setBakingItems =>
      'Flour 1 kg, Sugar 1 kg, Eggs 10 pcs, Butter, Baking powder';

  @override
  String get setTripName => 'For the road';

  @override
  String get setTripItems => 'Water 2 l, Sandwiches, Fruit, Wet wipes, Snacks';

  @override
  String get joinListTitle => 'Invite code';

  @override
  String get joinListHint =>
      'The person inviting you finds it in the list menu under “Invite”.';

  @override
  String get joinListFailed => 'That invitation code didn’t work';

  @override
  String get loadFailed => 'Couldn\'t load your lists';

  @override
  String get itemRemind => 'Remind me';

  @override
  String get notifyAboutItem => 'Remind others';

  @override
  String get homeWidgetEmpty => 'No lists yet';

  @override
  String get premiumTitle => 'Pora Premium';

  @override
  String get premiumHeadline => 'More help with your shopping';

  @override
  String get premiumActive => 'Premium is active';

  @override
  String get premiumSettingsSubtitle => 'AI Pora and unlimited lists';

  @override
  String get premiumFeatureAi => 'AI Pora';

  @override
  String get premiumFeatureAiSub => 'Chat and personal tips';

  @override
  String get premiumFeatureLists => 'Unlimited lists';

  @override
  String premiumListsUsage(int used, int limit) {
    return '$used of $limit free lists used';
  }

  @override
  String get premiumFeatureRecipes => 'Recipe import';

  @override
  String get premiumFeatureRecipesSub =>
      'Ingredients from a link go on your list, and AI tidies and translates them';

  @override
  String get premiumSubscribe => 'Subscribe';

  @override
  String get premiumTryFree => 'Try for free';

  @override
  String premiumTrial(String period) {
    return 'Free trial: $period';
  }

  @override
  String premiumTerms(String price) {
    return '$price. The subscription renews automatically until you cancel it in Google Play.';
  }

  @override
  String premiumTermsTrial(String trial, String price) {
    return 'Free trial: $trial, then $price. The subscription renews automatically. Cancel in Google Play before the trial ends and you won’t be charged.';
  }

  @override
  String get premiumRestore => 'Restore purchases';

  @override
  String get premiumManage => 'Manage in Google Play';

  @override
  String premiumRenewsOn(String date) {
    return 'Renews on $date';
  }

  @override
  String premiumActiveUntil(String date) {
    return 'Active until $date';
  }

  @override
  String get premiumPaymentProblem => 'Payment problem';

  @override
  String get premiumPaymentProblemSub =>
      'Update your payment method in Google Play to keep Premium';

  @override
  String get premiumUnavailable =>
      'Subscriptions aren’t available on this device yet';

  @override
  String get premiumPlansFailed => 'Couldn’t load prices from Google Play';

  @override
  String get premiumNoticeActivated => 'Premium is on. Enjoy!';

  @override
  String get premiumNoticePending =>
      'Payment is being processed. Premium will turn on after it goes through';

  @override
  String get premiumNoticeDelayed =>
      'Couldn’t confirm the purchase yet. Premium will turn on once the connection is back';

  @override
  String get premiumNoticeOtherAccount =>
      'This subscription is linked to another Pora account';

  @override
  String get premiumNoticeNothing => 'No active subscription found';

  @override
  String get premiumNoticeFailed => 'The purchase didn’t go through. Try again';

  @override
  String get premiumFeatureWeekMenu => 'Weekly menu';

  @override
  String get premiumFeatureWeekMenuSub =>
      'AI plans the meals and what to buy for them';

  @override
  String get premiumFreeKept =>
      'Without a subscription you keep shared family lists, shop mode and sync across devices.';

  @override
  String get premiumHowTitle => 'How the subscription works';

  @override
  String get premiumHowCancel => 'Cancel anytime';

  @override
  String get premiumHowCancelSub =>
      'In Google Play. Premium stays on until the end of the paid period';

  @override
  String get premiumHowAccount => 'Linked to your Pora account';

  @override
  String get premiumHowAccountSub =>
      'Sign in on a new device and Premium turns on by itself';

  @override
  String get premiumHowPersonal => 'Premium for you or your family';

  @override
  String get premiumHowPersonalSub =>
      'The family plan also covers the members of your family. Shared lists stay free for everyone on any plan';

  @override
  String periodDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: 'day',
    );
    return '$_temp0';
  }

  @override
  String periodMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: 'month',
    );
    return '$_temp0';
  }

  @override
  String periodYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years',
      one: 'year',
    );
    return '$_temp0';
  }

  @override
  String get weekMenuTitle => 'Weekly menu';

  @override
  String get weekMenuCuisine => 'Cuisine';

  @override
  String get weekMenuCuisineHint => 'Any';

  @override
  String get weekMenuWishes => 'Preferences';

  @override
  String get weekMenuWishesHint => 'For example, no fish, quick';

  @override
  String get weekMenuPeople => 'Servings';

  @override
  String get weekMenuGenerate => 'Create menu';

  @override
  String get weekMenuContinue => 'Continue';

  @override
  String get weekMenuFailed => 'The menu isn’t complete';

  @override
  String weekMenuPortion(String size) {
    return 'Portion $size';
  }

  @override
  String get weekMenuToBuy => 'To buy';

  @override
  String get weekMenuHave => 'Already bought or on a list';

  @override
  String weekMenuDishes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dishes',
      one: '1 dish',
    );
    return '$_temp0';
  }

  @override
  String get mealBreakfast => 'Breakfast';

  @override
  String get mealLunch => 'Lunch';

  @override
  String get mealDinner => 'Dinner';

  @override
  String get listActionsApply => 'Apply';

  @override
  String listActionsCreate(String name) {
    return 'New list: $name';
  }

  @override
  String listActionsBought(String name) {
    return 'Bought: $name';
  }

  @override
  String listActionsNotBought(String name) {
    return 'Buy again: $name';
  }

  @override
  String listActionsDelete(String name) {
    return 'Delete: $name';
  }

  @override
  String get exitConfirmTitle => 'Exit Pora?';

  @override
  String get exitConfirmAction => 'Exit';

  @override
  String get askBeforeExit => 'Ask before exiting';

  @override
  String get settingsSounds => 'Sounds';

  @override
  String get settingsHaptics => 'Vibration';

  @override
  String get hintsNext => 'Next';

  @override
  String get hintsDone => 'Got it';

  @override
  String get hintsSkip => 'Skip';

  @override
  String hintsStep(int current, int total) {
    return '$current / $total';
  }

  @override
  String get hintHomeNewListTitle => 'Create a list';

  @override
  String get hintHomeNewListBody =>
      'Keep separate lists for groceries, the household or a party. You can share any of them with your family.';

  @override
  String get hintHomeListTitle => 'Your list';

  @override
  String get hintHomeListBody =>
      'Tap to open it. The pictures show what is left to buy. The three-dot menu lets you invite family or delete the list.';

  @override
  String get hintHomeBellTitle => 'Notifications';

  @override
  String get hintHomeBellBody =>
      'Reminders and news about your lists and family collect here.';

  @override
  String get hintListAddTitle => 'Add products';

  @override
  String get hintListAddBody =>
      'Type what to buy and press Enter. Separate several products with commas: milk 2 l, bread.';

  @override
  String get hintListTileTitle => 'Mark as bought';

  @override
  String get hintListTileBody =>
      'Tap a product once it is in your cart, tap again to bring it back. Long-press to edit it.';

  @override
  String get hintListShopTitle => 'In the shop';

  @override
  String get hintListShopBody =>
      'Shows one product at a time with one big button, so you can tick things off with one hand.';

  @override
  String get hintListMoreTitle => 'More actions';

  @override
  String get hintListMoreBody =>
      'Search the list, use product sets or invite your family.';

  @override
  String get hintListRecipeTitle => 'Products from a recipe';

  @override
  String get hintListRecipeBody =>
      'Paste a recipe link and its ingredients go on the list. Part of Premium.';

  @override
  String get hintShopTakeTitle => 'Got the product?';

  @override
  String get hintShopTakeBody =>
      'Tap “Got it” and the next one appears. If that was a mistake, bring it back with the button that appears above. The screen stays on the whole time.';

  @override
  String get hintShopLaterTitle => 'Not at that shelf yet?';

  @override
  String get hintShopLaterBody =>
      'Put the product off: it moves to the end and the next one appears.';

  @override
  String get hintPoraSoonTitle => 'What is running out';

  @override
  String get hintPoraSoonBody =>
      'Pora notices how often you buy products and tells you when it is time to buy them again. Suggestions appear after a few purchases.';

  @override
  String get hintPoraInsightsTitle => 'Insights';

  @override
  String get hintPoraInsightsBody =>
      'See what you buy most and how often. Not included in every Premium plan.';

  @override
  String get hintPoraChatTitle => 'Assistant';

  @override
  String get hintPoraChatBody =>
      'It suggests what to cook and adds the products to a list. It can be wrong, so check anything important. Part of Premium.';

  @override
  String get hintPoraMenuTitle => 'Weekly menu';

  @override
  String get hintPoraMenuBody =>
      'Pora plans a menu for seven days and adds the missing products to a list. Not included in every Premium plan.';

  @override
  String get helpTitle => 'Help';

  @override
  String get helpReplayHints => 'Show hints again';

  @override
  String get helpReplayHintsSubtitle => 'In lists, shop mode and the Pora tab';

  @override
  String get helpReplayHintsDone =>
      'Hints will show the next time you open these screens';

  @override
  String get helpFaqTitle => 'Questions and answers';

  @override
  String get helpFaqAddManyQ => 'How do I add several products at once?';

  @override
  String get helpFaqAddManyA =>
      'Type them on one line separated by commas, for example: milk 2 l, bread, eggs 10. Quantities and units are picked up automatically.';

  @override
  String get helpFaqBoughtQ => 'How do I mark a product as bought?';

  @override
  String get helpFaqBoughtA =>
      'Tap its tile in the list. Tap again to bring it back. To change the quantity or other details, long-press the tile.';

  @override
  String get helpFaqShareQ => 'How do I share a list with my family?';

  @override
  String get helpFaqShareA =>
      'Open the list, tap the three-dot menu and choose Invite. Send the code or link to your family. To join someone else\'s list, tap \"I have an invite code\" on the lists screen.';

  @override
  String get helpFaqShopModeQ => 'What is the Shop mode?';

  @override
  String get helpFaqShopModeA =>
      'A view for the store: one product on the screen and one big button to tick it off. Open it with the Shop button inside a list.';

  @override
  String get helpFaqPoraQ => 'What does the Pora tab show?';

  @override
  String get helpFaqPoraA =>
      'Products that are running out soon, based on how often you buy them. Add any of them to a list in one tap.';

  @override
  String get helpFaqRecipeQ => 'How do I add products from a recipe?';

  @override
  String get helpFaqRecipeA =>
      'Open a list, tap “Add from a recipe”, paste the link and tap “Parse”. Untick what you already have at home and add the rest. On Android you can share a link to Pora from your browser: it is filled in when you open the import. Recipe import is part of Premium.';

  @override
  String get helpFaqPremiumQ => 'What is free and what is in Premium?';

  @override
  String get helpFaqPremiumA =>
      'Free: family lists, reminders, shop mode and sync across devices. Premium: unlimited lists, recipe import and the assistant. The weekly menu and insights are not included in every plan.';

  @override
  String get helpFaqBoughtGoneQ => 'Where do bought products go?';

  @override
  String get helpFaqBoughtGoneA =>
      'About a day after you buy them they disappear from the list on their own. Products with a repeating reminder stay and return to the shopping list.';

  @override
  String get helpFaqSetsQ => 'How do I quickly add the same products again?';

  @override
  String get helpFaqSetsA =>
      'Save them as a set: open the list, tap the three-dot menu and choose “Save as a set”. Then add them all at once with “Add a set”.';

  @override
  String get helpFaqOfflineQ => 'Does Pora work offline?';

  @override
  String get helpFaqOfflineA =>
      'Lists you have already opened stay visible without a connection. You can tick, edit and delete products: the changes are sent once you are back online. Adding a new product needs a connection.';

  @override
  String get helpFaqDeleteAccountQ => 'How do I delete my account?';

  @override
  String get helpFaqDeleteAccountA =>
      'Open the Profile tab and tap Delete account at the bottom. Your data is deleted after 7 days. Sign in before then to cancel.';

  @override
  String get authPasswordSignIn => 'Sign in with login and password';

  @override
  String get passwordSignInTitle => 'Login and password';

  @override
  String get passwordSignInSubtitle => 'Enter your login and password.';

  @override
  String get passwordSignInButton => 'Sign in';

  @override
  String get passwordRegisterTitle => 'New account';

  @override
  String get passwordRegisterSubtitle =>
      'Choose a login and a password. No phone or email needed.';

  @override
  String get passwordRegisterButton => 'Create account';

  @override
  String get passwordToRegister => 'No account? Create one';

  @override
  String get passwordToSignIn => 'Already have an account? Sign in';

  @override
  String get passwordNoRecovery =>
      'Save your password: this account can\'t be recovered without it.';

  @override
  String get socialDivider => 'Or continue with';

  @override
  String socialSignInWith(String provider) {
    return 'Sign in with $provider';
  }

  @override
  String get passwordForgot => 'Forgot your password?';

  @override
  String get passwordRecoverHint =>
      'Save your password. To be able to restore access, link Telegram afterwards: Profile, Login and password.';

  @override
  String get socialTelegramSubtitle =>
      'Tap Start in the Pora bot. It will send a code: return with its button or enter the code here.';

  @override
  String get socialWaitSubtitle =>
      'Confirm the sign-in in the browser. You\'ll come back here automatically.';

  @override
  String socialOpenAgain(String provider) {
    return 'Open $provider again';
  }

  @override
  String get socialRecoverTitle => 'Restore access';

  @override
  String get socialRecoverButton => 'Save and sign in';

  @override
  String get socialLinkTitle => 'Link Telegram';

  @override
  String get socialLinkButton => 'Link';

  @override
  String get socialContinue => 'Continue';

  @override
  String get socialCodeInvalid =>
      'The code is wrong or has expired. Check it or start again';

  @override
  String get socialTaken =>
      'This account is already linked to another Pora user';

  @override
  String get socialNotLinked =>
      'This Telegram isn\'t linked to a Pora account. Create an account or sign in another way';

  @override
  String get socialUnavailable =>
      'This sign-in method is unavailable right now';

  @override
  String get socialCancelled => 'Sign-in was cancelled';

  @override
  String get telegramRecovery => 'Recovery through Telegram';

  @override
  String get telegramLinkHint => 'Link Telegram to reset a forgotten password';

  @override
  String get telegramLinkedHint => 'Tap to link another account';

  @override
  String get telegramLinkedBadge => 'Linked';

  @override
  String get telegramLinked => 'Telegram linked';

  @override
  String get passwordLoginLabel => 'Login';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordNewLabel => 'New password';

  @override
  String get passwordCurrentLabel => 'Current password';

  @override
  String get passwordShow => 'Show password';

  @override
  String get passwordHide => 'Hide password';

  @override
  String get passwordLoginInvalid =>
      '3 to 32 characters: Latin letters, digits, dot, hyphen, underscore';

  @override
  String get passwordTooShort => 'At least 8 characters';

  @override
  String get passwordTooLong => 'The password is too long';

  @override
  String get passwordSameAsLogin => 'The password must differ from the login';

  @override
  String get passwordRequired => 'Enter your password';

  @override
  String get passwordWrong => 'Wrong login or password';

  @override
  String get passwordCurrentWrong => 'The current password is wrong';

  @override
  String get passwordLoginTaken => 'This login is already taken';

  @override
  String get signInFailed => 'Couldn’t sign in';

  @override
  String get passwordSettingsSubtitle => 'Lets you sign in without a code';

  @override
  String get passwordSaved => 'Password saved';

  @override
  String get quickSignInTitle => 'Quick sign-in';

  @override
  String quickSignInMethod(String method) {
    String _temp0 = intl.Intl.selectLogic(method, {
      'faceId': 'Face ID',
      'touchId': 'Touch ID',
      'screenLock': 'Screen lock',
      'other': 'Fingerprint or face',
    });
    return '$_temp0';
  }

  @override
  String quickSignInButton(String method) {
    String _temp0 = intl.Intl.selectLogic(method, {
      'faceId': 'Sign in with Face ID',
      'touchId': 'Sign in with Touch ID',
      'screenLock': 'Sign in with screen lock',
      'other': 'Sign in with fingerprint or face',
    });
    return '$_temp0';
  }

  @override
  String get quickSignInReason => 'Confirm it\'s you to sign in to Pora';

  @override
  String get quickSignInExpired =>
      'The saved sign-in has expired. Sign in the usual way';

  @override
  String get quickSignInLocked =>
      'Too many attempts. Unlock the screen with your code and try again';

  @override
  String get quickSignInUnavailable =>
      'Couldn\'t verify it\'s you on this device';

  @override
  String get logoutTitle => 'Sign out?';

  @override
  String get logoutKeepBody =>
      'Quick sign-in is on: you can come back without a password or code. Forget the account if someone else will use this device.';

  @override
  String get logoutKeep => 'Sign out';

  @override
  String get logoutForget => 'Sign out and forget account';

  @override
  String premiumActivePlan(String plan) {
    return 'Premium is active: $plan';
  }

  @override
  String premiumAiLeft(int percent) {
    return 'AI allowance left: $percent%';
  }

  @override
  String get premiumAiLeftSub => 'Renews on the first day of next month';

  @override
  String premiumPlanAi(int count) {
    return 'About $count AI requests per month';
  }

  @override
  String get insightsEntrySubtitle => 'What you buy most and how often';

  @override
  String searchAddItem(String name) {
    return 'Add “$name”';
  }

  @override
  String get renameList => 'Rename list';

  @override
  String get premiumHowCancelSubNeutral =>
      'Where you subscribed. Premium stays on until the end of the paid period';

  @override
  String get premiumPaymentProblemSubNeutral =>
      'Update your payment method where you subscribed to keep Premium';

  @override
  String get deleteAccountBodyNeutral =>
      'You’ll be signed out on all devices right away, and after 7 days your profile, personal lists and usage data will be permanently deleted. To cancel, sign in within those 7 days. Shared family lists stay with the family; if you own a family, it passes to its longest-standing member. Subscription renewal will be turned off.';

  @override
  String premiumPlanFamily(int count) {
    return 'Premium for the family: up to $count people, shared AI allowance';
  }

  @override
  String get premiumShared =>
      'A member of your family pays for this subscription';

  @override
  String get premiumChangePlan => 'Change plan';

  @override
  String get premiumChangePlanHint =>
      'The new plan starts right away. Google Play credits the time you have already paid for';

  @override
  String premiumNotInPlan(String feature) {
    return '“$feature” is not included in your plan';
  }

  @override
  String premiumOnlyInPlans(String plans) {
    return 'Only in plans: $plans';
  }

  @override
  String get premiumNoticeOtherGoogle =>
      'This subscription belongs to another Google account. You can change the plan only from that account';

  @override
  String get premiumPopular => 'Most popular';

  @override
  String get legalTerms => 'Terms of use';

  @override
  String get legalRights => 'Copyright';

  @override
  String errorLine(String title, String hint) {
    return '$title. $hint';
  }

  @override
  String get errorNetwork => 'No internet connection';

  @override
  String get errorNetworkHint => 'Check your connection and try again';

  @override
  String get errorTimeout => 'The server is taking too long';

  @override
  String get errorTimeoutHint => 'Try again in a minute';

  @override
  String get errorServer => 'Pora is temporarily unavailable';

  @override
  String get errorServerHint => 'Try again in a couple of minutes';

  @override
  String get errorUnknown => 'Something went wrong';

  @override
  String get errorUnknownHint =>
      'Try again. If it doesn’t help, contact support';

  @override
  String get errorSession => 'You need to sign in again';

  @override
  String get errorSessionHint => 'Sign out and sign back in';

  @override
  String get errorForbidden => 'You don’t have access';

  @override
  String get errorForbiddenHint => 'Ask the list owner for access';

  @override
  String get errorNotFound => 'This no longer exists';

  @override
  String get errorNotFoundHint => 'Someone in the list may have deleted it';

  @override
  String get errorConflict => 'This has already changed';

  @override
  String get errorConflictHint => 'Refresh the screen and try again';

  @override
  String get errorInvalid => 'Something is filled in incorrectly';

  @override
  String get errorInvalidHint => 'Check the details and try again';

  @override
  String get errorFile => 'The file is too large';

  @override
  String get errorFileHint => 'Choose a smaller file';

  @override
  String get errorRate => 'Too many attempts';

  @override
  String get errorRateHint => 'Wait a little and try again';

  @override
  String get errorStorage => 'Couldn’t save on this device';

  @override
  String get errorStorageHint => 'Check the free space and restart the app';

  @override
  String get errorNotSaved => 'This hasn’t been downloaded yet';

  @override
  String get errorNotSavedHint => 'Connect to the internet to see it';

  @override
  String get errorListLimit => 'You can’t create more lists';

  @override
  String get errorListLimitHint =>
      'Delete a list you don’t need or choose a Premium plan';

  @override
  String get errorAiLimit => 'You’ve reached today’s AI Pora limit';

  @override
  String get errorAiLimitHint => 'You can continue tomorrow';

  @override
  String get errorAiBudget => 'You’ve used up this month’s AI Pora allowance';

  @override
  String get errorAiBudgetHint => 'It renews on the first of the month';

  @override
  String get errorAiDown => 'AI Pora isn’t responding right now';

  @override
  String get errorAiKey => 'The AI service rejected your key';

  @override
  String get errorAiKeyHint => 'Check the key and balance in AI settings';

  @override
  String get errorPremium => 'This is available with Premium';

  @override
  String get errorPremiumHint => 'Choose a plan to continue';

  @override
  String get errorPlan => 'This isn’t included in your plan';

  @override
  String get errorPlanHint => 'Change your plan to continue';

  @override
  String get errorSeePlans => 'See plans';

  @override
  String get errorPurchase => 'Google Play didn’t confirm the purchase';

  @override
  String get errorPurchaseHint => 'Wait a little and restore purchases';

  @override
  String get errorPurchaseTaken =>
      'This subscription belongs to another Pora account';

  @override
  String get errorPurchaseTakenHint =>
      'Sign in to the account you bought it with';

  @override
  String get errorBilling => 'Payments are temporarily unavailable';

  @override
  String get errorRecipeLink => 'This doesn’t look like a link';

  @override
  String get errorRecipeLinkHint => 'Copy the full address of the recipe page';

  @override
  String get errorRecipePage => 'The recipe page didn’t open';

  @override
  String get errorRecipePageHint => 'Check the link or paste another one';

  @override
  String get errorRecipeEmpty => 'No ingredients found on this page';

  @override
  String get errorRecipeEmptyHint =>
      'Paste a link to a page with the full recipe';

  @override
  String get errorRecipeVideo => 'Couldn’t read the recipe from this video';

  @override
  String get errorRecipeVideoHint =>
      'Choose a video with ingredients in its description';

  @override
  String get errorCodeWrong => 'That code didn’t work';

  @override
  String get errorCodeWrongHint => 'Check it or request a new one';

  @override
  String get errorCodeExpired => 'The code has expired';

  @override
  String get errorCodeExpiredHint => 'Request a new code';

  @override
  String get errorPhone => 'The phone number is incorrect';

  @override
  String get errorRecipePartly => 'Some products weren’t added';

  @override
  String get errorRecipePartlyHint => 'Check the list and add the missing ones';

  @override
  String get chatApplyRetryHint => 'Tap the button again to finish';

  @override
  String get errorChatApply => 'Some changes weren’t applied';

  @override
  String get errorNotify => 'Couldn\'t send the notification';

  @override
  String get errorNotifications => 'Couldn\'t load notifications';

  @override
  String get errorInviteCode => 'Couldn\'t create the invitation';

  @override
  String get errorInviteCodeHint => 'Check the code or ask for a new one';

  @override
  String get errorCodeSend => 'Couldn\'t send the code';

  @override
  String get errorCodeSent => 'Code sent again';

  @override
  String get friendsTitle => 'Friends';

  @override
  String get friendsLoadFailed => 'Couldn’t load your friends';

  @override
  String get friendsEmptyTitle => 'Add your first friend';

  @override
  String get friendsEmptyHint =>
      'You can invite friends to lists without links or codes and see how often they shop.';

  @override
  String get friendsIncomingTitle => 'Friend requests';

  @override
  String get friendsInvitationsTitle => 'List invitations';

  @override
  String friendsInvitedBy(String name) {
    return 'Invited by $name';
  }

  @override
  String get friendsAccept => 'Accept';

  @override
  String get friendsDecline => 'Decline';

  @override
  String friendsWeek(int added, int bought) {
    return 'Past week: $added added, $bought bought';
  }

  @override
  String get friendsWeekNone => 'Nothing in the past week';

  @override
  String get friendsSuggestionsTitle => 'People from your lists';

  @override
  String get friendsAdd => 'Add';

  @override
  String get friendsAddAsFriend => 'Add as friend';

  @override
  String get friendsWaitingTitle => 'Waiting for a reply';

  @override
  String get friendsCancelRequest => 'Withdraw';

  @override
  String get friendsMyCode => 'Your code';

  @override
  String get friendsMyCodeHint =>
      'Send it to a friend. They enter it once, and you won’t need codes again.';

  @override
  String get friendsShareCode => 'Share code';

  @override
  String friendsShareText(String code) {
    return 'Add me as a friend in Pora: open Friends and enter $code';
  }

  @override
  String get friendsAddTitle => 'Add by code';

  @override
  String get friendsCodePlaceholder => 'Friend’s code';

  @override
  String get friendsCodeWrong => 'No one has this code';

  @override
  String get friendsRequestSent => 'Request sent';

  @override
  String get friendsNowFriends => 'You’re friends now';

  @override
  String get friendsRequestExists =>
      'You’ve already sent a request or are friends';

  @override
  String get friendsOwnCode => 'This is your own code';

  @override
  String get friendsOwnCodeHint => 'Enter your friend’s code';

  @override
  String get friendsShareActivity => 'Show friends my activity';

  @override
  String get friendsShareActivityHint =>
      'Friends see how much you added and bought. Item names are visible only to people in your shared lists, who always see activity there.';

  @override
  String get friendsNoName => 'No name';

  @override
  String get friendsInvite => 'Invite to a list';

  @override
  String get friendsInviteTitle => 'Invite friends';

  @override
  String get friendsInviteSent => 'Invitation sent';

  @override
  String get friendsInviteExists => 'Already invited or on the list';

  @override
  String get friendsAlreadyInList => 'On the list';

  @override
  String get friendsNoSharedLists => 'No shared lists yet';

  @override
  String get friendsRemove => 'Remove friend';

  @override
  String get friendsRemoveTitle => 'Remove this friend? Shared lists stay.';

  @override
  String get friendActivitySharedOnly => 'Only lists you share are counted';

  @override
  String get friendActivityRecent => 'Latest in shared lists';

  @override
  String get friendActivityRecentEmpty => 'Nothing in shared lists yet';

  @override
  String friendActivityAdded(String list) {
    return 'Added, $list';
  }

  @override
  String friendActivityBought(String list) {
    return 'Bought, $list';
  }

  @override
  String get friendActivityFailed => 'Couldn’t load the activity';

  @override
  String get friendActivityClosed => 'Activity is hidden';

  @override
  String get friendActivityClosedHint =>
      'Only friends and people in shared lists can see it';
}
