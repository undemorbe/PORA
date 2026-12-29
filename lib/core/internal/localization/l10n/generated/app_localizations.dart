import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('fr'),
    Locale('ru'),
    Locale('zh'),
  ];

  /// language
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @sendAgainAfter.
  ///
  /// In en, this message translates to:
  /// **'Send again in {seconds} s'**
  String sendAgainAfter(int seconds);

  /// The private policy link text
  ///
  /// In en, this message translates to:
  /// **'By continuing, you agree to the\nTerms and Privacy Policy'**
  String get authPrivatePolicy;

  /// authTitle
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authTitle;

  /// authSubtitle
  ///
  /// In en, this message translates to:
  /// **'Enter your phone or email and we\'ll send a code.'**
  String get authSubtitle;

  /// authJoinButton
  ///
  /// In en, this message translates to:
  /// **'Get a code'**
  String get authJoinButton;

  /// userCreateProfileNameRequired
  ///
  /// In en, this message translates to:
  /// **'How about telling us your name?'**
  String get userCreateProfileNameRequired;

  /// Subtitle of the email code screen in the app
  ///
  /// In en, this message translates to:
  /// **'Enter your email and we\'ll send a code.'**
  String get authEmailSubtitle;

  /// Invalid email on the email code screen
  ///
  /// In en, this message translates to:
  /// **'Invalid email address'**
  String get authErrorInvalidEmail;

  /// Invalid phone on auth screen
  ///
  /// In en, this message translates to:
  /// **'Invalid phone / email!'**
  String get authErrorInvalidPhone;

  /// Invalid phone on auth screen
  ///
  /// In en, this message translates to:
  /// **'We\'ll send the code {isPhone, select, true{to Telegram} false{by email} other{to that address}}'**
  String authPhoneSendOtp(String isPhone);

  /// otpTitle
  ///
  /// In en, this message translates to:
  /// **'Enter the code'**
  String get otpTitle;

  /// otpEnterCodeSentTo
  ///
  /// In en, this message translates to:
  /// **'Sent to'**
  String get otpEnterCodeSentTo;

  /// otpResend
  ///
  /// In en, this message translates to:
  /// **'Send again'**
  String get otpResend;

  /// otpVerifyButton
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get otpVerifyButton;

  /// otpValidationLength
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code'**
  String get otpValidationLength;

  /// otpValidationDigits
  ///
  /// In en, this message translates to:
  /// **'The code contains digits only'**
  String get otpValidationDigits;

  /// authSwitchToEmail
  ///
  /// In en, this message translates to:
  /// **'Sign in with email'**
  String get authSwitchToEmail;

  /// listUrgent
  ///
  /// In en, this message translates to:
  /// **'Urgent'**
  String get listUrgent;

  /// listAdd
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get listAdd;

  /// predictionsAddToList
  ///
  /// In en, this message translates to:
  /// **'Add to list'**
  String get predictionsAddToList;

  /// predictionsDismiss
  ///
  /// In en, this message translates to:
  /// **'No thanks'**
  String get predictionsDismiss;

  /// itemDetailMarkBought
  ///
  /// In en, this message translates to:
  /// **'Mark as bought'**
  String get itemDetailMarkBought;

  /// itemDetailDelete
  ///
  /// In en, this message translates to:
  /// **'Remove from list'**
  String get itemDetailDelete;

  /// settingsNotifications
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// settingsPrivacy
  ///
  /// In en, this message translates to:
  /// **'Privacy and data'**
  String get settingsPrivacy;

  /// settingsAboutPora
  ///
  /// In en, this message translates to:
  /// **'About Pora'**
  String get settingsAboutPora;

  /// settingsLogout
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get settingsLogout;

  /// settingsInvitePill
  ///
  /// In en, this message translates to:
  /// **'Invite'**
  String get settingsInvitePill;

  /// householdInviteTitle
  ///
  /// In en, this message translates to:
  /// **'Invite to the list'**
  String get householdInviteTitle;

  /// householdInviteDescription
  ///
  /// In en, this message translates to:
  /// **'Send the link. Anyone who opens it can add and tick off items.'**
  String get householdInviteDescription;

  /// householdShareLink
  ///
  /// In en, this message translates to:
  /// **'Share link'**
  String get householdShareLink;

  /// householdCopyCode
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard!'**
  String get householdCopyCode;

  /// householdInviteCodeLabel
  ///
  /// In en, this message translates to:
  /// **'Invite code'**
  String get householdInviteCodeLabel;

  /// householdCopyPill
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get householdCopyPill;

  /// notificationsTitle
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// notificationsReadAll
  ///
  /// In en, this message translates to:
  /// **'Read all'**
  String get notificationsReadAll;

  /// userCreateProfileTitle
  ///
  /// In en, this message translates to:
  /// **'What\'s your name?'**
  String get userCreateProfileTitle;

  /// userCreateProfileSubtitle
  ///
  /// In en, this message translates to:
  /// **'People you share lists with will see it.'**
  String get userCreateProfileSubtitle;

  /// userCreateProfileNameHint
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get userCreateProfileNameHint;

  /// userCreateProfileSkip
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get userCreateProfileSkip;

  /// userCreateProfileNext
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get userCreateProfileNext;

  /// searchHint
  ///
  /// In en, this message translates to:
  /// **'Product or recipe…'**
  String get searchHint;

  /// searchNothingFound
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get searchNothingFound;

  /// insightsTitle
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get insightsTitle;

  /// recipeImportTitle
  ///
  /// In en, this message translates to:
  /// **'Recipe from a link'**
  String get recipeImportTitle;

  /// recipeIngredients
  ///
  /// In en, this message translates to:
  /// **'Ingredients'**
  String get recipeIngredients;

  /// Add the selected recipe products to the list
  ///
  /// In en, this message translates to:
  /// **'Add to list: {count}'**
  String recipeAddToListCta(int count);

  /// recipeParseButton
  ///
  /// In en, this message translates to:
  /// **'Parse'**
  String get recipeParseButton;

  /// navList
  ///
  /// In en, this message translates to:
  /// **'Lists'**
  String get navList;

  /// navPora
  ///
  /// In en, this message translates to:
  /// **'Pora'**
  String get navPora;

  /// navProfile
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// Members count in the list header
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} person} other{{count} people}}'**
  String peopleCount(int count);

  /// Products count in the list header
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} product} other{{count} products}}'**
  String productsCount(int count);

  /// Lists count in the lists header
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} list} other{{count} lists}}'**
  String listsCount(int count);

  /// update
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get update;

  /// connectionSuccess
  ///
  /// In en, this message translates to:
  /// **'Joined'**
  String get connectionSuccess;

  /// familiesNoUrgent
  ///
  /// In en, this message translates to:
  /// **'Nothing urgent'**
  String get familiesNoUrgent;

  /// errorDuringLoading
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load the data'**
  String get errorDuringLoading;

  /// createButton
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get familiesCreate;

  /// connectButton
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get familiesConnect;

  /// newList
  ///
  /// In en, this message translates to:
  /// **'New list'**
  String get newList;

  /// listNamePlaceholder
  ///
  /// In en, this message translates to:
  /// **'List name'**
  String get listNamePlaceholder;

  /// cancel
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// personal
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get personal;

  /// notify
  ///
  /// In en, this message translates to:
  /// **'Notify'**
  String get notify;

  /// notifyEveryone
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get notifyEveryone;

  /// notifyRecipients
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get notifyRecipients;

  /// notifyAddCustom
  ///
  /// In en, this message translates to:
  /// **'Add name'**
  String get notifyAddCustom;

  /// notifyMessageLabel
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get notifyMessageLabel;

  /// notifyHint placeholder
  ///
  /// In en, this message translates to:
  /// **'Grab {itemName} urgently'**
  String notifyHint(String itemName);

  /// notifySend
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get notifySend;

  /// notifySent
  ///
  /// In en, this message translates to:
  /// **'Notification sent'**
  String get notifySent;

  /// advancedSettings
  ///
  /// In en, this message translates to:
  /// **'Pora assistant'**
  String get advancedSettings;

  /// appearance
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get appearance;

  /// themeLight
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// themeDark
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// themeSystem
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// granted
  ///
  /// In en, this message translates to:
  /// **'Granted'**
  String get granted;

  /// denied
  ///
  /// In en, this message translates to:
  /// **'Denied'**
  String get denied;

  /// requestPermission
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get requestPermission;

  /// askBeforeDelete
  ///
  /// In en, this message translates to:
  /// **'Ask before deleting'**
  String get askBeforeDelete;

  /// about
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// version
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// deleteItemTitle
  ///
  /// In en, this message translates to:
  /// **'Delete item?'**
  String get deleteItemTitle;

  /// deleteItemBody
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone.'**
  String get deleteItemBody;

  /// dontAskAgain
  ///
  /// In en, this message translates to:
  /// **'Don\'t ask again'**
  String get dontAskAgain;

  /// delete
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// returnToList
  ///
  /// In en, this message translates to:
  /// **'Return to list'**
  String get returnToList;

  /// nooneToNotify
  ///
  /// In en, this message translates to:
  /// **'No one to notify'**
  String get nooneToNotify;

  /// notFound
  ///
  /// In en, this message translates to:
  /// **'Not found'**
  String get notFound;

  /// recipeEmptyHint
  ///
  /// In en, this message translates to:
  /// **'Paste a recipe link and tap “Parse”. Then untick what you already have at home.'**
  String get recipeEmptyHint;

  /// done
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// pushToken
  ///
  /// In en, this message translates to:
  /// **'Push token'**
  String get pushToken;

  /// resync
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get resync;

  /// membersScreenTitle
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get membersScreenTitle;

  /// owner
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get owner;

  /// member
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get member;

  /// productName
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get productName;

  /// section
  ///
  /// In en, this message translates to:
  /// **'Section'**
  String get section;

  /// unit
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unit;

  /// priorityHigh
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get priorityHigh;

  /// priorityMed
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get priorityMed;

  /// priorityLow
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get priorityLow;

  /// urgent
  ///
  /// In en, this message translates to:
  /// **'Urgent'**
  String get urgent;

  /// remindEvery
  ///
  /// In en, this message translates to:
  /// **'Remind every'**
  String get remindEvery;

  /// days
  ///
  /// In en, this message translates to:
  /// **'d'**
  String get days;

  /// customValue
  ///
  /// In en, this message translates to:
  /// **'Custom…'**
  String get customValue;

  /// save
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// addedByName placeholder
  ///
  /// In en, this message translates to:
  /// **'Added by: {name}'**
  String addedByName(String name);

  /// splashLoadingSlow
  ///
  /// In en, this message translates to:
  /// **'Almost there…'**
  String get splashLoadingSlow;

  /// groupDeletionTitle
  ///
  /// In en, this message translates to:
  /// **'Delete this list? It disappears for everyone.'**
  String get groupDeletionTitle;

  /// retry
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// Feedback and support entry
  ///
  /// In en, this message translates to:
  /// **'Feedback & support'**
  String get supportMessage;

  /// Your message will be sent to the support team. Please provide as much detail as possible.
  ///
  /// In en, this message translates to:
  /// **'Your message will be sent to the support team. Please provide as much detail as possible.'**
  String get supportMessageBottomSheetTopDescription;

  /// Send button text in support message bottom bar
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get supportMessageBottomSheetSendButton;

  /// supportMessageBottomSheetUnderButtonText
  ///
  /// In en, this message translates to:
  /// **'We will answer as soon as possible, and mail to your gmail or inapp!'**
  String get supportMessageBottomSheetUnderButtonText;

  /// No description provided for @predictionsNothingSoon.
  ///
  /// In en, this message translates to:
  /// **'Nothing to restock. When it is time to buy a product again, it will show up here.'**
  String get predictionsNothingSoon;

  /// section title
  ///
  /// In en, this message translates to:
  /// **'Running out soon'**
  String get predictionsSectionSoon;

  /// refresh action
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// fallback tip
  ///
  /// In en, this message translates to:
  /// **'Store herbs like a bouquet: in a glass of water covered with a bag — lasts 2 weeks.'**
  String get fallbackTip1;

  /// fallback tip
  ///
  /// In en, this message translates to:
  /// **'Add salt to dough at the end — it slows down yeast.'**
  String get fallbackTip2;

  /// fallback tip
  ///
  /// In en, this message translates to:
  /// **'To stop onions stinging, chill them for 15 minutes in the freezer before cutting.'**
  String get fallbackTip3;

  /// fallback tip
  ///
  /// In en, this message translates to:
  /// **'Oversalted soup? A raw potato for 10 minutes soaks up the extra salt.'**
  String get fallbackTip4;

  /// fallback tip
  ///
  /// In en, this message translates to:
  /// **'Check egg freshness in water: sinks — fresh, floats — discard.'**
  String get fallbackTip5;

  /// fallback tip
  ///
  /// In en, this message translates to:
  /// **'Reheat pizza in a covered skillet — the crust crisps back up.'**
  String get fallbackTip6;

  /// fallback tip
  ///
  /// In en, this message translates to:
  /// **'Frozen meat slices thinner — 20 minutes in the freezer before cutting.'**
  String get fallbackTip7;

  /// fallback tip
  ///
  /// In en, this message translates to:
  /// **'Roll a lemon on the counter before cutting — you\'ll get more juice.'**
  String get fallbackTip8;

  /// fallback tip
  ///
  /// In en, this message translates to:
  /// **'A pinch of sugar in tomato sauce cuts the acidity.'**
  String get fallbackTip9;

  /// fallback tip
  ///
  /// In en, this message translates to:
  /// **'Bread keeps a month in the freezer; toasting it goes straight from frozen.'**
  String get fallbackTip10;

  /// kicker
  ///
  /// In en, this message translates to:
  /// **'Tip of the day'**
  String get aiTipOfDayLabel;

  /// default topic passed to tip prompt
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get aiTipOfDayTopic;

  /// CTA title
  ///
  /// In en, this message translates to:
  /// **'Ask the assistant'**
  String get aiCtaTitle;

  /// sample question
  ///
  /// In en, this message translates to:
  /// **'What can I cook with chicken and rice?'**
  String get chatSample1;

  /// sample question
  ///
  /// In en, this message translates to:
  /// **'What can substitute sour cream in dough?'**
  String get chatSample2;

  /// sample question
  ///
  /// In en, this message translates to:
  /// **'How do I store herbs so they don\'t wilt?'**
  String get chatSample3;

  /// sample question
  ///
  /// In en, this message translates to:
  /// **'Quick 20-minute dinner recipe'**
  String get chatSample4;

  /// sample question
  ///
  /// In en, this message translates to:
  /// **'How can I use up vegetables before they spoil?'**
  String get chatSample5;

  /// sample question
  ///
  /// In en, this message translates to:
  /// **'Make a shopping list for 3 easy breakfasts'**
  String get chatSample6;

  /// sample question
  ///
  /// In en, this message translates to:
  /// **'What should I cook for two with a small budget?'**
  String get chatSample7;

  /// sample question
  ///
  /// In en, this message translates to:
  /// **'How long can I keep cooked rice in the fridge?'**
  String get chatSample8;

  /// sample question
  ///
  /// In en, this message translates to:
  /// **'Give me a high-protein vegetarian dinner'**
  String get chatSample9;

  /// sample question
  ///
  /// In en, this message translates to:
  /// **'What can replace butter in this recipe?'**
  String get chatSample10;

  /// sample question
  ///
  /// In en, this message translates to:
  /// **'Plan three dinners from what I already have'**
  String get chatSample11;

  /// sample question
  ///
  /// In en, this message translates to:
  /// **'What can I cook with leftovers in 15 minutes?'**
  String get chatSample12;

  /// sample question
  ///
  /// In en, this message translates to:
  /// **'Suggest an allergy-safe recipe from my list'**
  String get chatSample13;

  /// sample question
  ///
  /// In en, this message translates to:
  /// **'How can I make this meal cheaper?'**
  String get chatSample14;

  /// typing indicator
  ///
  /// In en, this message translates to:
  /// **'PORA is typing…'**
  String get chatTyping;

  /// chat input placeholder
  ///
  /// In en, this message translates to:
  /// **'Ask anything…'**
  String get chatInputHint;

  /// predefined tip topic
  ///
  /// In en, this message translates to:
  /// **'herbs'**
  String get tipTopicHerbs;

  /// predefined tip topic
  ///
  /// In en, this message translates to:
  /// **'baking'**
  String get tipTopicBaking;

  /// predefined tip topic
  ///
  /// In en, this message translates to:
  /// **'soups'**
  String get tipTopicSoups;

  /// predefined tip topic
  ///
  /// In en, this message translates to:
  /// **'meat'**
  String get tipTopicMeat;

  /// predefined tip topic
  ///
  /// In en, this message translates to:
  /// **'fish'**
  String get tipTopicFish;

  /// predefined tip topic
  ///
  /// In en, this message translates to:
  /// **'vegetables'**
  String get tipTopicVegetables;

  /// predefined tip topic
  ///
  /// In en, this message translates to:
  /// **'food storage'**
  String get tipTopicStorage;

  /// predefined tip topic
  ///
  /// In en, this message translates to:
  /// **'kitchen hacks'**
  String get tipTopicKitchenHacks;

  /// predefined tip topic
  ///
  /// In en, this message translates to:
  /// **'spices'**
  String get tipTopicSpices;

  /// predefined tip topic
  ///
  /// In en, this message translates to:
  /// **'dough'**
  String get tipTopicDough;

  /// predefined tip topic
  ///
  /// In en, this message translates to:
  /// **'breakfasts'**
  String get tipTopicBreakfast;

  /// predefined tip topic
  ///
  /// In en, this message translates to:
  /// **'dinners'**
  String get tipTopicDinner;

  /// settings section title
  ///
  /// In en, this message translates to:
  /// **'Tip topics'**
  String get tipTopicsSectionTitle;

  /// settings section description
  ///
  /// In en, this message translates to:
  /// **'Pick which topics the tip is drawn from'**
  String get tipTopicsSectionDescription;

  /// add custom topic hint
  ///
  /// In en, this message translates to:
  /// **'Add your own topic'**
  String get tipTopicsAddCustom;

  /// custom topics label
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get tipTopicsCustomLabel;

  /// predefined topics label
  ///
  /// In en, this message translates to:
  /// **'Predefined'**
  String get tipTopicsPredefinedLabel;

  /// warning when no topics selected
  ///
  /// In en, this message translates to:
  /// **'No topics selected — tip will be generic'**
  String get tipTopicsEmpty;

  /// insightsChampionKicker
  ///
  /// In en, this message translates to:
  /// **'You buy this most'**
  String get insightsChampionKicker;

  /// insightsChampionSubtitle
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{bought once} other{bought {count} times}}'**
  String insightsChampionSubtitle(int count);

  /// insightsStreakDays
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{{days} day in a row} other{{days} days in a row}}'**
  String insightsStreakDays(int days);

  /// streak card subtitle
  ///
  /// In en, this message translates to:
  /// **'you\'re on it — keep going'**
  String get insightsStreakSubtitle;

  /// frequency subtitle
  ///
  /// In en, this message translates to:
  /// **'~every {days}d'**
  String insightsFreqEvery(int days);

  /// popular section title
  ///
  /// In en, this message translates to:
  /// **'You buy often'**
  String get insightsPopular;

  /// kpi label
  ///
  /// In en, this message translates to:
  /// **'products'**
  String get insightsStatsProducts;

  /// empty state on insights
  ///
  /// In en, this message translates to:
  /// **'No data yet — start adding products'**
  String get insightsEmpty;

  /// menu action
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get notificationsClearAll;

  /// slidable action
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get notificationsDelete;

  /// group header
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get notificationsGroupToday;

  /// group header
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get notificationsGroupYesterday;

  /// empty state title
  ///
  /// In en, this message translates to:
  /// **'All quiet'**
  String get notificationsEmptyTitle;

  /// empty state body
  ///
  /// In en, this message translates to:
  /// **'New notifications will appear here'**
  String get notificationsEmptyBody;

  /// snackbar when write attempted offline
  ///
  /// In en, this message translates to:
  /// **'No internet — change won\'t be saved'**
  String get offlineWriteBlocked;

  /// snackbar when an offline change was queued for sync
  ///
  /// In en, this message translates to:
  /// **'Saved. We\'ll send it when you\'re back online'**
  String get offlineSavedQueued;

  /// snackbar when queued offline changes were rejected by the server
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sync changes: {count}'**
  String offlineSyncDropped(int count);

  /// top banner when cached data shown
  ///
  /// In en, this message translates to:
  /// **'Offline. Showing the last saved list.'**
  String get offlineReadBanner;

  /// chat bubble cta
  ///
  /// In en, this message translates to:
  /// **'Import recipe'**
  String get chatImportRecipeCta;

  /// You don't have any lists yet
  ///
  /// In en, this message translates to:
  /// **'You don\'t have any lists yet'**
  String get listsEmptyTitle;

  /// aiConfigRow
  ///
  /// In en, this message translates to:
  /// **'Custom Pora-AI model'**
  String get aiConfigRow;

  /// aiConfigRowSubtitle
  ///
  /// In en, this message translates to:
  /// **'Use your own OpenRouter key and models'**
  String get aiConfigRowSubtitle;

  /// aiConfigTitle
  ///
  /// In en, this message translates to:
  /// **'Pora-AI model'**
  String get aiConfigTitle;

  /// aiConfigIntro
  ///
  /// In en, this message translates to:
  /// **'Connect your own OpenRouter API key and pick the models that power Pora-AI. Leave a field empty to use the app default.'**
  String get aiConfigIntro;

  /// aiConfigApiKeyLabel
  ///
  /// In en, this message translates to:
  /// **'OpenRouter API key'**
  String get aiConfigApiKeyLabel;

  /// aiConfigApiKeyHint
  ///
  /// In en, this message translates to:
  /// **'sk-or-...'**
  String get aiConfigApiKeyHint;

  /// aiConfigModelsSection
  ///
  /// In en, this message translates to:
  /// **'Models'**
  String get aiConfigModelsSection;

  /// aiConfigPoraModelLabel
  ///
  /// In en, this message translates to:
  /// **'PORA-AI model'**
  String get aiConfigPoraModelLabel;

  /// aiConfigPoraModelHint
  ///
  /// In en, this message translates to:
  /// **'e.g. openai/gpt-4o-mini'**
  String get aiConfigPoraModelHint;

  /// aiConfigTipsModelLabel
  ///
  /// In en, this message translates to:
  /// **'Tips model'**
  String get aiConfigTipsModelLabel;

  /// aiConfigTipsModelHint
  ///
  /// In en, this message translates to:
  /// **'Empty — same as app default'**
  String get aiConfigTipsModelHint;

  /// aiConfigNeedKeyNote
  ///
  /// In en, this message translates to:
  /// **'Enter your API key to choose custom models'**
  String get aiConfigNeedKeyNote;

  /// aiConfigReset
  ///
  /// In en, this message translates to:
  /// **'Reset to default'**
  String get aiConfigReset;

  /// aiConfigSaved
  ///
  /// In en, this message translates to:
  /// **'Pora-AI settings saved'**
  String get aiConfigSaved;

  /// aiConfigResetDone
  ///
  /// In en, this message translates to:
  /// **'Restored default Pora-AI settings'**
  String get aiConfigResetDone;

  /// aiConfigInfoTitle
  ///
  /// In en, this message translates to:
  /// **'How to connect your model'**
  String get aiConfigInfoTitle;

  /// aiConfigInfoBody
  ///
  /// In en, this message translates to:
  /// **'1. Create a free account at openrouter.ai.\n2. Open Keys and create a new API key, then paste it here.\n3. Browse openrouter.ai/models and copy a model id (for example openai/gpt-4o-mini or anthropic/claude-3.5-sonnet).\n4. Paste the id into the PORA-AI field. The Tips field is optional — leave it empty to reuse the app default model with your key.\n\nYour key is stored only on this device and is used solely for your Pora-AI requests.'**
  String get aiConfigInfoBody;

  /// aiConfigInfoClose
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get aiConfigInfoClose;

  /// supportEmptyError
  ///
  /// In en, this message translates to:
  /// **'Please write a message first'**
  String get supportEmptyError;

  /// supportSent
  ///
  /// In en, this message translates to:
  /// **'Message sent — we\'ll get back to you soon'**
  String get supportSent;

  /// supportFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn’t send the message'**
  String get supportFailed;

  /// Feedback kind chip: problem
  ///
  /// In en, this message translates to:
  /// **'Problem'**
  String get feedbackKindProblem;

  /// Feedback kind chip: idea
  ///
  /// In en, this message translates to:
  /// **'Idea'**
  String get feedbackKindIdea;

  /// Feedback kind chip: other
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get feedbackKindOther;

  /// Feedback field hint for a problem report
  ///
  /// In en, this message translates to:
  /// **'Describe what went wrong and the steps to reproduce it...'**
  String get feedbackHintProblem;

  /// Feedback field hint for a feature idea
  ///
  /// In en, this message translates to:
  /// **'Describe the feature you would like to see...'**
  String get feedbackHintIdea;

  /// supportSheetHint
  ///
  /// In en, this message translates to:
  /// **'Describe your issue or feedback...'**
  String get supportSheetHint;

  /// App shortcut: add item
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get shortcutAddItem;

  /// No description provided for @importantReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Buy {product}'**
  String importantReminderTitle(String product);

  /// No description provided for @importantReminderFrom.
  ///
  /// In en, this message translates to:
  /// **'from {user}'**
  String importantReminderFrom(String user);

  /// importantReminderBody
  ///
  /// In en, this message translates to:
  /// **'Mark as bought when done'**
  String get importantReminderBody;

  /// importantReminderMarkBought
  ///
  /// In en, this message translates to:
  /// **'Bought'**
  String get importantReminderMarkBought;

  /// liveActivityTestRow
  ///
  /// In en, this message translates to:
  /// **'Test Live Activity'**
  String get liveActivityTestRow;

  /// liveActivityTestSample
  ///
  /// In en, this message translates to:
  /// **'Milk'**
  String get liveActivityTestSample;

  /// listPickerTitle
  ///
  /// In en, this message translates to:
  /// **'Add to which list?'**
  String get listPickerTitle;

  /// listPickerEmpty
  ///
  /// In en, this message translates to:
  /// **'No lists yet — create one first'**
  String get listPickerEmpty;

  /// predictionsAdded
  ///
  /// In en, this message translates to:
  /// **'Added to list'**
  String get predictionsAdded;

  /// Lock-screen shopping trip: shown before the next item name, followed by a colon
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get tripNext;

  /// Android notification channel name for the ongoing shopping trip
  ///
  /// In en, this message translates to:
  /// **'Shopping trip'**
  String get tripChannel;

  /// shortcutOpenLists
  ///
  /// In en, this message translates to:
  /// **'Open lists'**
  String get shortcutOpenLists;

  /// shortcutOpenPora
  ///
  /// In en, this message translates to:
  /// **'Ask Pora-AI'**
  String get shortcutOpenPora;

  /// insightsPeriodDays
  ///
  /// In en, this message translates to:
  /// **'{days}d'**
  String insightsPeriodDays(int days);

  /// insightsStreakBest
  ///
  /// In en, this message translates to:
  /// **'Best streak: {days}'**
  String insightsStreakBest(int days);

  /// insightsStreakStart
  ///
  /// In en, this message translates to:
  /// **'Open Pora every day to build a streak'**
  String get insightsStreakStart;

  /// insightsKpiAdded
  ///
  /// In en, this message translates to:
  /// **'added'**
  String get insightsKpiAdded;

  /// insightsKpiBought
  ///
  /// In en, this message translates to:
  /// **'bought'**
  String get insightsKpiBought;

  /// insightsKpiCompletion
  ///
  /// In en, this message translates to:
  /// **'of added got bought'**
  String get insightsKpiCompletion;

  /// insightsKpiActiveDays
  ///
  /// In en, this message translates to:
  /// **'active days'**
  String get insightsKpiActiveDays;

  /// insightsKpiMinutes
  ///
  /// In en, this message translates to:
  /// **'minutes in app'**
  String get insightsKpiMinutes;

  /// insightsKpiSessions
  ///
  /// In en, this message translates to:
  /// **'sessions'**
  String get insightsKpiSessions;

  /// insightsAvgSession
  ///
  /// In en, this message translates to:
  /// **'≈{minutes} min per session'**
  String insightsAvgSession(String minutes);

  /// insightsActivityTitle
  ///
  /// In en, this message translates to:
  /// **'Added and bought'**
  String get insightsActivityTitle;

  /// insightsActivityEmpty
  ///
  /// In en, this message translates to:
  /// **'No activity in this period yet'**
  String get insightsActivityEmpty;

  /// insightsHeatmapTitle
  ///
  /// In en, this message translates to:
  /// **'Activity · last 4 weeks'**
  String get insightsHeatmapTitle;

  /// insightsLess
  ///
  /// In en, this message translates to:
  /// **'less'**
  String get insightsLess;

  /// insightsMore
  ///
  /// In en, this message translates to:
  /// **'more'**
  String get insightsMore;

  /// insightsRhythmTitle
  ///
  /// In en, this message translates to:
  /// **'Your rhythm'**
  String get insightsRhythmTitle;

  /// insightsPartMorning
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get insightsPartMorning;

  /// insightsPartAfternoon
  ///
  /// In en, this message translates to:
  /// **'Afternoon'**
  String get insightsPartAfternoon;

  /// insightsPartEvening
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get insightsPartEvening;

  /// insightsPartNight
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get insightsPartNight;

  /// insightsPeakMorning
  ///
  /// In en, this message translates to:
  /// **'You\'re most active in the morning'**
  String get insightsPeakMorning;

  /// insightsPeakAfternoon
  ///
  /// In en, this message translates to:
  /// **'You\'re most active in the afternoon'**
  String get insightsPeakAfternoon;

  /// insightsPeakEvening
  ///
  /// In en, this message translates to:
  /// **'You\'re most active in the evening'**
  String get insightsPeakEvening;

  /// insightsPeakNight
  ///
  /// In en, this message translates to:
  /// **'You\'re most active at night'**
  String get insightsPeakNight;

  /// insightsPeakWeekday
  ///
  /// In en, this message translates to:
  /// **'Busiest day — {day}'**
  String insightsPeakWeekday(String day);

  /// insightsCategoriesTitle
  ///
  /// In en, this message translates to:
  /// **'What you add'**
  String get insightsCategoriesTitle;

  /// insightsDueSoonTitle
  ///
  /// In en, this message translates to:
  /// **'Time to restock'**
  String get insightsDueSoonTitle;

  /// insightsDueNow
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get insightsDueNow;

  /// insightsDueInDays
  ///
  /// In en, this message translates to:
  /// **'in ~{days}d'**
  String insightsDueInDays(int days);

  /// insightsTopBoughtTitle
  ///
  /// In en, this message translates to:
  /// **'Bought most this period'**
  String get insightsTopBoughtTitle;

  /// insightsEngagementTitle
  ///
  /// In en, this message translates to:
  /// **'How you use Pora'**
  String get insightsEngagementTitle;

  /// insightsKpiListsOpened
  ///
  /// In en, this message translates to:
  /// **'lists opened'**
  String get insightsKpiListsOpened;

  /// insightsKpiListsCreated
  ///
  /// In en, this message translates to:
  /// **'lists created'**
  String get insightsKpiListsCreated;

  /// insightsKpiRecipes
  ///
  /// In en, this message translates to:
  /// **'recipes imported'**
  String get insightsKpiRecipes;

  /// insightsKpiAi
  ///
  /// In en, this message translates to:
  /// **'messages to Pora'**
  String get insightsKpiAi;

  /// insightsKpiDeleted
  ///
  /// In en, this message translates to:
  /// **'items deleted'**
  String get insightsKpiDeleted;

  /// insightsAllTimeTitle
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get insightsAllTimeTitle;

  /// insightsKpiReminders
  ///
  /// In en, this message translates to:
  /// **'with reminders'**
  String get insightsKpiReminders;

  /// insightsKpiUrgent
  ///
  /// In en, this message translates to:
  /// **'urgent'**
  String get insightsKpiUrgent;

  /// insightsLocalNote
  ///
  /// In en, this message translates to:
  /// **'Usage stats on this screen are calculated on your device'**
  String get insightsLocalNote;

  /// insightsNoUsageYet
  ///
  /// In en, this message translates to:
  /// **'Stats will appear as you use Pora'**
  String get insightsNoUsageYet;

  /// settingsDeleteAccount
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get settingsDeleteAccount;

  /// deleteAccountTitle
  ///
  /// In en, this message translates to:
  /// **'Delete account?'**
  String get deleteAccountTitle;

  /// deleteAccountBody
  ///
  /// In en, this message translates to:
  /// **'You’ll be signed out on all devices right away, and after 7 days your profile, personal lists and usage data will be permanently deleted. To cancel, sign in within those 7 days. Shared family lists stay with the family; if you own a family, it passes to its longest-standing member. Google Play subscription renewal will be turned off.'**
  String get deleteAccountBody;

  /// No description provided for @deleteAccountConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Really delete your account?'**
  String get deleteAccountConfirmTitle;

  /// No description provided for @deleteAccountConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'After 7 days the account and its data can’t be restored.'**
  String get deleteAccountConfirmBody;

  /// No description provided for @deleteAccountScheduled.
  ///
  /// In en, this message translates to:
  /// **'Your account will be deleted in 7 days. Sign in again to cancel'**
  String get deleteAccountScheduled;

  /// deleteAccountFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn’t delete the account'**
  String get deleteAccountFailed;

  /// chatReportAi
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get chatReportAi;

  /// chatReportSent
  ///
  /// In en, this message translates to:
  /// **'Thanks — we\'ll review this answer.'**
  String get chatReportSent;

  /// chatReportFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn’t send the report'**
  String get chatReportFailed;

  /// aiDisclaimer
  ///
  /// In en, this message translates to:
  /// **'Pora AI can make mistakes. Check important information.'**
  String get aiDisclaimer;

  /// groupLeaveTitle
  ///
  /// In en, this message translates to:
  /// **'Leave this list? Others keep it.'**
  String get groupLeaveTitle;

  /// groupDeleteOwnerOnly
  ///
  /// In en, this message translates to:
  /// **'Only the owner can delete this list'**
  String get groupDeleteOwnerOnly;

  /// groupDeleteFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn’t delete the list'**
  String get groupDeleteFailed;

  /// groupLeaveFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn’t leave the list'**
  String get groupLeaveFailed;

  /// Empty state title of a list without products
  ///
  /// In en, this message translates to:
  /// **'No products yet'**
  String get listNoProductsTitle;

  /// Empty state subtitle of a list without products
  ///
  /// In en, this message translates to:
  /// **'Type what to buy below'**
  String get listNoProductsSubtitle;

  /// Display label of stored unit 'шт'
  ///
  /// In en, this message translates to:
  /// **'pcs'**
  String get unitPcs;

  /// Display label of stored unit 'г'
  ///
  /// In en, this message translates to:
  /// **'g'**
  String get unitG;

  /// Display label of stored unit 'кг'
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get unitKg;

  /// Display label of stored unit 'мл'
  ///
  /// In en, this message translates to:
  /// **'ml'**
  String get unitMl;

  /// Display label of stored unit 'л'
  ///
  /// In en, this message translates to:
  /// **'l'**
  String get unitL;

  /// Display label of stored unit 'уп'
  ///
  /// In en, this message translates to:
  /// **'pack'**
  String get unitPack;

  /// Display label of stored section 'Овощи и фрукты'
  ///
  /// In en, this message translates to:
  /// **'Fruit & vegetables'**
  String get sectionProduce;

  /// Display label of stored section 'Молочное'
  ///
  /// In en, this message translates to:
  /// **'Dairy'**
  String get sectionDairy;

  /// Display label of stored section 'Мясо и рыба'
  ///
  /// In en, this message translates to:
  /// **'Meat & fish'**
  String get sectionMeat;

  /// Display label of stored section 'Бакалея'
  ///
  /// In en, this message translates to:
  /// **'Pantry'**
  String get sectionPantry;

  /// Display label of stored section 'Напитки'
  ///
  /// In en, this message translates to:
  /// **'Drinks'**
  String get sectionDrinks;

  /// Display label of stored section 'Хлеб'
  ///
  /// In en, this message translates to:
  /// **'Bread'**
  String get sectionBread;

  /// Display label of stored section 'Разное'
  ///
  /// In en, this message translates to:
  /// **'Miscellaneous'**
  String get sectionMisc;

  /// Display label of server section 'Прочее' (items without a section)
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get sectionOther;

  /// Prediction card meta when the cycle length is unknown
  ///
  /// In en, this message translates to:
  /// **'Bought regularly'**
  String get predictionBoughtRegularly;

  /// Product was bought today (prediction card)
  ///
  /// In en, this message translates to:
  /// **'bought today'**
  String get predictionBoughtToday;

  /// Product was bought yesterday (prediction card)
  ///
  /// In en, this message translates to:
  /// **'bought yesterday'**
  String get predictionBoughtYesterday;

  /// Days since the product was last bought, 2+ (prediction card)
  ///
  /// In en, this message translates to:
  /// **'{days, plural, one{bought {days} day ago} other{bought {days} days ago}}'**
  String predictionBoughtDaysAgo(int days);

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Lists'**
  String get homeTitle;

  /// No description provided for @itemsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} left'**
  String itemsLeft(int count);

  /// No description provided for @allBought.
  ///
  /// In en, this message translates to:
  /// **'All bought'**
  String get allBought;

  /// No description provided for @listEmpty.
  ///
  /// In en, this message translates to:
  /// **'Empty'**
  String get listEmpty;

  /// No description provided for @haveInviteCode.
  ///
  /// In en, this message translates to:
  /// **'I have an invite code'**
  String get haveInviteCode;

  /// No description provided for @sharedList.
  ///
  /// In en, this message translates to:
  /// **'Shared list'**
  String get sharedList;

  /// No description provided for @sharedListHint.
  ///
  /// In en, this message translates to:
  /// **'You can invite other people'**
  String get sharedListHint;

  /// No description provided for @quickAddHint.
  ///
  /// In en, this message translates to:
  /// **'Milk 2 l, bread'**
  String get quickAddHint;

  /// No description provided for @quickAddFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t add it'**
  String get quickAddFailed;

  /// No description provided for @changeFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save'**
  String get changeFailed;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @editItem.
  ///
  /// In en, this message translates to:
  /// **'Edit: {name}'**
  String editItem(String name);

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @addFromRecipe.
  ///
  /// In en, this message translates to:
  /// **'Add from a recipe'**
  String get addFromRecipe;

  /// No description provided for @deleteList.
  ///
  /// In en, this message translates to:
  /// **'Delete list'**
  String get deleteList;

  /// No description provided for @leaveList.
  ///
  /// In en, this message translates to:
  /// **'Leave list'**
  String get leaveList;

  /// No description provided for @shopMode.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get shopMode;

  /// No description provided for @shopTaken.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get shopTaken;

  /// No description provided for @shopLater.
  ///
  /// In en, this message translates to:
  /// **'Later, {name} first'**
  String shopLater(String name);

  /// No description provided for @shopUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo: {name}'**
  String shopUndo(String name);

  /// No description provided for @shopBack.
  ///
  /// In en, this message translates to:
  /// **'Back to the list'**
  String get shopBack;

  /// No description provided for @callFamily.
  ///
  /// In en, this message translates to:
  /// **'Ask the family'**
  String get callFamily;

  /// No description provided for @callFamilySent.
  ///
  /// In en, this message translates to:
  /// **'Your family has been notified'**
  String get callFamilySent;

  /// No description provided for @callFamilyNobody.
  ///
  /// In en, this message translates to:
  /// **'No one in the family has notifications on'**
  String get callFamilyNobody;

  /// No description provided for @callFamilyRecent.
  ///
  /// In en, this message translates to:
  /// **'Your family already knows'**
  String get callFamilyRecent;

  /// No description provided for @callFamilyFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not notify the family'**
  String get callFamilyFailed;

  /// No description provided for @shopAdded.
  ///
  /// In en, this message translates to:
  /// **'Added: {names}'**
  String shopAdded(String names);

  /// No description provided for @itemSetsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a set'**
  String get itemSetsAdd;

  /// No description provided for @itemSetsSave.
  ///
  /// In en, this message translates to:
  /// **'Save as a set'**
  String get itemSetsSave;

  /// No description provided for @itemSetsTitle.
  ///
  /// In en, this message translates to:
  /// **'Sets'**
  String get itemSetsTitle;

  /// No description provided for @itemSetsMine.
  ///
  /// In en, this message translates to:
  /// **'My sets'**
  String get itemSetsMine;

  /// No description provided for @itemSetsBuiltin.
  ///
  /// In en, this message translates to:
  /// **'Ready-made sets'**
  String get itemSetsBuiltin;

  /// No description provided for @itemSetsPersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get itemSetsPersonal;

  /// No description provided for @itemSetsAlready.
  ///
  /// In en, this message translates to:
  /// **'Already in the list'**
  String get itemSetsAlready;

  /// No description provided for @itemSetsAddCount.
  ///
  /// In en, this message translates to:
  /// **'Add {count}'**
  String itemSetsAddCount(int count);

  /// No description provided for @itemSetsAdded.
  ///
  /// In en, this message translates to:
  /// **'Items added: {count}'**
  String itemSetsAdded(int count);

  /// No description provided for @itemSetsName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get itemSetsName;

  /// No description provided for @itemSetsItems.
  ///
  /// In en, this message translates to:
  /// **'Items, separated by commas'**
  String get itemSetsItems;

  /// No description provided for @itemSetsSaveAction.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get itemSetsSaveAction;

  /// No description provided for @itemSetsEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get itemSetsEdit;

  /// No description provided for @itemSetsDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get itemSetsDelete;

  /// No description provided for @itemSetsDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete the set “{name}”?'**
  String itemSetsDeleteConfirm(String name);

  /// No description provided for @itemSetsLimit.
  ///
  /// In en, this message translates to:
  /// **'You already have 50 sets: delete the ones you don’t need'**
  String get itemSetsLimit;

  /// No description provided for @itemSetsSaved.
  ///
  /// In en, this message translates to:
  /// **'Set saved'**
  String get itemSetsSaved;

  /// No description provided for @itemSetsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No sets of your own yet'**
  String get itemSetsEmpty;

  /// No description provided for @itemSetsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load your sets'**
  String get itemSetsLoadFailed;

  /// No description provided for @setBbqName.
  ///
  /// In en, this message translates to:
  /// **'Barbecue'**
  String get setBbqName;

  /// No description provided for @setBbqItems.
  ///
  /// In en, this message translates to:
  /// **'Meat 1 kg, Onions 500 g, Charcoal 1 pack, Ketchup, Flatbread, Vegetables'**
  String get setBbqItems;

  /// No description provided for @setBreakfastName.
  ///
  /// In en, this message translates to:
  /// **'Breakfasts for the week'**
  String get setBreakfastName;

  /// No description provided for @setBreakfastItems.
  ///
  /// In en, this message translates to:
  /// **'Eggs 10 pcs, Milk 2 l, Bread, Cheese, Cottage cheese, Fruit'**
  String get setBreakfastItems;

  /// No description provided for @setCleaningName.
  ///
  /// In en, this message translates to:
  /// **'Cleaning'**
  String get setCleaningName;

  /// No description provided for @setCleaningItems.
  ///
  /// In en, this message translates to:
  /// **'Dish soap, Sponges 1 pack, Bin bags 1 pack, Paper towels, Floor cleaner'**
  String get setCleaningItems;

  /// No description provided for @setBakingName.
  ///
  /// In en, this message translates to:
  /// **'Baking'**
  String get setBakingName;

  /// No description provided for @setBakingItems.
  ///
  /// In en, this message translates to:
  /// **'Flour 1 kg, Sugar 1 kg, Eggs 10 pcs, Butter, Baking powder'**
  String get setBakingItems;

  /// No description provided for @setTripName.
  ///
  /// In en, this message translates to:
  /// **'For the road'**
  String get setTripName;

  /// No description provided for @setTripItems.
  ///
  /// In en, this message translates to:
  /// **'Water 2 l, Sandwiches, Fruit, Wet wipes, Snacks'**
  String get setTripItems;

  /// No description provided for @joinListTitle.
  ///
  /// In en, this message translates to:
  /// **'Invite code'**
  String get joinListTitle;

  /// No description provided for @joinListHint.
  ///
  /// In en, this message translates to:
  /// **'The person inviting you finds it in the list menu under “Invite”.'**
  String get joinListHint;

  /// No description provided for @joinListFailed.
  ///
  /// In en, this message translates to:
  /// **'That invitation code didn’t work'**
  String get joinListFailed;

  /// No description provided for @loadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your lists'**
  String get loadFailed;

  /// No description provided for @itemRemind.
  ///
  /// In en, this message translates to:
  /// **'Remind me'**
  String get itemRemind;

  /// No description provided for @notifyAboutItem.
  ///
  /// In en, this message translates to:
  /// **'Remind others'**
  String get notifyAboutItem;

  /// Home screen widget without lists
  ///
  /// In en, this message translates to:
  /// **'No lists yet'**
  String get homeWidgetEmpty;

  /// No description provided for @premiumTitle.
  ///
  /// In en, this message translates to:
  /// **'Pora Premium'**
  String get premiumTitle;

  /// No description provided for @premiumHeadline.
  ///
  /// In en, this message translates to:
  /// **'More help with your shopping'**
  String get premiumHeadline;

  /// No description provided for @premiumActive.
  ///
  /// In en, this message translates to:
  /// **'Premium is active'**
  String get premiumActive;

  /// No description provided for @premiumSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'AI Pora and unlimited lists'**
  String get premiumSettingsSubtitle;

  /// No description provided for @premiumFeatureAi.
  ///
  /// In en, this message translates to:
  /// **'AI Pora'**
  String get premiumFeatureAi;

  /// No description provided for @premiumFeatureAiSub.
  ///
  /// In en, this message translates to:
  /// **'Chat and personal tips'**
  String get premiumFeatureAiSub;

  /// No description provided for @premiumFeatureLists.
  ///
  /// In en, this message translates to:
  /// **'Unlimited lists'**
  String get premiumFeatureLists;

  /// No description provided for @premiumListsUsage.
  ///
  /// In en, this message translates to:
  /// **'{used} of {limit} free lists used'**
  String premiumListsUsage(int used, int limit);

  /// No description provided for @premiumFeatureRecipes.
  ///
  /// In en, this message translates to:
  /// **'Recipe import'**
  String get premiumFeatureRecipes;

  /// No description provided for @premiumFeatureRecipesSub.
  ///
  /// In en, this message translates to:
  /// **'Ingredients from a link go on your list, and AI tidies and translates them'**
  String get premiumFeatureRecipesSub;

  /// No description provided for @premiumSubscribe.
  ///
  /// In en, this message translates to:
  /// **'Subscribe'**
  String get premiumSubscribe;

  /// No description provided for @premiumTryFree.
  ///
  /// In en, this message translates to:
  /// **'Try for free'**
  String get premiumTryFree;

  /// No description provided for @premiumTrial.
  ///
  /// In en, this message translates to:
  /// **'Free trial: {period}'**
  String premiumTrial(String period);

  /// No description provided for @premiumTerms.
  ///
  /// In en, this message translates to:
  /// **'{price}. The subscription renews automatically until you cancel it in Google Play.'**
  String premiumTerms(String price);

  /// No description provided for @premiumTermsTrial.
  ///
  /// In en, this message translates to:
  /// **'Free trial: {trial}, then {price}. The subscription renews automatically. Cancel in Google Play before the trial ends and you won’t be charged.'**
  String premiumTermsTrial(String trial, String price);

  /// No description provided for @premiumRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get premiumRestore;

  /// No description provided for @premiumManage.
  ///
  /// In en, this message translates to:
  /// **'Manage in Google Play'**
  String get premiumManage;

  /// No description provided for @premiumRenewsOn.
  ///
  /// In en, this message translates to:
  /// **'Renews on {date}'**
  String premiumRenewsOn(String date);

  /// No description provided for @premiumActiveUntil.
  ///
  /// In en, this message translates to:
  /// **'Active until {date}'**
  String premiumActiveUntil(String date);

  /// No description provided for @premiumPaymentProblem.
  ///
  /// In en, this message translates to:
  /// **'Payment problem'**
  String get premiumPaymentProblem;

  /// No description provided for @premiumPaymentProblemSub.
  ///
  /// In en, this message translates to:
  /// **'Update your payment method in Google Play to keep Premium'**
  String get premiumPaymentProblemSub;

  /// No description provided for @premiumUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions aren’t available on this device yet'**
  String get premiumUnavailable;

  /// No description provided for @premiumPlansFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load prices from Google Play'**
  String get premiumPlansFailed;

  /// No description provided for @premiumNoticeActivated.
  ///
  /// In en, this message translates to:
  /// **'Premium is on. Enjoy!'**
  String get premiumNoticeActivated;

  /// No description provided for @premiumNoticePending.
  ///
  /// In en, this message translates to:
  /// **'Payment is being processed. Premium will turn on after it goes through'**
  String get premiumNoticePending;

  /// No description provided for @premiumNoticeDelayed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t confirm the purchase yet. Premium will turn on once the connection is back'**
  String get premiumNoticeDelayed;

  /// No description provided for @premiumNoticeOtherAccount.
  ///
  /// In en, this message translates to:
  /// **'This subscription is linked to another Pora account'**
  String get premiumNoticeOtherAccount;

  /// No description provided for @premiumNoticeNothing.
  ///
  /// In en, this message translates to:
  /// **'No active subscription found'**
  String get premiumNoticeNothing;

  /// No description provided for @premiumNoticeFailed.
  ///
  /// In en, this message translates to:
  /// **'The purchase didn’t go through. Try again'**
  String get premiumNoticeFailed;

  /// No description provided for @premiumFeatureWeekMenu.
  ///
  /// In en, this message translates to:
  /// **'Weekly menu'**
  String get premiumFeatureWeekMenu;

  /// No description provided for @premiumFeatureWeekMenuSub.
  ///
  /// In en, this message translates to:
  /// **'AI plans the meals and what to buy for them'**
  String get premiumFeatureWeekMenuSub;

  /// No description provided for @premiumFreeKept.
  ///
  /// In en, this message translates to:
  /// **'Without a subscription you keep shared family lists, shop mode and sync across devices.'**
  String get premiumFreeKept;

  /// No description provided for @premiumHowTitle.
  ///
  /// In en, this message translates to:
  /// **'How the subscription works'**
  String get premiumHowTitle;

  /// No description provided for @premiumHowCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel anytime'**
  String get premiumHowCancel;

  /// No description provided for @premiumHowCancelSub.
  ///
  /// In en, this message translates to:
  /// **'In Google Play. Premium stays on until the end of the paid period'**
  String get premiumHowCancelSub;

  /// No description provided for @premiumHowAccount.
  ///
  /// In en, this message translates to:
  /// **'Linked to your Pora account'**
  String get premiumHowAccount;

  /// No description provided for @premiumHowAccountSub.
  ///
  /// In en, this message translates to:
  /// **'Sign in on a new device and Premium turns on by itself'**
  String get premiumHowAccountSub;

  /// No description provided for @premiumHowPersonal.
  ///
  /// In en, this message translates to:
  /// **'Premium for you or your family'**
  String get premiumHowPersonal;

  /// No description provided for @premiumHowPersonalSub.
  ///
  /// In en, this message translates to:
  /// **'The family plan also covers the members of your family. Shared lists stay free for everyone on any plan'**
  String get premiumHowPersonalSub;

  /// No description provided for @periodDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{day} other{{count} days}}'**
  String periodDays(int count);

  /// No description provided for @periodMonths.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{month} other{{count} months}}'**
  String periodMonths(int count);

  /// No description provided for @periodYears.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{year} other{{count} years}}'**
  String periodYears(int count);

  /// No description provided for @weekMenuTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly menu'**
  String get weekMenuTitle;

  /// No description provided for @weekMenuCuisine.
  ///
  /// In en, this message translates to:
  /// **'Cuisine'**
  String get weekMenuCuisine;

  /// No description provided for @weekMenuCuisineHint.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get weekMenuCuisineHint;

  /// No description provided for @weekMenuWishes.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get weekMenuWishes;

  /// No description provided for @weekMenuWishesHint.
  ///
  /// In en, this message translates to:
  /// **'For example, no fish, quick'**
  String get weekMenuWishesHint;

  /// No description provided for @weekMenuPeople.
  ///
  /// In en, this message translates to:
  /// **'Servings'**
  String get weekMenuPeople;

  /// No description provided for @weekMenuGenerate.
  ///
  /// In en, this message translates to:
  /// **'Create menu'**
  String get weekMenuGenerate;

  /// No description provided for @weekMenuContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get weekMenuContinue;

  /// No description provided for @weekMenuFailed.
  ///
  /// In en, this message translates to:
  /// **'The menu isn’t complete'**
  String get weekMenuFailed;

  /// No description provided for @weekMenuPortion.
  ///
  /// In en, this message translates to:
  /// **'Portion {size}'**
  String weekMenuPortion(String size);

  /// No description provided for @weekMenuToBuy.
  ///
  /// In en, this message translates to:
  /// **'To buy'**
  String get weekMenuToBuy;

  /// No description provided for @weekMenuHave.
  ///
  /// In en, this message translates to:
  /// **'Already bought or on a list'**
  String get weekMenuHave;

  /// No description provided for @weekMenuDishes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 dish} other{{count} dishes}}'**
  String weekMenuDishes(int count);

  /// No description provided for @mealBreakfast.
  ///
  /// In en, this message translates to:
  /// **'Breakfast'**
  String get mealBreakfast;

  /// No description provided for @mealLunch.
  ///
  /// In en, this message translates to:
  /// **'Lunch'**
  String get mealLunch;

  /// No description provided for @mealDinner.
  ///
  /// In en, this message translates to:
  /// **'Dinner'**
  String get mealDinner;

  /// No description provided for @listActionsApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get listActionsApply;

  /// No description provided for @listActionsCreate.
  ///
  /// In en, this message translates to:
  /// **'New list: {name}'**
  String listActionsCreate(String name);

  /// No description provided for @listActionsBought.
  ///
  /// In en, this message translates to:
  /// **'Bought: {name}'**
  String listActionsBought(String name);

  /// No description provided for @listActionsNotBought.
  ///
  /// In en, this message translates to:
  /// **'Buy again: {name}'**
  String listActionsNotBought(String name);

  /// No description provided for @listActionsDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete: {name}'**
  String listActionsDelete(String name);

  /// exitConfirmTitle
  ///
  /// In en, this message translates to:
  /// **'Exit Pora?'**
  String get exitConfirmTitle;

  /// exitConfirmAction
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get exitConfirmAction;

  /// askBeforeExit
  ///
  /// In en, this message translates to:
  /// **'Ask before exiting'**
  String get askBeforeExit;

  /// Settings switch: interface sounds
  ///
  /// In en, this message translates to:
  /// **'Sounds'**
  String get settingsSounds;

  /// Settings switch: vibration feedback
  ///
  /// In en, this message translates to:
  /// **'Vibration'**
  String get settingsHaptics;

  /// No description provided for @hintsNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get hintsNext;

  /// No description provided for @hintsDone.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get hintsDone;

  /// No description provided for @hintsSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get hintsSkip;

  /// No description provided for @hintsStep.
  ///
  /// In en, this message translates to:
  /// **'{current} / {total}'**
  String hintsStep(int current, int total);

  /// No description provided for @hintHomeNewListTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a list'**
  String get hintHomeNewListTitle;

  /// No description provided for @hintHomeNewListBody.
  ///
  /// In en, this message translates to:
  /// **'Keep separate lists for groceries, the household or a party. You can share any of them with your family.'**
  String get hintHomeNewListBody;

  /// No description provided for @hintHomeListTitle.
  ///
  /// In en, this message translates to:
  /// **'Your list'**
  String get hintHomeListTitle;

  /// No description provided for @hintHomeListBody.
  ///
  /// In en, this message translates to:
  /// **'Tap to open it. The pictures show what is left to buy. The three-dot menu lets you invite family or delete the list.'**
  String get hintHomeListBody;

  /// No description provided for @hintHomeBellTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get hintHomeBellTitle;

  /// No description provided for @hintHomeBellBody.
  ///
  /// In en, this message translates to:
  /// **'Reminders and news about your lists and family collect here.'**
  String get hintHomeBellBody;

  /// No description provided for @hintListAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add products'**
  String get hintListAddTitle;

  /// No description provided for @hintListAddBody.
  ///
  /// In en, this message translates to:
  /// **'Type what to buy and press Enter. Separate several products with commas: milk 2 l, bread.'**
  String get hintListAddBody;

  /// No description provided for @hintListTileTitle.
  ///
  /// In en, this message translates to:
  /// **'Mark as bought'**
  String get hintListTileTitle;

  /// No description provided for @hintListTileBody.
  ///
  /// In en, this message translates to:
  /// **'Tap a product once it is in your cart, tap again to bring it back. Long-press to edit it.'**
  String get hintListTileBody;

  /// No description provided for @hintListShopTitle.
  ///
  /// In en, this message translates to:
  /// **'In the shop'**
  String get hintListShopTitle;

  /// No description provided for @hintListShopBody.
  ///
  /// In en, this message translates to:
  /// **'Shows one product at a time with one big button, so you can tick things off with one hand.'**
  String get hintListShopBody;

  /// No description provided for @hintListMoreTitle.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get hintListMoreTitle;

  /// No description provided for @hintListMoreBody.
  ///
  /// In en, this message translates to:
  /// **'Search the list, use product sets or invite your family.'**
  String get hintListMoreBody;

  /// No description provided for @hintListRecipeTitle.
  ///
  /// In en, this message translates to:
  /// **'Products from a recipe'**
  String get hintListRecipeTitle;

  /// No description provided for @hintListRecipeBody.
  ///
  /// In en, this message translates to:
  /// **'Paste a recipe link and its ingredients go on the list. Part of Premium.'**
  String get hintListRecipeBody;

  /// No description provided for @hintShopTakeTitle.
  ///
  /// In en, this message translates to:
  /// **'Got the product?'**
  String get hintShopTakeTitle;

  /// No description provided for @hintShopTakeBody.
  ///
  /// In en, this message translates to:
  /// **'Tap “Got it” and the next one appears. If that was a mistake, bring it back with the button that appears above. The screen stays on the whole time.'**
  String get hintShopTakeBody;

  /// No description provided for @hintShopLaterTitle.
  ///
  /// In en, this message translates to:
  /// **'Not at that shelf yet?'**
  String get hintShopLaterTitle;

  /// No description provided for @hintShopLaterBody.
  ///
  /// In en, this message translates to:
  /// **'Put the product off: it moves to the end and the next one appears.'**
  String get hintShopLaterBody;

  /// No description provided for @hintPoraSoonTitle.
  ///
  /// In en, this message translates to:
  /// **'What is running out'**
  String get hintPoraSoonTitle;

  /// No description provided for @hintPoraSoonBody.
  ///
  /// In en, this message translates to:
  /// **'Pora notices how often you buy products and tells you when it is time to buy them again. Suggestions appear after a few purchases.'**
  String get hintPoraSoonBody;

  /// No description provided for @hintPoraInsightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get hintPoraInsightsTitle;

  /// No description provided for @hintPoraInsightsBody.
  ///
  /// In en, this message translates to:
  /// **'See what you buy most and how often. Not included in every Premium plan.'**
  String get hintPoraInsightsBody;

  /// No description provided for @hintPoraChatTitle.
  ///
  /// In en, this message translates to:
  /// **'Assistant'**
  String get hintPoraChatTitle;

  /// No description provided for @hintPoraChatBody.
  ///
  /// In en, this message translates to:
  /// **'It suggests what to cook and adds the products to a list. It can be wrong, so check anything important. Part of Premium.'**
  String get hintPoraChatBody;

  /// No description provided for @hintPoraMenuTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly menu'**
  String get hintPoraMenuTitle;

  /// No description provided for @hintPoraMenuBody.
  ///
  /// In en, this message translates to:
  /// **'Pora plans a menu for seven days and adds the missing products to a list. Not included in every Premium plan.'**
  String get hintPoraMenuBody;

  /// No description provided for @helpTitle.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get helpTitle;

  /// No description provided for @helpReplayHints.
  ///
  /// In en, this message translates to:
  /// **'Show hints again'**
  String get helpReplayHints;

  /// No description provided for @helpReplayHintsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'In lists, shop mode and the Pora tab'**
  String get helpReplayHintsSubtitle;

  /// No description provided for @helpReplayHintsDone.
  ///
  /// In en, this message translates to:
  /// **'Hints will show the next time you open these screens'**
  String get helpReplayHintsDone;

  /// No description provided for @helpFaqTitle.
  ///
  /// In en, this message translates to:
  /// **'Questions and answers'**
  String get helpFaqTitle;

  /// No description provided for @helpFaqAddManyQ.
  ///
  /// In en, this message translates to:
  /// **'How do I add several products at once?'**
  String get helpFaqAddManyQ;

  /// No description provided for @helpFaqAddManyA.
  ///
  /// In en, this message translates to:
  /// **'Type them on one line separated by commas, for example: milk 2 l, bread, eggs 10. Quantities and units are picked up automatically.'**
  String get helpFaqAddManyA;

  /// No description provided for @helpFaqBoughtQ.
  ///
  /// In en, this message translates to:
  /// **'How do I mark a product as bought?'**
  String get helpFaqBoughtQ;

  /// No description provided for @helpFaqBoughtA.
  ///
  /// In en, this message translates to:
  /// **'Tap its tile in the list. Tap again to bring it back. To change the quantity or other details, long-press the tile.'**
  String get helpFaqBoughtA;

  /// No description provided for @helpFaqShareQ.
  ///
  /// In en, this message translates to:
  /// **'How do I share a list with my family?'**
  String get helpFaqShareQ;

  /// No description provided for @helpFaqShareA.
  ///
  /// In en, this message translates to:
  /// **'Open the list, tap the three-dot menu and choose Invite. Send the code or link to your family. To join someone else\'s list, tap \"I have an invite code\" on the lists screen.'**
  String get helpFaqShareA;

  /// No description provided for @helpFaqShopModeQ.
  ///
  /// In en, this message translates to:
  /// **'What is the Shop mode?'**
  String get helpFaqShopModeQ;

  /// No description provided for @helpFaqShopModeA.
  ///
  /// In en, this message translates to:
  /// **'A view for the store: one product on the screen and one big button to tick it off. Open it with the Shop button inside a list.'**
  String get helpFaqShopModeA;

  /// No description provided for @helpFaqPoraQ.
  ///
  /// In en, this message translates to:
  /// **'What does the Pora tab show?'**
  String get helpFaqPoraQ;

  /// No description provided for @helpFaqPoraA.
  ///
  /// In en, this message translates to:
  /// **'Products that are running out soon, based on how often you buy them. Add any of them to a list in one tap.'**
  String get helpFaqPoraA;

  /// No description provided for @helpFaqRecipeQ.
  ///
  /// In en, this message translates to:
  /// **'How do I add products from a recipe?'**
  String get helpFaqRecipeQ;

  /// No description provided for @helpFaqRecipeA.
  ///
  /// In en, this message translates to:
  /// **'Open a list, tap “Add from a recipe”, paste the link and tap “Parse”. Untick what you already have at home and add the rest. On Android you can share a link to Pora from your browser: it is filled in when you open the import. Recipe import is part of Premium.'**
  String get helpFaqRecipeA;

  /// No description provided for @helpFaqPremiumQ.
  ///
  /// In en, this message translates to:
  /// **'What is free and what is in Premium?'**
  String get helpFaqPremiumQ;

  /// No description provided for @helpFaqPremiumA.
  ///
  /// In en, this message translates to:
  /// **'Free: family lists, reminders, shop mode and sync across devices. Premium: unlimited lists, recipe import and the assistant. The weekly menu and insights are not included in every plan.'**
  String get helpFaqPremiumA;

  /// No description provided for @helpFaqBoughtGoneQ.
  ///
  /// In en, this message translates to:
  /// **'Where do bought products go?'**
  String get helpFaqBoughtGoneQ;

  /// No description provided for @helpFaqBoughtGoneA.
  ///
  /// In en, this message translates to:
  /// **'About a day after you buy them they disappear from the list on their own. Products with a repeating reminder stay and return to the shopping list.'**
  String get helpFaqBoughtGoneA;

  /// No description provided for @helpFaqSetsQ.
  ///
  /// In en, this message translates to:
  /// **'How do I quickly add the same products again?'**
  String get helpFaqSetsQ;

  /// No description provided for @helpFaqSetsA.
  ///
  /// In en, this message translates to:
  /// **'Save them as a set: open the list, tap the three-dot menu and choose “Save as a set”. Then add them all at once with “Add a set”.'**
  String get helpFaqSetsA;

  /// No description provided for @helpFaqOfflineQ.
  ///
  /// In en, this message translates to:
  /// **'Does Pora work offline?'**
  String get helpFaqOfflineQ;

  /// No description provided for @helpFaqOfflineA.
  ///
  /// In en, this message translates to:
  /// **'Lists you have already opened stay visible without a connection. You can tick, edit and delete products: the changes are sent once you are back online. Adding a new product needs a connection.'**
  String get helpFaqOfflineA;

  /// No description provided for @helpFaqDeleteAccountQ.
  ///
  /// In en, this message translates to:
  /// **'How do I delete my account?'**
  String get helpFaqDeleteAccountQ;

  /// No description provided for @helpFaqDeleteAccountA.
  ///
  /// In en, this message translates to:
  /// **'Open the Profile tab and tap Delete account at the bottom. Your data is deleted after 7 days. Sign in before then to cancel.'**
  String get helpFaqDeleteAccountA;

  /// No description provided for @authPasswordSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in with login and password'**
  String get authPasswordSignIn;

  /// No description provided for @passwordSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Login and password'**
  String get passwordSignInTitle;

  /// No description provided for @passwordSignInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your login and password.'**
  String get passwordSignInSubtitle;

  /// No description provided for @passwordSignInButton.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get passwordSignInButton;

  /// No description provided for @passwordRegisterTitle.
  ///
  /// In en, this message translates to:
  /// **'New account'**
  String get passwordRegisterTitle;

  /// No description provided for @passwordRegisterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a login and a password. No phone or email needed.'**
  String get passwordRegisterSubtitle;

  /// No description provided for @passwordRegisterButton.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get passwordRegisterButton;

  /// No description provided for @passwordToRegister.
  ///
  /// In en, this message translates to:
  /// **'No account? Create one'**
  String get passwordToRegister;

  /// No description provided for @passwordToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get passwordToSignIn;

  /// No description provided for @passwordNoRecovery.
  ///
  /// In en, this message translates to:
  /// **'Save your password: this account can\'t be recovered without it.'**
  String get passwordNoRecovery;

  /// No description provided for @socialDivider.
  ///
  /// In en, this message translates to:
  /// **'Or continue with'**
  String get socialDivider;

  /// No description provided for @socialSignInWith.
  ///
  /// In en, this message translates to:
  /// **'Sign in with {provider}'**
  String socialSignInWith(String provider);

  /// No description provided for @passwordForgot.
  ///
  /// In en, this message translates to:
  /// **'Forgot your password?'**
  String get passwordForgot;

  /// No description provided for @passwordRecoverHint.
  ///
  /// In en, this message translates to:
  /// **'Save your password. To be able to restore access, link Telegram afterwards: Profile, Login and password.'**
  String get passwordRecoverHint;

  /// No description provided for @socialTelegramSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap Start in the Pora bot. It will send a code: return with its button or enter the code here.'**
  String get socialTelegramSubtitle;

  /// No description provided for @socialWaitSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm the sign-in in the browser. You\'ll come back here automatically.'**
  String get socialWaitSubtitle;

  /// No description provided for @socialOpenAgain.
  ///
  /// In en, this message translates to:
  /// **'Open {provider} again'**
  String socialOpenAgain(String provider);

  /// No description provided for @socialRecoverTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore access'**
  String get socialRecoverTitle;

  /// No description provided for @socialRecoverButton.
  ///
  /// In en, this message translates to:
  /// **'Save and sign in'**
  String get socialRecoverButton;

  /// No description provided for @socialLinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Link Telegram'**
  String get socialLinkTitle;

  /// No description provided for @socialLinkButton.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get socialLinkButton;

  /// No description provided for @socialContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get socialContinue;

  /// No description provided for @socialCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'The code is wrong or has expired. Check it or start again'**
  String get socialCodeInvalid;

  /// No description provided for @socialTaken.
  ///
  /// In en, this message translates to:
  /// **'This account is already linked to another Pora user'**
  String get socialTaken;

  /// No description provided for @socialNotLinked.
  ///
  /// In en, this message translates to:
  /// **'This Telegram isn\'t linked to a Pora account. Create an account or sign in another way'**
  String get socialNotLinked;

  /// No description provided for @socialUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This sign-in method is unavailable right now'**
  String get socialUnavailable;

  /// No description provided for @socialCancelled.
  ///
  /// In en, this message translates to:
  /// **'Sign-in was cancelled'**
  String get socialCancelled;

  /// No description provided for @telegramRecovery.
  ///
  /// In en, this message translates to:
  /// **'Recovery through Telegram'**
  String get telegramRecovery;

  /// No description provided for @telegramLinkHint.
  ///
  /// In en, this message translates to:
  /// **'Link Telegram to reset a forgotten password'**
  String get telegramLinkHint;

  /// No description provided for @telegramLinkedHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to link another account'**
  String get telegramLinkedHint;

  /// No description provided for @telegramLinkedBadge.
  ///
  /// In en, this message translates to:
  /// **'Linked'**
  String get telegramLinkedBadge;

  /// No description provided for @telegramLinked.
  ///
  /// In en, this message translates to:
  /// **'Telegram linked'**
  String get telegramLinked;

  /// No description provided for @passwordLoginLabel.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get passwordLoginLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @passwordNewLabel.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get passwordNewLabel;

  /// No description provided for @passwordCurrentLabel.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get passwordCurrentLabel;

  /// No description provided for @passwordShow.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get passwordShow;

  /// No description provided for @passwordHide.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get passwordHide;

  /// No description provided for @passwordLoginInvalid.
  ///
  /// In en, this message translates to:
  /// **'3 to 32 characters: Latin letters, digits, dot, hyphen, underscore'**
  String get passwordLoginInvalid;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get passwordTooShort;

  /// No description provided for @passwordTooLong.
  ///
  /// In en, this message translates to:
  /// **'The password is too long'**
  String get passwordTooLong;

  /// No description provided for @passwordSameAsLogin.
  ///
  /// In en, this message translates to:
  /// **'The password must differ from the login'**
  String get passwordSameAsLogin;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get passwordRequired;

  /// No description provided for @passwordWrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong login or password'**
  String get passwordWrong;

  /// No description provided for @passwordCurrentWrong.
  ///
  /// In en, this message translates to:
  /// **'The current password is wrong'**
  String get passwordCurrentWrong;

  /// No description provided for @passwordLoginTaken.
  ///
  /// In en, this message translates to:
  /// **'This login is already taken'**
  String get passwordLoginTaken;

  /// No description provided for @signInFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t sign in'**
  String get signInFailed;

  /// No description provided for @passwordSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Lets you sign in without a code'**
  String get passwordSettingsSubtitle;

  /// No description provided for @passwordSaved.
  ///
  /// In en, this message translates to:
  /// **'Password saved'**
  String get passwordSaved;

  /// No description provided for @quickSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick sign-in'**
  String get quickSignInTitle;

  /// No description provided for @quickSignInMethod.
  ///
  /// In en, this message translates to:
  /// **'{method, select, faceId{Face ID} touchId{Touch ID} screenLock{Screen lock} other{Fingerprint or face}}'**
  String quickSignInMethod(String method);

  /// No description provided for @quickSignInButton.
  ///
  /// In en, this message translates to:
  /// **'{method, select, faceId{Sign in with Face ID} touchId{Sign in with Touch ID} screenLock{Sign in with screen lock} other{Sign in with fingerprint or face}}'**
  String quickSignInButton(String method);

  /// No description provided for @quickSignInReason.
  ///
  /// In en, this message translates to:
  /// **'Confirm it\'s you to sign in to Pora'**
  String get quickSignInReason;

  /// No description provided for @quickSignInExpired.
  ///
  /// In en, this message translates to:
  /// **'The saved sign-in has expired. Sign in the usual way'**
  String get quickSignInExpired;

  /// No description provided for @quickSignInLocked.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Unlock the screen with your code and try again'**
  String get quickSignInLocked;

  /// No description provided for @quickSignInUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t verify it\'s you on this device'**
  String get quickSignInUnavailable;

  /// No description provided for @logoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get logoutTitle;

  /// No description provided for @logoutKeepBody.
  ///
  /// In en, this message translates to:
  /// **'Quick sign-in is on: you can come back without a password or code. Forget the account if someone else will use this device.'**
  String get logoutKeepBody;

  /// No description provided for @logoutKeep.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get logoutKeep;

  /// No description provided for @logoutForget.
  ///
  /// In en, this message translates to:
  /// **'Sign out and forget account'**
  String get logoutForget;

  /// No description provided for @premiumActivePlan.
  ///
  /// In en, this message translates to:
  /// **'Premium is active: {plan}'**
  String premiumActivePlan(String plan);

  /// No description provided for @premiumAiLeft.
  ///
  /// In en, this message translates to:
  /// **'AI allowance left: {percent}%'**
  String premiumAiLeft(int percent);

  /// No description provided for @premiumAiLeftSub.
  ///
  /// In en, this message translates to:
  /// **'Renews on the first day of next month'**
  String get premiumAiLeftSub;

  /// No description provided for @premiumPlanAi.
  ///
  /// In en, this message translates to:
  /// **'About {count} AI requests per month'**
  String premiumPlanAi(int count);

  /// No description provided for @insightsEntrySubtitle.
  ///
  /// In en, this message translates to:
  /// **'What you buy most and how often'**
  String get insightsEntrySubtitle;

  /// No description provided for @searchAddItem.
  ///
  /// In en, this message translates to:
  /// **'Add “{name}”'**
  String searchAddItem(String name);

  /// No description provided for @renameList.
  ///
  /// In en, this message translates to:
  /// **'Rename list'**
  String get renameList;

  /// No description provided for @premiumHowCancelSubNeutral.
  ///
  /// In en, this message translates to:
  /// **'Where you subscribed. Premium stays on until the end of the paid period'**
  String get premiumHowCancelSubNeutral;

  /// No description provided for @premiumPaymentProblemSubNeutral.
  ///
  /// In en, this message translates to:
  /// **'Update your payment method where you subscribed to keep Premium'**
  String get premiumPaymentProblemSubNeutral;

  /// No description provided for @deleteAccountBodyNeutral.
  ///
  /// In en, this message translates to:
  /// **'You’ll be signed out on all devices right away, and after 7 days your profile, personal lists and usage data will be permanently deleted. To cancel, sign in within those 7 days. Shared family lists stay with the family; if you own a family, it passes to its longest-standing member. Subscription renewal will be turned off.'**
  String get deleteAccountBodyNeutral;

  /// No description provided for @premiumPlanFamily.
  ///
  /// In en, this message translates to:
  /// **'Premium for the family: up to {count} people, shared AI allowance'**
  String premiumPlanFamily(int count);

  /// No description provided for @premiumShared.
  ///
  /// In en, this message translates to:
  /// **'A member of your family pays for this subscription'**
  String get premiumShared;

  /// No description provided for @premiumChangePlan.
  ///
  /// In en, this message translates to:
  /// **'Change plan'**
  String get premiumChangePlan;

  /// No description provided for @premiumChangePlanHint.
  ///
  /// In en, this message translates to:
  /// **'The new plan starts right away. Google Play credits the time you have already paid for'**
  String get premiumChangePlanHint;

  /// No description provided for @premiumNotInPlan.
  ///
  /// In en, this message translates to:
  /// **'“{feature}” is not included in your plan'**
  String premiumNotInPlan(String feature);

  /// No description provided for @premiumOnlyInPlans.
  ///
  /// In en, this message translates to:
  /// **'Only in plans: {plans}'**
  String premiumOnlyInPlans(String plans);

  /// No description provided for @premiumNoticeOtherGoogle.
  ///
  /// In en, this message translates to:
  /// **'This subscription belongs to another Google account. You can change the plan only from that account'**
  String get premiumNoticeOtherGoogle;

  /// No description provided for @premiumPopular.
  ///
  /// In en, this message translates to:
  /// **'Most popular'**
  String get premiumPopular;

  /// No description provided for @legalTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get legalTerms;

  /// No description provided for @legalRights.
  ///
  /// In en, this message translates to:
  /// **'Copyright'**
  String get legalRights;

  /// No description provided for @errorLine.
  ///
  /// In en, this message translates to:
  /// **'{title}. {hint}'**
  String errorLine(String title, String hint);

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get errorNetwork;

  /// No description provided for @errorNetworkHint.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again'**
  String get errorNetworkHint;

  /// No description provided for @errorTimeout.
  ///
  /// In en, this message translates to:
  /// **'The server is taking too long'**
  String get errorTimeout;

  /// No description provided for @errorTimeoutHint.
  ///
  /// In en, this message translates to:
  /// **'Try again in a minute'**
  String get errorTimeoutHint;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'Pora is temporarily unavailable'**
  String get errorServer;

  /// No description provided for @errorServerHint.
  ///
  /// In en, this message translates to:
  /// **'Try again in a couple of minutes'**
  String get errorServerHint;

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorUnknown;

  /// No description provided for @errorUnknownHint.
  ///
  /// In en, this message translates to:
  /// **'Try again. If it doesn’t help, contact support'**
  String get errorUnknownHint;

  /// No description provided for @errorSession.
  ///
  /// In en, this message translates to:
  /// **'You need to sign in again'**
  String get errorSession;

  /// No description provided for @errorSessionHint.
  ///
  /// In en, this message translates to:
  /// **'Sign out and sign back in'**
  String get errorSessionHint;

  /// No description provided for @errorForbidden.
  ///
  /// In en, this message translates to:
  /// **'You don’t have access'**
  String get errorForbidden;

  /// No description provided for @errorForbiddenHint.
  ///
  /// In en, this message translates to:
  /// **'Ask the list owner for access'**
  String get errorForbiddenHint;

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'This no longer exists'**
  String get errorNotFound;

  /// No description provided for @errorNotFoundHint.
  ///
  /// In en, this message translates to:
  /// **'Someone in the list may have deleted it'**
  String get errorNotFoundHint;

  /// No description provided for @errorConflict.
  ///
  /// In en, this message translates to:
  /// **'This has already changed'**
  String get errorConflict;

  /// No description provided for @errorConflictHint.
  ///
  /// In en, this message translates to:
  /// **'Refresh the screen and try again'**
  String get errorConflictHint;

  /// No description provided for @errorInvalid.
  ///
  /// In en, this message translates to:
  /// **'Something is filled in incorrectly'**
  String get errorInvalid;

  /// No description provided for @errorInvalidHint.
  ///
  /// In en, this message translates to:
  /// **'Check the details and try again'**
  String get errorInvalidHint;

  /// No description provided for @errorFile.
  ///
  /// In en, this message translates to:
  /// **'The file is too large'**
  String get errorFile;

  /// No description provided for @errorFileHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a smaller file'**
  String get errorFileHint;

  /// No description provided for @errorRate.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts'**
  String get errorRate;

  /// No description provided for @errorRateHint.
  ///
  /// In en, this message translates to:
  /// **'Wait a little and try again'**
  String get errorRateHint;

  /// No description provided for @errorStorage.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save on this device'**
  String get errorStorage;

  /// No description provided for @errorStorageHint.
  ///
  /// In en, this message translates to:
  /// **'Check the free space and restart the app'**
  String get errorStorageHint;

  /// No description provided for @errorNotSaved.
  ///
  /// In en, this message translates to:
  /// **'This hasn’t been downloaded yet'**
  String get errorNotSaved;

  /// No description provided for @errorNotSavedHint.
  ///
  /// In en, this message translates to:
  /// **'Connect to the internet to see it'**
  String get errorNotSavedHint;

  /// No description provided for @errorListLimit.
  ///
  /// In en, this message translates to:
  /// **'You can’t create more lists'**
  String get errorListLimit;

  /// No description provided for @errorListLimitHint.
  ///
  /// In en, this message translates to:
  /// **'Delete a list you don’t need or choose a Premium plan'**
  String get errorListLimitHint;

  /// No description provided for @errorAiLimit.
  ///
  /// In en, this message translates to:
  /// **'You’ve reached today’s AI Pora limit'**
  String get errorAiLimit;

  /// No description provided for @errorAiLimitHint.
  ///
  /// In en, this message translates to:
  /// **'You can continue tomorrow'**
  String get errorAiLimitHint;

  /// No description provided for @errorAiBudget.
  ///
  /// In en, this message translates to:
  /// **'You’ve used up this month’s AI Pora allowance'**
  String get errorAiBudget;

  /// No description provided for @errorAiBudgetHint.
  ///
  /// In en, this message translates to:
  /// **'It renews on the first of the month'**
  String get errorAiBudgetHint;

  /// No description provided for @errorAiDown.
  ///
  /// In en, this message translates to:
  /// **'AI Pora isn’t responding right now'**
  String get errorAiDown;

  /// No description provided for @errorAiKey.
  ///
  /// In en, this message translates to:
  /// **'The AI service rejected your key'**
  String get errorAiKey;

  /// No description provided for @errorAiKeyHint.
  ///
  /// In en, this message translates to:
  /// **'Check the key and balance in AI settings'**
  String get errorAiKeyHint;

  /// No description provided for @errorPremium.
  ///
  /// In en, this message translates to:
  /// **'This is available with Premium'**
  String get errorPremium;

  /// No description provided for @errorPremiumHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a plan to continue'**
  String get errorPremiumHint;

  /// No description provided for @errorPlan.
  ///
  /// In en, this message translates to:
  /// **'This isn’t included in your plan'**
  String get errorPlan;

  /// No description provided for @errorPlanHint.
  ///
  /// In en, this message translates to:
  /// **'Change your plan to continue'**
  String get errorPlanHint;

  /// No description provided for @errorSeePlans.
  ///
  /// In en, this message translates to:
  /// **'See plans'**
  String get errorSeePlans;

  /// No description provided for @errorPurchase.
  ///
  /// In en, this message translates to:
  /// **'Google Play didn’t confirm the purchase'**
  String get errorPurchase;

  /// No description provided for @errorPurchaseHint.
  ///
  /// In en, this message translates to:
  /// **'Wait a little and restore purchases'**
  String get errorPurchaseHint;

  /// No description provided for @errorPurchaseTaken.
  ///
  /// In en, this message translates to:
  /// **'This subscription belongs to another Pora account'**
  String get errorPurchaseTaken;

  /// No description provided for @errorPurchaseTakenHint.
  ///
  /// In en, this message translates to:
  /// **'Sign in to the account you bought it with'**
  String get errorPurchaseTakenHint;

  /// No description provided for @errorBilling.
  ///
  /// In en, this message translates to:
  /// **'Payments are temporarily unavailable'**
  String get errorBilling;

  /// No description provided for @errorRecipeLink.
  ///
  /// In en, this message translates to:
  /// **'This doesn’t look like a link'**
  String get errorRecipeLink;

  /// No description provided for @errorRecipeLinkHint.
  ///
  /// In en, this message translates to:
  /// **'Copy the full address of the recipe page'**
  String get errorRecipeLinkHint;

  /// No description provided for @errorRecipePage.
  ///
  /// In en, this message translates to:
  /// **'The recipe page didn’t open'**
  String get errorRecipePage;

  /// No description provided for @errorRecipePageHint.
  ///
  /// In en, this message translates to:
  /// **'Check the link or paste another one'**
  String get errorRecipePageHint;

  /// No description provided for @errorRecipeEmpty.
  ///
  /// In en, this message translates to:
  /// **'No ingredients found on this page'**
  String get errorRecipeEmpty;

  /// No description provided for @errorRecipeEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Paste a link to a page with the full recipe'**
  String get errorRecipeEmptyHint;

  /// No description provided for @errorRecipeVideo.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t read the recipe from this video'**
  String get errorRecipeVideo;

  /// No description provided for @errorRecipeVideoHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a video with ingredients in its description'**
  String get errorRecipeVideoHint;

  /// No description provided for @errorCodeWrong.
  ///
  /// In en, this message translates to:
  /// **'That code didn’t work'**
  String get errorCodeWrong;

  /// No description provided for @errorCodeWrongHint.
  ///
  /// In en, this message translates to:
  /// **'Check it or request a new one'**
  String get errorCodeWrongHint;

  /// No description provided for @errorCodeExpired.
  ///
  /// In en, this message translates to:
  /// **'The code has expired'**
  String get errorCodeExpired;

  /// No description provided for @errorCodeExpiredHint.
  ///
  /// In en, this message translates to:
  /// **'Request a new code'**
  String get errorCodeExpiredHint;

  /// No description provided for @errorPhone.
  ///
  /// In en, this message translates to:
  /// **'The phone number is incorrect'**
  String get errorPhone;

  /// No description provided for @errorRecipePartly.
  ///
  /// In en, this message translates to:
  /// **'Some products weren’t added'**
  String get errorRecipePartly;

  /// No description provided for @errorRecipePartlyHint.
  ///
  /// In en, this message translates to:
  /// **'Check the list and add the missing ones'**
  String get errorRecipePartlyHint;

  /// No description provided for @chatApplyRetryHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the button again to finish'**
  String get chatApplyRetryHint;

  /// No description provided for @errorChatApply.
  ///
  /// In en, this message translates to:
  /// **'Some changes weren’t applied'**
  String get errorChatApply;

  /// No description provided for @errorNotify.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send the notification'**
  String get errorNotify;

  /// No description provided for @errorNotifications.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load notifications'**
  String get errorNotifications;

  /// No description provided for @errorInviteCode.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create the invitation'**
  String get errorInviteCode;

  /// No description provided for @errorInviteCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Check the code or ask for a new one'**
  String get errorInviteCodeHint;

  /// No description provided for @errorCodeSend.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send the code'**
  String get errorCodeSend;

  /// No description provided for @errorCodeSent.
  ///
  /// In en, this message translates to:
  /// **'Code sent again'**
  String get errorCodeSent;

  /// No description provided for @friendsTitle.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get friendsTitle;

  /// No description provided for @friendsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load your friends'**
  String get friendsLoadFailed;

  /// No description provided for @friendsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Add your first friend'**
  String get friendsEmptyTitle;

  /// No description provided for @friendsEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'You can invite friends to lists without links or codes and see how often they shop.'**
  String get friendsEmptyHint;

  /// No description provided for @friendsIncomingTitle.
  ///
  /// In en, this message translates to:
  /// **'Friend requests'**
  String get friendsIncomingTitle;

  /// No description provided for @friendsInvitationsTitle.
  ///
  /// In en, this message translates to:
  /// **'List invitations'**
  String get friendsInvitationsTitle;

  /// No description provided for @friendsInvitedBy.
  ///
  /// In en, this message translates to:
  /// **'Invited by {name}'**
  String friendsInvitedBy(String name);

  /// No description provided for @friendsAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get friendsAccept;

  /// No description provided for @friendsDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get friendsDecline;

  /// No description provided for @friendsWeek.
  ///
  /// In en, this message translates to:
  /// **'Past week: {added} added, {bought} bought'**
  String friendsWeek(int added, int bought);

  /// No description provided for @friendsWeekNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing in the past week'**
  String get friendsWeekNone;

  /// No description provided for @friendsSuggestionsTitle.
  ///
  /// In en, this message translates to:
  /// **'People from your lists'**
  String get friendsSuggestionsTitle;

  /// No description provided for @friendsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get friendsAdd;

  /// No description provided for @friendsAddAsFriend.
  ///
  /// In en, this message translates to:
  /// **'Add as friend'**
  String get friendsAddAsFriend;

  /// No description provided for @friendsWaitingTitle.
  ///
  /// In en, this message translates to:
  /// **'Waiting for a reply'**
  String get friendsWaitingTitle;

  /// No description provided for @friendsCancelRequest.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get friendsCancelRequest;

  /// No description provided for @friendsMyCode.
  ///
  /// In en, this message translates to:
  /// **'Your code'**
  String get friendsMyCode;

  /// No description provided for @friendsMyCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Send it to a friend. They enter it once, and you won’t need codes again.'**
  String get friendsMyCodeHint;

  /// No description provided for @friendsShareCode.
  ///
  /// In en, this message translates to:
  /// **'Share code'**
  String get friendsShareCode;

  /// No description provided for @friendsShareText.
  ///
  /// In en, this message translates to:
  /// **'Add me as a friend in Pora: open Friends and enter {code}'**
  String friendsShareText(String code);

  /// No description provided for @friendsAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add by code'**
  String get friendsAddTitle;

  /// No description provided for @friendsCodePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Friend’s code'**
  String get friendsCodePlaceholder;

  /// No description provided for @friendsCodeWrong.
  ///
  /// In en, this message translates to:
  /// **'No one has this code'**
  String get friendsCodeWrong;

  /// No description provided for @friendsRequestSent.
  ///
  /// In en, this message translates to:
  /// **'Request sent'**
  String get friendsRequestSent;

  /// No description provided for @friendsNowFriends.
  ///
  /// In en, this message translates to:
  /// **'You’re friends now'**
  String get friendsNowFriends;

  /// No description provided for @friendsRequestExists.
  ///
  /// In en, this message translates to:
  /// **'You’ve already sent a request or are friends'**
  String get friendsRequestExists;

  /// No description provided for @friendsOwnCode.
  ///
  /// In en, this message translates to:
  /// **'This is your own code'**
  String get friendsOwnCode;

  /// No description provided for @friendsOwnCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your friend’s code'**
  String get friendsOwnCodeHint;

  /// No description provided for @friendsShareActivity.
  ///
  /// In en, this message translates to:
  /// **'Show friends my activity'**
  String get friendsShareActivity;

  /// No description provided for @friendsShareActivityHint.
  ///
  /// In en, this message translates to:
  /// **'Friends see how much you added and bought. Item names are visible only to people in your shared lists, who always see activity there.'**
  String get friendsShareActivityHint;

  /// No description provided for @friendsNoName.
  ///
  /// In en, this message translates to:
  /// **'No name'**
  String get friendsNoName;

  /// No description provided for @friendsInvite.
  ///
  /// In en, this message translates to:
  /// **'Invite to a list'**
  String get friendsInvite;

  /// No description provided for @friendsInviteTitle.
  ///
  /// In en, this message translates to:
  /// **'Invite friends'**
  String get friendsInviteTitle;

  /// No description provided for @friendsInviteSent.
  ///
  /// In en, this message translates to:
  /// **'Invitation sent'**
  String get friendsInviteSent;

  /// No description provided for @friendsInviteExists.
  ///
  /// In en, this message translates to:
  /// **'Already invited or on the list'**
  String get friendsInviteExists;

  /// No description provided for @friendsAlreadyInList.
  ///
  /// In en, this message translates to:
  /// **'On the list'**
  String get friendsAlreadyInList;

  /// No description provided for @friendsNoSharedLists.
  ///
  /// In en, this message translates to:
  /// **'No shared lists yet'**
  String get friendsNoSharedLists;

  /// No description provided for @friendsRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove friend'**
  String get friendsRemove;

  /// No description provided for @friendsRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this friend? Shared lists stay.'**
  String get friendsRemoveTitle;

  /// No description provided for @friendActivitySharedOnly.
  ///
  /// In en, this message translates to:
  /// **'Only lists you share are counted'**
  String get friendActivitySharedOnly;

  /// No description provided for @friendActivityRecent.
  ///
  /// In en, this message translates to:
  /// **'Latest in shared lists'**
  String get friendActivityRecent;

  /// No description provided for @friendActivityRecentEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing in shared lists yet'**
  String get friendActivityRecentEmpty;

  /// No description provided for @friendActivityAdded.
  ///
  /// In en, this message translates to:
  /// **'Added, {list}'**
  String friendActivityAdded(String list);

  /// No description provided for @friendActivityBought.
  ///
  /// In en, this message translates to:
  /// **'Bought, {list}'**
  String friendActivityBought(String list);

  /// No description provided for @friendActivityFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load the activity'**
  String get friendActivityFailed;

  /// No description provided for @friendActivityClosed.
  ///
  /// In en, this message translates to:
  /// **'Activity is hidden'**
  String get friendActivityClosed;

  /// No description provided for @friendActivityClosedHint.
  ///
  /// In en, this message translates to:
  /// **'Only friends and people in shared lists can see it'**
  String get friendActivityClosedHint;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en', 'fr', 'ru', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
    case 'ru':
      return AppLocalizationsRu();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
