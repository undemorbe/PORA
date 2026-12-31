// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get language => 'Sprache';

  @override
  String sendAgainAfter(int seconds) {
    return 'Erneut senden in $seconds s';
  }

  @override
  String get authPrivatePolicy =>
      'Wenn du fortfährst, stimmst du den\nNutzungsbedingungen und der Datenschutzerklärung zu';

  @override
  String get authTitle => 'Anmelden';

  @override
  String get authSubtitle =>
      'Gib Telefon oder E-Mail ein, wir senden dir einen Code.';

  @override
  String get authJoinButton => 'Code anfordern';

  @override
  String get userCreateProfileNameRequired =>
      'Wie wäre es, wenn du uns deinen Namen verrätst?';

  @override
  String get authEmailSubtitle =>
      'Gib deine E-Mail ein, wir senden dir einen Code.';

  @override
  String get authErrorInvalidEmail => 'Ungültige E-Mail-Adresse';

  @override
  String get authErrorInvalidPhone =>
      'Ungültige Telefonnummer / E-Mail-Adresse!';

  @override
  String authPhoneSendOtp(String isPhone) {
    String _temp0 = intl.Intl.selectLogic(isPhone, {
      'true': 'per Telegram',
      'false': 'per E-Mail',
      'other': 'an diese Adresse',
    });
    return 'Der Code kommt $_temp0';
  }

  @override
  String get otpTitle => 'Code eingeben';

  @override
  String get otpEnterCodeSentTo => 'Gesendet an';

  @override
  String get otpResend => 'Erneut senden';

  @override
  String get otpVerifyButton => 'Anmelden';

  @override
  String get otpValidationLength => 'Gib den 6-stelligen Code ein';

  @override
  String get otpValidationDigits => 'Der Code darf nur Ziffern enthalten';

  @override
  String get authSwitchToEmail => 'Mit E-Mail anmelden';

  @override
  String get listUrgent => 'Dringend';

  @override
  String get listAdd => 'Hinzufügen';

  @override
  String get predictionsAddToList => 'Füge hinzu zu Liste';

  @override
  String get predictionsDismiss => 'Nein, danke';

  @override
  String get itemDetailMarkBought => 'Als gekauft markieren';

  @override
  String get itemDetailDelete => 'Aus Liste entfernen';

  @override
  String get settingsNotifications => 'Benachrichtigungen';

  @override
  String get settingsPrivacy => 'Datenschutz und Daten';

  @override
  String get settingsAboutPora => 'Über Pora';

  @override
  String get settingsLogout => 'Abmelden';

  @override
  String get settingsInvitePill => 'Einladen';

  @override
  String get householdInviteTitle => 'Zur Liste einladen';

  @override
  String get householdInviteDescription =>
      'Sende den Link. Wer ihn öffnet, kann Artikel hinzufügen und abhaken.';

  @override
  String get householdShareLink => 'Link teilen';

  @override
  String get householdCopyCode => 'In die Zwischenablage kopiert!';

  @override
  String get householdInviteCodeLabel => 'Einladungscode';

  @override
  String get householdCopyPill => 'Kopieren';

  @override
  String get notificationsTitle => 'Benachrichtigungen';

  @override
  String get notificationsReadAll => 'Alle lesen';

  @override
  String get userCreateProfileTitle => 'Wie heißt du?';

  @override
  String get userCreateProfileSubtitle =>
      'Das sehen alle, mit denen du Listen teilst.';

  @override
  String get userCreateProfileNameHint => 'Deine Name';

  @override
  String get userCreateProfileSkip => 'Überspringen';

  @override
  String get userCreateProfileNext => 'Fertig';

  @override
  String get searchHint => 'Produkt oder Rezept …';

  @override
  String get searchNothingFound => 'Nichts gefunden';

  @override
  String get insightsTitle => 'Einblicke';

  @override
  String get recipeImportTitle => 'Rezept von a link';

  @override
  String get recipeIngredients => 'Zutaten';

  @override
  String recipeAddToListCta(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    return 'Zur Liste hinzufügen: $countString';
  }

  @override
  String get recipeParseButton => 'Analysieren';

  @override
  String get navList => 'Listen';

  @override
  String get navPora => 'Pora';

  @override
  String get navProfile => 'Profil';

  @override
  String peopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Personen',
      one: '$count Person',
    );
    return '$_temp0';
  }

  @override
  String productsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Produkte',
      one: '$count Produkt',
    );
    return '$_temp0';
  }

  @override
  String listsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Listen',
      one: '$count Liste',
    );
    return '$_temp0';
  }

  @override
  String get update => 'Aktualisieren';

  @override
  String get connectionSuccess => 'Beigetreten';

  @override
  String get familiesNoUrgent => 'Nichts Dringendes';

  @override
  String get errorDuringLoading => 'Daten konnten nicht geladen werden';

  @override
  String get familiesCreate => 'Erstellen';

  @override
  String get familiesConnect => 'Beitreten';

  @override
  String get newList => 'Neue Liste';

  @override
  String get listNamePlaceholder => 'Listenname';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get personal => 'Persönlich';

  @override
  String get notify => 'Benachrichtigen';

  @override
  String get notifyEveryone => 'Alle';

  @override
  String get notifyRecipients => 'An';

  @override
  String get notifyAddCustom => 'Namen hinzufügen';

  @override
  String get notifyMessageLabel => 'Nachricht';

  @override
  String notifyHint(String itemName) {
    return '$itemName dringend besorgen';
  }

  @override
  String get notifySend => 'Senden';

  @override
  String get notifySent => 'Benachrichtigung gesendet';

  @override
  String get advancedSettings => 'Pora-Assistent';

  @override
  String get appearance => 'Design';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get themeSystem => 'System';

  @override
  String get granted => 'Erlaubt';

  @override
  String get denied => 'Abgelehnt';

  @override
  String get requestPermission => 'Erlauben';

  @override
  String get askBeforeDelete => 'Vor dem Löschen fragen';

  @override
  String get about => 'Über';

  @override
  String get version => 'Version';

  @override
  String get deleteItemTitle => 'Artikel löschen?';

  @override
  String get deleteItemBody => 'Dies kann nicht rückgängig gemacht werden.';

  @override
  String get dontAskAgain => 'Nicht erneut fragen';

  @override
  String get delete => 'Löschen';

  @override
  String get returnToList => 'Zurück zur Liste';

  @override
  String get nooneToNotify => 'Niemand zu benachrichtigen';

  @override
  String get notFound => 'Nicht gefunden';

  @override
  String get recipeEmptyHint =>
      'Füge einen Rezeptlink ein und tippe auf „Analysieren“. Entferne danach die Häkchen bei allem, was du schon zu Hause hast.';

  @override
  String get done => 'Fertig';

  @override
  String get pushToken => 'Push-Token';

  @override
  String get resync => 'Synchronisieren';

  @override
  String get membersScreenTitle => 'Mitglieder';

  @override
  String get owner => 'Besitzer';

  @override
  String get member => 'Mitglied';

  @override
  String get productName => 'Name';

  @override
  String get section => 'Bereich';

  @override
  String get unit => 'Einheit';

  @override
  String get priorityHigh => 'Hoch';

  @override
  String get priorityMed => 'Mittel';

  @override
  String get priorityLow => 'Niedrig';

  @override
  String get urgent => 'Dringend';

  @override
  String get remindEvery => 'Erinnern alle';

  @override
  String get days => 'd';

  @override
  String get customValue => 'Benutzerdefiniert …';

  @override
  String get save => 'Speichern';

  @override
  String addedByName(String name) {
    return 'Hinzugefügt von: $name';
  }

  @override
  String get splashLoadingSlow => 'Fast geschafft …';

  @override
  String get groupDeletionTitle => 'Liste löschen? Sie verschwindet für alle.';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get supportMessage => 'Feedback & Support';

  @override
  String get supportMessageBottomSheetTopDescription =>
      'Deine Nachricht wird an das Support-Team gesendet. Bitte gib so viele Details wie möglich an.';

  @override
  String get supportMessageBottomSheetSendButton => 'Senden';

  @override
  String get supportMessageBottomSheetUnderButtonText =>
      'Wir antworten so schnell wie möglich per Gmail oder direkt in der App!';

  @override
  String get predictionsNothingSoon =>
      'Alles da. Wenn ein Produkt nachgekauft werden muss, erscheint es hier.';

  @override
  String get predictionsSectionSoon => 'Running out bald';

  @override
  String get refresh => 'Aktualisieren';

  @override
  String get fallbackTip1 =>
      'Bewahre Kräuter wie einen Blumenstrauß auf: in einem Glas Wasser und mit einem Beutel abgedeckt — hält 2 Wochen.';

  @override
  String get fallbackTip2 =>
      'Gib Salz erst am Ende zum Teig — das verlangsamt die Hefe.';

  @override
  String get fallbackTip3 =>
      'Damit Zwiebeln nicht in den Augen brennen, kühle sie vor dem Schneiden 15 Minuten im Gefrierfach.';

  @override
  String get fallbackTip4 =>
      'Suppe zu salzig? Eine rohe Kartoffel nimmt in 10 Minuten überschüssiges Salz auf.';

  @override
  String get fallbackTip5 =>
      'Prüfe die Frische eines Eis im Wasser: sinkt es, ist es frisch; schwimmt es, wegwerfen.';

  @override
  String get fallbackTip6 =>
      'Erwärme Pizza in einer abgedeckten Pfanne — der Boden wird wieder knusprig.';

  @override
  String get fallbackTip7 =>
      'Gefrorenes Fleisch lässt sich dünner schneiden — 20 Minuten vor dem Schneiden ins Gefrierfach.';

  @override
  String get fallbackTip8 =>
      'Rolle eine Zitrone vor dem Schneiden über die Arbeitsfläche — so bekommst du mehr Saft.';

  @override
  String get fallbackTip9 =>
      'Eine Prise Zucker in Tomatensauce mildert die Säure.';

  @override
  String get fallbackTip10 =>
      'Brot hält sich einen Monat im Gefrierfach; zum Toasten kann es direkt gefroren verwendet werden.';

  @override
  String get aiTipOfDayLabel => 'Tipp des Tages';

  @override
  String get aiTipOfDayTopic => 'heute';

  @override
  String get aiCtaTitle => 'Assistenten fragen';

  @override
  String get chatSample1 => 'Was kann ich mit Hähnchen und Reis kochen?';

  @override
  String get chatSample2 => 'Was kann saure Sahne im Teig ersetzen?';

  @override
  String get chatSample3 =>
      'Wie bewahre ich Kräuter auf, damit sie nicht welken?';

  @override
  String get chatSample4 => 'Schnelles 20-Minuten-Abendessen';

  @override
  String get chatSample5 =>
      'Wie kann ich Gemüse aufbrauchen, bevor es verdirbt?';

  @override
  String get chatSample6 =>
      'Erstelle eine Einkaufsliste für 3 einfache Frühstücke';

  @override
  String get chatSample7 =>
      'Was soll ich für zwei Personen mit kleinem Budget kochen?';

  @override
  String get chatSample8 =>
      'Wie lange kann ich gekochten Reis im Kühlschrank aufbewahren?';

  @override
  String get chatSample9 =>
      'Gib mir ein vegetarisches Abendessen mit viel Protein';

  @override
  String get chatSample10 => 'Was kann Butter in diesem Rezept ersetzen?';

  @override
  String get chatSample11 =>
      'Plane drei Abendessen aus dem, was ich bereits habe';

  @override
  String get chatSample12 => 'Was kann ich in 15 Minuten aus Resten kochen?';

  @override
  String get chatSample13 =>
      'Schlage ein allergikerfreundliches Rezept aus meiner Liste vor';

  @override
  String get chatSample14 => 'Wie kann ich dieses Gericht günstiger machen?';

  @override
  String get chatTyping => 'PORA schreibt …';

  @override
  String get chatInputHint => 'Frag alles …';

  @override
  String get tipTopicHerbs => 'Kräuter';

  @override
  String get tipTopicBaking => 'Backen';

  @override
  String get tipTopicSoups => 'Suppen';

  @override
  String get tipTopicMeat => 'Fleisch';

  @override
  String get tipTopicFish => 'Fisch';

  @override
  String get tipTopicVegetables => 'Gemüse';

  @override
  String get tipTopicStorage => 'Lebensmittelaufbewahrung';

  @override
  String get tipTopicKitchenHacks => 'Küchentricks';

  @override
  String get tipTopicSpices => 'Gewürze';

  @override
  String get tipTopicDough => 'Teig';

  @override
  String get tipTopicBreakfast => 'Frühstücke';

  @override
  String get tipTopicDinner => 'Abendessen';

  @override
  String get tipTopicsSectionTitle => 'Tipp-Themen';

  @override
  String get tipTopicsSectionDescription =>
      'Wähle die Themen aus, aus denen der Tipp stammt';

  @override
  String get tipTopicsAddCustom => 'Eigenes Thema hinzufügen';

  @override
  String get tipTopicsCustomLabel => 'Benutzerdefiniert';

  @override
  String get tipTopicsPredefinedLabel => 'Vordefiniert';

  @override
  String get tipTopicsEmpty =>
      'Keine Themen ausgewählt — der Tipp wird allgemein sein';

  @override
  String get insightsChampionKicker => 'Das kaufst du am häufigsten';

  @override
  String insightsChampionSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-mal gekauft',
      one: 'einmal gekauft',
    );
    return '$_temp0';
  }

  @override
  String insightsStreakDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tage in Folge',
      one: '$days Tag in Folge',
    );
    return '$_temp0';
  }

  @override
  String get insightsStreakSubtitle => 'Du bist dran — weiter so';

  @override
  String insightsFreqEvery(int days) {
    return '~alle $days Tage';
  }

  @override
  String get insightsPopular => 'Du kaufst häufig';

  @override
  String get insightsStatsProducts => 'Produkte';

  @override
  String get insightsEmpty => 'Noch keine Daten — füge Produkte hinzu';

  @override
  String get notificationsClearAll => 'Alle löschen';

  @override
  String get notificationsDelete => 'Löschen';

  @override
  String get notificationsGroupToday => 'Heute';

  @override
  String get notificationsGroupYesterday => 'Gestern';

  @override
  String get notificationsEmptyTitle => 'Alles ruhig';

  @override
  String get notificationsEmptyBody =>
      'New Benachrichtigungen wird appear here';

  @override
  String get offlineWriteBlocked =>
      'Kein Internet — die Änderung wird nicht gespeichert';

  @override
  String get offlineSavedQueued =>
      'Gespeichert. Wird gesendet, sobald du wieder online bist';

  @override
  String offlineSyncDropped(int count) {
    return 'Änderungen nicht synchronisiert: $count';
  }

  @override
  String get offlineReadBanner => 'Offline. Zuletzt gespeicherte Liste.';

  @override
  String get chatImportRecipeCta => 'Rezept importieren';

  @override
  String get listsEmptyTitle => 'Sie haben noch keine Listen';

  @override
  String get aiConfigRow => 'Eigenes Pora-AI-Modell';

  @override
  String get aiConfigRowSubtitle => 'Eigener OpenRouter-Schlüssel und Modelle';

  @override
  String get aiConfigTitle => 'Pora-AI-Modell';

  @override
  String get aiConfigIntro =>
      'Verbinden Sie Ihren eigenen OpenRouter-API-Schlüssel und wählen Sie die Modelle für Pora-AI. Lassen Sie ein Feld leer, um den Standard der App zu verwenden.';

  @override
  String get aiConfigApiKeyLabel => 'OpenRouter-API-Schlüssel';

  @override
  String get aiConfigApiKeyHint => 'sk-or-...';

  @override
  String get aiConfigModelsSection => 'Modelle';

  @override
  String get aiConfigPoraModelLabel => 'PORA-AI-Modell';

  @override
  String get aiConfigPoraModelHint => 'z. B. openai/gpt-4o-mini';

  @override
  String get aiConfigTipsModelLabel => 'Tipps-Modell';

  @override
  String get aiConfigTipsModelHint => 'Leer — wie App-Standard';

  @override
  String get aiConfigNeedKeyNote =>
      'Geben Sie Ihren API-Schlüssel ein, um eigene Modelle zu wählen';

  @override
  String get aiConfigReset => 'Auf Standard zurücksetzen';

  @override
  String get aiConfigSaved => 'Pora-AI-Einstellungen gespeichert';

  @override
  String get aiConfigResetDone => 'Pora-AI-Standard wiederhergestellt';

  @override
  String get aiConfigInfoTitle => 'So verbinden Sie Ihr Modell';

  @override
  String get aiConfigInfoBody =>
      '1. Erstellen Sie ein kostenloses Konto auf openrouter.ai.\n2. Öffnen Sie Keys, erstellen Sie einen neuen API-Schlüssel und fügen Sie ihn hier ein.\n3. Kopieren Sie unter openrouter.ai/models eine Modell-ID (zum Beispiel openai/gpt-4o-mini oder anthropic/claude-3.5-sonnet).\n4. Fügen Sie die ID in das Feld PORA-AI ein. Das Feld Tipps ist optional — leer lassen, um das Standardmodell der App mit Ihrem Schlüssel zu nutzen.\n\nIhr Schlüssel wird nur auf diesem Gerät gespeichert und nur für Ihre Pora-AI-Anfragen verwendet.';

  @override
  String get aiConfigInfoClose => 'Verstanden';

  @override
  String get supportEmptyError => 'Bitte zuerst eine Nachricht schreiben';

  @override
  String get supportSent => 'Nachricht gesendet — wir melden uns bald';

  @override
  String get supportFailed => 'Nachricht konnte nicht gesendet werden';

  @override
  String get feedbackKindProblem => 'Problem';

  @override
  String get feedbackKindIdea => 'Idee';

  @override
  String get feedbackKindOther => 'Sonstiges';

  @override
  String get feedbackHintProblem =>
      'Beschreiben Sie, was schiefgelaufen ist und wie man es reproduziert...';

  @override
  String get feedbackHintIdea =>
      'Beschreiben Sie die Funktion, die Sie sich wünschen...';

  @override
  String get supportSheetHint =>
      'Beschreiben Sie Ihr Anliegen oder Feedback...';

  @override
  String get shortcutAddItem => 'Artikel hinzufügen';

  @override
  String importantReminderTitle(String product) {
    return '$product kaufen';
  }

  @override
  String importantReminderFrom(String user) {
    return 'von $user';
  }

  @override
  String get importantReminderBody => 'Als gekauft markieren, wenn erledigt';

  @override
  String get importantReminderMarkBought => 'Gekauft';

  @override
  String get liveActivityTestRow => 'Live Activity testen';

  @override
  String get liveActivityTestSample => 'Milch';

  @override
  String get listPickerTitle => 'Zu welcher Liste hinzufügen?';

  @override
  String get listPickerEmpty => 'Noch keine Listen — zuerst eine erstellen';

  @override
  String get predictionsAdded => 'Zur Liste hinzugefügt';

  @override
  String get tripNext => 'Danach';

  @override
  String get tripChannel => 'Einkauf';

  @override
  String get shortcutOpenLists => 'Listen öffnen';

  @override
  String get shortcutOpenPora => 'Pora-AI fragen';

  @override
  String insightsPeriodDays(int days) {
    return '$days T.';
  }

  @override
  String insightsStreakBest(int days) {
    return 'Rekord: $days';
  }

  @override
  String get insightsStreakStart =>
      'Öffne Pora täglich, um eine Serie aufzubauen';

  @override
  String get insightsKpiAdded => 'hinzugefügt';

  @override
  String get insightsKpiBought => 'gekauft';

  @override
  String get insightsKpiCompletion => 'des Hinzugefügten gekauft';

  @override
  String get insightsKpiActiveDays => 'aktive Tage';

  @override
  String get insightsKpiMinutes => 'Minuten in der App';

  @override
  String get insightsKpiSessions => 'Sitzungen';

  @override
  String insightsAvgSession(String minutes) {
    return '≈$minutes Min. pro Sitzung';
  }

  @override
  String get insightsActivityTitle => 'Hinzugefügt und gekauft';

  @override
  String get insightsActivityEmpty => 'In diesem Zeitraum noch keine Aktivität';

  @override
  String get insightsHeatmapTitle => 'Aktivität · letzte 4 Wochen';

  @override
  String get insightsLess => 'weniger';

  @override
  String get insightsMore => 'mehr';

  @override
  String get insightsRhythmTitle => 'Dein Rhythmus';

  @override
  String get insightsPartMorning => 'Morgen';

  @override
  String get insightsPartAfternoon => 'Mittag';

  @override
  String get insightsPartEvening => 'Abend';

  @override
  String get insightsPartNight => 'Nacht';

  @override
  String get insightsPeakMorning => 'Am aktivsten bist du morgens';

  @override
  String get insightsPeakAfternoon => 'Am aktivsten bist du mittags';

  @override
  String get insightsPeakEvening => 'Am aktivsten bist du abends';

  @override
  String get insightsPeakNight => 'Am aktivsten bist du nachts';

  @override
  String insightsPeakWeekday(String day) {
    return 'Aktivster Tag — $day';
  }

  @override
  String get insightsCategoriesTitle => 'Was du hinzufügst';

  @override
  String get insightsDueSoonTitle => 'Zeit nachzukaufen';

  @override
  String get insightsDueNow => 'jetzt';

  @override
  String insightsDueInDays(int days) {
    return 'in ~$days T.';
  }

  @override
  String get insightsTopBoughtTitle => 'Im Zeitraum am häufigsten gekauft';

  @override
  String get insightsEngagementTitle => 'So nutzt du Pora';

  @override
  String get insightsKpiListsOpened => 'Listen geöffnet';

  @override
  String get insightsKpiListsCreated => 'Listen erstellt';

  @override
  String get insightsKpiRecipes => 'Rezepte importiert';

  @override
  String get insightsKpiAi => 'Nachrichten an Pora';

  @override
  String get insightsKpiDeleted => 'Artikel gelöscht';

  @override
  String get insightsAllTimeTitle => 'Insgesamt';

  @override
  String get insightsKpiReminders => 'mit Erinnerung';

  @override
  String get insightsKpiUrgent => 'dringend';

  @override
  String get insightsLocalNote =>
      'Nutzungsstatistiken werden auf deinem Gerät berechnet';

  @override
  String get insightsNoUsageYet =>
      'Statistiken erscheinen, sobald du Pora nutzt';

  @override
  String get settingsDeleteAccount => 'Konto löschen';

  @override
  String get deleteAccountTitle => 'Konto löschen?';

  @override
  String get deleteAccountBody =>
      'Du wirst sofort auf allen Geräten abgemeldet. Nach 7 Tagen werden dein Profil, deine persönlichen Listen und Nutzungsdaten dauerhaft gelöscht. Melde dich innerhalb dieser 7 Tage an, um das Löschen abzubrechen. Gemeinsame Familienlisten bleiben bei der Familie; gehört dir eine Familie, geht sie an das am längsten dabei befindliche Mitglied über. Die Verlängerung des Google-Play-Abos wird deaktiviert.';

  @override
  String get deleteAccountConfirmTitle => 'Konto wirklich löschen?';

  @override
  String get deleteAccountConfirmBody =>
      'Nach 7 Tagen lassen sich Konto und Daten nicht wiederherstellen.';

  @override
  String get deleteAccountScheduled =>
      'Dein Konto wird in 7 Tagen gelöscht. Melde dich wieder an, um abzubrechen';

  @override
  String get deleteAccountFailed => 'Konto konnte nicht gelöscht werden';

  @override
  String get chatReportAi => 'Melden';

  @override
  String get chatReportSent => 'Danke – wir prüfen diese Antwort.';

  @override
  String get chatReportFailed => 'Meldung konnte nicht gesendet werden';

  @override
  String get aiDisclaimer =>
      'Pora AI kann Fehler machen. Prüfe wichtige Informationen.';

  @override
  String get groupLeaveTitle => 'Liste verlassen? Die anderen behalten sie.';

  @override
  String get groupDeleteOwnerOnly => 'Nur der Besitzer kann die Liste löschen';

  @override
  String get groupDeleteFailed => 'Liste konnte nicht gelöscht werden';

  @override
  String get groupLeaveFailed => 'Liste konnte nicht verlassen werden';

  @override
  String get listNoProductsTitle => 'Noch keine Produkte';

  @override
  String get listNoProductsSubtitle => 'Schreib unten, was du brauchst';

  @override
  String get unitPcs => 'Stk.';

  @override
  String get unitG => 'g';

  @override
  String get unitKg => 'kg';

  @override
  String get unitMl => 'ml';

  @override
  String get unitL => 'l';

  @override
  String get unitPack => 'Pkg.';

  @override
  String get sectionProduce => 'Obst & Gemüse';

  @override
  String get sectionDairy => 'Milchprodukte';

  @override
  String get sectionMeat => 'Fleisch & Fisch';

  @override
  String get sectionPantry => 'Vorräte';

  @override
  String get sectionDrinks => 'Getränke';

  @override
  String get sectionBread => 'Brot';

  @override
  String get sectionMisc => 'Verschiedenes';

  @override
  String get sectionOther => 'Sonstiges';

  @override
  String get predictionBoughtRegularly => 'Regelmäßig gekauft';

  @override
  String get predictionBoughtToday => 'heute gekauft';

  @override
  String get predictionBoughtYesterday => 'gestern gekauft';

  @override
  String predictionBoughtDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'vor $days Tagen gekauft',
      one: 'vor $days Tag gekauft',
    );
    return '$_temp0';
  }

  @override
  String get homeTitle => 'Listen';

  @override
  String itemsLeft(int count) {
    return 'noch $count';
  }

  @override
  String get allBought => 'Alles gekauft';

  @override
  String get listEmpty => 'Leer';

  @override
  String get haveInviteCode => 'Ich habe einen Einladungscode';

  @override
  String get sharedList => 'Gemeinsame Liste';

  @override
  String get sharedListHint => 'Du kannst andere einladen';

  @override
  String get quickAddHint => 'Milch 2 l, Brot';

  @override
  String get quickAddFailed => 'Hinzufügen fehlgeschlagen';

  @override
  String get changeFailed => 'Speichern fehlgeschlagen';

  @override
  String get more => 'Mehr';

  @override
  String editItem(String name) {
    return 'Bearbeiten: $name';
  }

  @override
  String get search => 'Suche';

  @override
  String get addFromRecipe => 'Aus Rezept hinzufügen';

  @override
  String get deleteList => 'Liste löschen';

  @override
  String get leaveList => 'Liste verlassen';

  @override
  String get shopMode => 'Einkaufen';

  @override
  String get shopTaken => 'Hab ich';

  @override
  String shopLater(String name) {
    return 'Später, erst $name';
  }

  @override
  String shopUndo(String name) {
    return 'Zurück: $name';
  }

  @override
  String get shopBack => 'Zur Liste';

  @override
  String get callFamily => 'Familie fragen';

  @override
  String get callFamilySent => 'Deine Familie wurde benachrichtigt';

  @override
  String get callFamilyNobody =>
      'Niemand in der Familie hat Mitteilungen aktiviert';

  @override
  String get callFamilyRecent => 'Deine Familie weiß schon Bescheid';

  @override
  String get callFamilyFailed => 'Familie konnte nicht benachrichtigt werden';

  @override
  String shopAdded(String names) {
    return 'Hinzugefügt: $names';
  }

  @override
  String get itemSetsAdd => 'Set hinzufügen';

  @override
  String get itemSetsSave => 'Als Set speichern';

  @override
  String get itemSetsTitle => 'Sets';

  @override
  String get itemSetsMine => 'Meine Sets';

  @override
  String get itemSetsBuiltin => 'Fertige Sets';

  @override
  String get itemSetsPersonal => 'Persönlich';

  @override
  String get itemSetsAlready => 'Schon in der Liste';

  @override
  String itemSetsAddCount(int count) {
    return '$count hinzufügen';
  }

  @override
  String itemSetsAdded(int count) {
    return 'Hinzugefügt: $count';
  }

  @override
  String get itemSetsName => 'Name';

  @override
  String get itemSetsItems => 'Artikel, durch Kommas getrennt';

  @override
  String get itemSetsSaveAction => 'Speichern';

  @override
  String get itemSetsEdit => 'Bearbeiten';

  @override
  String get itemSetsDelete => 'Löschen';

  @override
  String itemSetsDeleteConfirm(String name) {
    return 'Set „$name“ löschen?';
  }

  @override
  String get itemSetsLimit => 'Du hast schon 50 Sets: lösche nicht benötigte';

  @override
  String get itemSetsSaved => 'Set gespeichert';

  @override
  String get itemSetsEmpty => 'Noch keine eigenen Sets';

  @override
  String get itemSetsLoadFailed => 'Sets konnten nicht geladen werden';

  @override
  String get setBbqName => 'Grillen';

  @override
  String get setBbqItems =>
      'Fleisch 1 kg, Zwiebeln 500 g, Grillkohle 1 pack, Ketchup, Fladenbrot, Gemüse';

  @override
  String get setBreakfastName => 'Frühstück für die Woche';

  @override
  String get setBreakfastItems =>
      'Eier 10 stk, Milch 2 l, Brot, Käse, Quark, Obst';

  @override
  String get setCleaningName => 'Putzen';

  @override
  String get setCleaningItems =>
      'Spülmittel, Schwämme 1 pack, Müllbeutel 1 pack, Küchenrolle, Bodenreiniger';

  @override
  String get setBakingName => 'Backen';

  @override
  String get setBakingItems =>
      'Mehl 1 kg, Zucker 1 kg, Eier 10 stk, Butter, Backpulver';

  @override
  String get setTripName => 'Für unterwegs';

  @override
  String get setTripItems =>
      'Wasser 2 l, Belegte Brote, Obst, Feuchttücher, Snacks';

  @override
  String get joinListTitle => 'Einladungscode';

  @override
  String get joinListHint =>
      'Die einladende Person findet ihn im Listenmenü unter „Einladen“.';

  @override
  String get joinListFailed => 'Der Einladungscode stimmt nicht';

  @override
  String get loadFailed => 'Listen konnten nicht geladen werden';

  @override
  String get itemRemind => 'Erinnern';

  @override
  String get notifyAboutItem => 'Andere erinnern';

  @override
  String get homeWidgetEmpty => 'Noch keine Listen';

  @override
  String get premiumTitle => 'Pora Premium';

  @override
  String get premiumHeadline => 'Mehr Hilfe beim Einkaufen';

  @override
  String get premiumActive => 'Premium ist aktiv';

  @override
  String get premiumSettingsSubtitle => 'AI Pora und unbegrenzte Listen';

  @override
  String get premiumFeatureAi => 'AI Pora';

  @override
  String get premiumFeatureAiSub => 'Chat und persönliche Tipps';

  @override
  String get premiumFeatureLists => 'Unbegrenzte Listen';

  @override
  String premiumListsUsage(int used, int limit) {
    return '$used von $limit kostenlosen Listen genutzt';
  }

  @override
  String get premiumFeatureRecipes => 'Rezeptimport';

  @override
  String get premiumFeatureRecipesSub =>
      'Zutaten aus einem Link kommen auf die Liste, und AI bereinigt und übersetzt sie';

  @override
  String get premiumSubscribe => 'Abonnieren';

  @override
  String get premiumTryFree => 'Kostenlos testen';

  @override
  String premiumTrial(String period) {
    return 'Kostenlos testen: $period';
  }

  @override
  String premiumTerms(String price) {
    return '$price. Das Abo verlängert sich automatisch, bis du es in Google Play kündigst.';
  }

  @override
  String premiumTermsTrial(String trial, String price) {
    return 'Kostenlos testen: $trial, danach $price. Das Abo verlängert sich automatisch. Kündigst du vor Ende der Testphase in Google Play, wird nichts berechnet.';
  }

  @override
  String get premiumRestore => 'Käufe wiederherstellen';

  @override
  String get premiumManage => 'In Google Play verwalten';

  @override
  String premiumRenewsOn(String date) {
    return 'Verlängert sich am $date';
  }

  @override
  String premiumActiveUntil(String date) {
    return 'Aktiv bis $date';
  }

  @override
  String get premiumPaymentProblem => 'Zahlungsproblem';

  @override
  String get premiumPaymentProblemSub =>
      'Aktualisiere deine Zahlungsmethode in Google Play, um Premium zu behalten';

  @override
  String get premiumUnavailable =>
      'Abos sind auf diesem Gerät noch nicht verfügbar';

  @override
  String get premiumPlansFailed =>
      'Preise konnten nicht aus Google Play geladen werden';

  @override
  String get premiumNoticeActivated => 'Premium ist aktiv. Viel Spaß!';

  @override
  String get premiumNoticePending =>
      'Die Zahlung wird bearbeitet. Premium wird danach aktiviert';

  @override
  String get premiumNoticeDelayed =>
      'Der Kauf konnte noch nicht bestätigt werden. Premium wird aktiviert, sobald die Verbindung steht';

  @override
  String get premiumNoticeOtherAccount =>
      'Dieses Abo ist mit einem anderen Pora-Konto verknüpft';

  @override
  String get premiumNoticeNothing => 'Kein aktives Abo gefunden';

  @override
  String get premiumNoticeFailed =>
      'Der Kauf hat nicht geklappt. Versuche es erneut';

  @override
  String get premiumFeatureWeekMenu => 'Wochenmenü';

  @override
  String get premiumFeatureWeekMenuSub =>
      'KI plant die Gerichte und was du dafür kaufen musst';

  @override
  String get premiumFreeKept =>
      'Auch ohne Abo bleiben Familienlisten, Einkaufsmodus und Synchronisierung zwischen Geräten.';

  @override
  String get premiumHowTitle => 'So funktioniert das Abo';

  @override
  String get premiumHowCancel => 'Jederzeit kündbar';

  @override
  String get premiumHowCancelSub =>
      'In Google Play. Premium bleibt bis zum Ende des bezahlten Zeitraums aktiv';

  @override
  String get premiumHowAccount => 'Mit deinem Pora-Konto verknüpft';

  @override
  String get premiumHowAccountSub =>
      'Melde dich auf einem neuen Gerät an – Premium wird automatisch aktiviert';

  @override
  String get premiumHowPersonal => 'Premium für dich oder deine Familie';

  @override
  String get premiumHowPersonalSub =>
      'Der Familientarif gilt auch für die Mitglieder deiner Familie. Gemeinsame Listen bleiben mit jedem Tarif kostenlos';

  @override
  String periodDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage',
      one: 'Tag',
    );
    return '$_temp0';
  }

  @override
  String periodMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Monate',
      one: 'Monat',
    );
    return '$_temp0';
  }

  @override
  String periodYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Jahre',
      one: 'Jahr',
    );
    return '$_temp0';
  }

  @override
  String get weekMenuTitle => 'Wochenmenü';

  @override
  String get weekMenuCuisine => 'Küche';

  @override
  String get weekMenuCuisineHint => 'Beliebig';

  @override
  String get weekMenuWishes => 'Wünsche';

  @override
  String get weekMenuWishesHint => 'Zum Beispiel ohne Fisch, schnell';

  @override
  String get weekMenuPeople => 'Portionen';

  @override
  String get weekMenuGenerate => 'Menü erstellen';

  @override
  String get weekMenuContinue => 'Fortsetzen';

  @override
  String get weekMenuFailed => 'Das Menü ist nicht vollständig';

  @override
  String weekMenuPortion(String size) {
    return 'Portion $size';
  }

  @override
  String get weekMenuToBuy => 'Einkaufen';

  @override
  String get weekMenuHave => 'Schon gekauft oder auf einer Liste';

  @override
  String weekMenuDishes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Gerichte',
      one: '1 Gericht',
    );
    return '$_temp0';
  }

  @override
  String get mealBreakfast => 'Frühstück';

  @override
  String get mealLunch => 'Mittagessen';

  @override
  String get mealDinner => 'Abendessen';

  @override
  String get listActionsApply => 'Anwenden';

  @override
  String listActionsCreate(String name) {
    return 'Neue Liste: $name';
  }

  @override
  String listActionsBought(String name) {
    return 'Gekauft: $name';
  }

  @override
  String listActionsNotBought(String name) {
    return 'Erneut kaufen: $name';
  }

  @override
  String listActionsDelete(String name) {
    return 'Löschen: $name';
  }

  @override
  String get exitConfirmTitle => 'Pora beenden?';

  @override
  String get exitConfirmAction => 'Beenden';

  @override
  String get askBeforeExit => 'Vor dem Beenden fragen';

  @override
  String get settingsSounds => 'Töne';

  @override
  String get settingsHaptics => 'Vibration';

  @override
  String get hintsNext => 'Weiter';

  @override
  String get hintsDone => 'Verstanden';

  @override
  String get hintsSkip => 'Überspringen';

  @override
  String hintsStep(int current, int total) {
    return '$current / $total';
  }

  @override
  String get hintHomeNewListTitle => 'Liste anlegen';

  @override
  String get hintHomeNewListBody =>
      'Lege eigene Listen für Lebensmittel, Haushalt oder eine Feier an. Jede kannst du mit deiner Familie teilen.';

  @override
  String get hintHomeListTitle => 'Deine Liste';

  @override
  String get hintHomeListBody =>
      'Tippe zum Öffnen. Die Bilder zeigen, was noch zu kaufen ist. Über das Drei-Punkte-Menü lädst du die Familie ein oder löschst die Liste.';

  @override
  String get hintHomeBellTitle => 'Benachrichtigungen';

  @override
  String get hintHomeBellBody =>
      'Hier sammeln sich Erinnerungen und Neuigkeiten zu deinen Listen und deiner Familie.';

  @override
  String get hintListAddTitle => 'Produkte hinzufügen';

  @override
  String get hintListAddBody =>
      'Schreib, was du kaufen willst, und drück Enter. Mehrere Produkte trennst du mit Kommas: Milch 2 l, Brot.';

  @override
  String get hintListTileTitle => 'Als gekauft markieren';

  @override
  String get hintListTileBody =>
      'Tippe auf ein Produkt, sobald es im Wagen liegt, noch einmal, um es zurückzuholen. Lange drücken zum Bearbeiten.';

  @override
  String get hintListShopTitle => 'Im Laden';

  @override
  String get hintListShopBody =>
      'Zeigt immer ein Produkt und einen großen Knopf, damit du mit einer Hand abhaken kannst.';

  @override
  String get hintListMoreTitle => 'Weitere Aktionen';

  @override
  String get hintListMoreBody =>
      'Liste durchsuchen, Produktsets nutzen und die Familie einladen.';

  @override
  String get hintListRecipeTitle => 'Produkte aus einem Rezept';

  @override
  String get hintListRecipeBody =>
      'Füge einen Rezeptlink ein, und die Zutaten landen auf der Liste. Teil von Premium.';

  @override
  String get hintShopTakeTitle => 'Produkt im Wagen?';

  @override
  String get hintShopTakeBody =>
      'Tippe auf „Hab ich“, und das nächste erscheint. Falls du dich vertippt hast, holst du es mit der Schaltfläche darüber zurück. Der Bildschirm bleibt dabei an.';

  @override
  String get hintShopLaterTitle => 'Noch nicht am Regal?';

  @override
  String get hintShopLaterBody =>
      'Verschiebe das Produkt: Es rückt ans Ende, und das nächste erscheint.';

  @override
  String get hintPoraSoonTitle => 'Was bald ausgeht';

  @override
  String get hintPoraSoonBody =>
      'Pora merkt sich, wie oft du Produkte kaufst, und sagt dir, was wieder fällig ist. Die ersten Vorschläge kommen nach einigen Einkäufen.';

  @override
  String get hintPoraInsightsTitle => 'Einblicke';

  @override
  String get hintPoraInsightsBody =>
      'Hier siehst du, was du am meisten kaufst und wie oft. Nicht in jedem Premium-Tarif enthalten.';

  @override
  String get hintPoraChatTitle => 'Assistent';

  @override
  String get hintPoraChatBody =>
      'Er schlägt vor, was du kochen kannst, und setzt die Produkte auf eine Liste. Er kann sich irren, prüfe daher Wichtiges. Teil von Premium.';

  @override
  String get hintPoraMenuTitle => 'Wochenmenü';

  @override
  String get hintPoraMenuBody =>
      'Pora plant ein Menü für sieben Tage und setzt fehlende Produkte auf eine Liste. Nicht in jedem Premium-Tarif enthalten.';

  @override
  String get helpTitle => 'Hilfe';

  @override
  String get helpReplayHints => 'Hinweise erneut zeigen';

  @override
  String get helpReplayHintsSubtitle =>
      'In Listen, im Einkaufsmodus und im Tab Pora';

  @override
  String get helpReplayHintsDone =>
      'Die Hinweise erscheinen, wenn du diese Bildschirme wieder öffnest';

  @override
  String get helpFaqTitle => 'Fragen und Antworten';

  @override
  String get helpFaqAddManyQ =>
      'Wie füge ich mehrere Produkte auf einmal hinzu?';

  @override
  String get helpFaqAddManyA =>
      'Schreib sie in eine Zeile, getrennt durch Kommas, zum Beispiel: Milch 2 l, Brot, Eier 10. Mengen und Einheiten werden automatisch erkannt.';

  @override
  String get helpFaqBoughtQ => 'Wie markiere ich ein Produkt als gekauft?';

  @override
  String get helpFaqBoughtA =>
      'Tippe auf seine Kachel in der Liste. Ein weiteres Tippen holt es zurück. Um Menge oder andere Details zu ändern, drück lange auf die Kachel.';

  @override
  String get helpFaqShareQ => 'Wie teile ich eine Liste mit meiner Familie?';

  @override
  String get helpFaqShareA =>
      'Öffne die Liste, tippe auf das Drei-Punkte-Menü und wähle Einladen. Schick den Code oder Link an deine Familie. Um einer anderen Liste beizutreten, tippe in der Listenübersicht auf „Ich habe einen Einladungscode“.';

  @override
  String get helpFaqShopModeQ => 'Was ist der Einkaufsmodus?';

  @override
  String get helpFaqShopModeA =>
      'Eine Ansicht für den Laden: ein Produkt auf dem Bildschirm und ein großer Knopf zum Abhaken. Du öffnest sie mit der Einkaufen-Taste in einer Liste.';

  @override
  String get helpFaqPoraQ => 'Was zeigt der Tab Pora?';

  @override
  String get helpFaqPoraA =>
      'Produkte, die bald ausgehen, je nachdem, wie oft du sie kaufst. Jedes davon kannst du mit einem Tippen zu einer Liste hinzufügen.';

  @override
  String get helpFaqRecipeQ => 'Wie füge ich Produkte aus einem Rezept hinzu?';

  @override
  String get helpFaqRecipeA =>
      'Öffne eine Liste, tippe auf „Aus Rezept hinzufügen“, füge den Link ein und tippe auf „Analysieren“. Entferne die Häkchen bei allem, was du schon zu Hause hast, und füge den Rest hinzu. Unter Android kannst du einen Link aus dem Browser mit Pora teilen: Er ist dann beim Öffnen des Imports schon eingetragen. Der Rezeptimport ist Teil von Premium.';

  @override
  String get helpFaqPremiumQ => 'Was ist kostenlos und was gehört zu Premium?';

  @override
  String get helpFaqPremiumA =>
      'Kostenlos: Familienlisten, Erinnerungen, Einkaufsmodus und Synchronisierung zwischen Geräten. Premium: unbegrenzte Listen, Rezeptimport und der Assistent. Wochenmenü und Einblicke sind nicht in jedem Tarif enthalten.';

  @override
  String get helpFaqBoughtGoneQ => 'Wohin verschwinden gekaufte Produkte?';

  @override
  String get helpFaqBoughtGoneA =>
      'Etwa einen Tag nach dem Kauf verschwinden sie von selbst von der Liste. Produkte mit wiederkehrender Erinnerung bleiben und kommen zurück auf die Einkaufsliste.';

  @override
  String get helpFaqSetsQ =>
      'Wie füge ich dieselben Produkte schnell wieder hinzu?';

  @override
  String get helpFaqSetsA =>
      'Speichere sie als Set: Öffne die Liste, tippe auf das Menü mit den drei Punkten und wähle „Als Set speichern“. Danach fügst du sie mit „Set hinzufügen“ alle auf einmal hinzu.';

  @override
  String get helpFaqOfflineQ => 'Funktioniert Pora ohne Internet?';

  @override
  String get helpFaqOfflineA =>
      'Listen, die du schon geöffnet hast, siehst du auch offline. Du kannst Produkte abhaken, ändern und löschen: Die Änderungen werden gesendet, sobald du wieder online bist. Für neue Produkte brauchst du eine Verbindung.';

  @override
  String get helpFaqDeleteAccountQ => 'Wie lösche ich mein Konto?';

  @override
  String get helpFaqDeleteAccountA =>
      'Öffne den Tab Profil und tippe unten auf Konto löschen. Deine Daten werden nach 7 Tagen gelöscht. Melde dich vorher an, um abzubrechen.';

  @override
  String get authPasswordSignIn => 'Mit Login und Passwort anmelden';

  @override
  String get passwordSignInTitle => 'Login und Passwort';

  @override
  String get passwordSignInSubtitle => 'Gib Login und Passwort ein.';

  @override
  String get passwordSignInButton => 'Anmelden';

  @override
  String get passwordRegisterTitle => 'Neues Konto';

  @override
  String get passwordRegisterSubtitle =>
      'Wähle Login und Passwort. Telefon und E-Mail sind nicht nötig.';

  @override
  String get passwordRegisterButton => 'Konto erstellen';

  @override
  String get passwordToRegister => 'Kein Konto? Jetzt erstellen';

  @override
  String get passwordToSignIn => 'Schon ein Konto? Anmelden';

  @override
  String get passwordNoRecovery =>
      'Merk dir das Passwort: Ohne es lässt sich dieses Konto nicht wiederherstellen.';

  @override
  String get socialDivider => 'Oder weiter mit';

  @override
  String socialSignInWith(String provider) {
    return 'Mit $provider anmelden';
  }

  @override
  String get passwordForgot => 'Passwort vergessen?';

  @override
  String get passwordRecoverHint =>
      'Merk dir das Passwort. Damit du den Zugang wiederherstellen kannst, verknüpfe danach Telegram: Profil, Login und Passwort.';

  @override
  String get socialTelegramSubtitle =>
      'Tippe im Pora-Bot auf „Starten“. Er schickt einen Code: Kehre über seine Schaltfläche zurück oder gib den Code hier ein.';

  @override
  String get socialWaitSubtitle =>
      'Bestätige die Anmeldung im Browser. Danach kommst du hierher zurück.';

  @override
  String socialOpenAgain(String provider) {
    return '$provider erneut öffnen';
  }

  @override
  String get socialRecoverTitle => 'Zugang wiederherstellen';

  @override
  String get socialRecoverButton => 'Speichern und anmelden';

  @override
  String get socialLinkTitle => 'Telegram verknüpfen';

  @override
  String get socialLinkButton => 'Verknüpfen';

  @override
  String get socialContinue => 'Weiter';

  @override
  String get socialCodeInvalid =>
      'Der Code ist falsch oder abgelaufen. Prüfe ihn oder beginne von vorn';

  @override
  String get socialTaken =>
      'Dieses Konto ist bereits mit einem anderen Pora-Nutzer verknüpft';

  @override
  String get socialNotLinked =>
      'Dieses Telegram ist mit keinem Pora-Konto verknüpft. Melde dich anders an oder erstelle ein Konto';

  @override
  String get socialUnavailable => 'Diese Anmeldung ist gerade nicht verfügbar';

  @override
  String get socialCancelled => 'Anmeldung abgebrochen';

  @override
  String get telegramRecovery => 'Wiederherstellung über Telegram';

  @override
  String get telegramLinkHint =>
      'Verknüpfe Telegram, um ein vergessenes Passwort zurückzusetzen';

  @override
  String get telegramLinkedHint => 'Tippe, um ein anderes Konto zu verknüpfen';

  @override
  String get telegramLinkedBadge => 'Verknüpft';

  @override
  String get telegramLinked => 'Telegram verknüpft';

  @override
  String get passwordLoginLabel => 'Login';

  @override
  String get passwordLabel => 'Passwort';

  @override
  String get passwordNewLabel => 'Neues Passwort';

  @override
  String get passwordCurrentLabel => 'Aktuelles Passwort';

  @override
  String get passwordShow => 'Passwort anzeigen';

  @override
  String get passwordHide => 'Passwort verbergen';

  @override
  String get passwordLoginInvalid =>
      '3 bis 32 Zeichen: lateinische Buchstaben, Ziffern, Punkt, Bindestrich, Unterstrich';

  @override
  String get passwordTooShort => 'Mindestens 8 Zeichen';

  @override
  String get passwordTooLong => 'Das Passwort ist zu lang';

  @override
  String get passwordSameAsLogin =>
      'Das Passwort muss sich vom Login unterscheiden';

  @override
  String get passwordRequired => 'Passwort eingeben';

  @override
  String get passwordWrong => 'Login oder Passwort falsch';

  @override
  String get passwordCurrentWrong => 'Das aktuelle Passwort ist falsch';

  @override
  String get passwordLoginTaken => 'Dieses Login ist bereits vergeben';

  @override
  String get signInFailed => 'Anmeldung fehlgeschlagen';

  @override
  String get passwordSettingsSubtitle => 'Für die Anmeldung ohne Code';

  @override
  String get passwordSaved => 'Passwort gespeichert';

  @override
  String get quickSignInTitle => 'Schnellanmeldung';

  @override
  String quickSignInMethod(String method) {
    String _temp0 = intl.Intl.selectLogic(method, {
      'faceId': 'Face ID',
      'touchId': 'Touch ID',
      'screenLock': 'Displaysperre',
      'other': 'Fingerabdruck oder Gesicht',
    });
    return '$_temp0';
  }

  @override
  String quickSignInButton(String method) {
    String _temp0 = intl.Intl.selectLogic(method, {
      'faceId': 'Mit Face ID anmelden',
      'touchId': 'Mit Touch ID anmelden',
      'screenLock': 'Mit Displaysperre anmelden',
      'other': 'Mit Fingerabdruck oder Gesicht anmelden',
    });
    return '$_temp0';
  }

  @override
  String get quickSignInReason =>
      'Bestätige deine Identität für die Anmeldung bei Pora';

  @override
  String get quickSignInExpired =>
      'Die gespeicherte Anmeldung ist abgelaufen. Melde dich normal an';

  @override
  String get quickSignInLocked =>
      'Zu viele Versuche. Entsperre das Display mit dem Code und versuche es erneut';

  @override
  String get quickSignInUnavailable =>
      'Deine Identität konnte auf diesem Gerät nicht geprüft werden';

  @override
  String get logoutTitle => 'Abmelden?';

  @override
  String get logoutKeepBody =>
      'Die Schnellanmeldung ist aktiv: Du kommst ohne Passwort und Code zurück. Vergiss das Konto, wenn jemand anderes das Gerät nutzt.';

  @override
  String get logoutKeep => 'Abmelden';

  @override
  String get logoutForget => 'Abmelden und Konto vergessen';

  @override
  String premiumActivePlan(String plan) {
    return 'Premium ist aktiv: $plan';
  }

  @override
  String premiumAiLeft(int percent) {
    return 'Verbleibendes AI-Kontingent: $percent %';
  }

  @override
  String get premiumAiLeftSub => 'Wird am Ersten des nächsten Monats erneuert';

  @override
  String premiumPlanAi(int count) {
    return 'Etwa $count AI-Anfragen pro Monat';
  }

  @override
  String get insightsEntrySubtitle => 'Was du am meisten kaufst und wie oft';

  @override
  String searchAddItem(String name) {
    return '„$name“ hinzufügen';
  }

  @override
  String get renameList => 'Liste umbenennen';

  @override
  String get premiumHowCancelSubNeutral =>
      'Dort, wo du das Abo abgeschlossen hast. Premium bleibt bis zum Ende des bezahlten Zeitraums aktiv';

  @override
  String get premiumPaymentProblemSubNeutral =>
      'Aktualisiere deine Zahlungsmethode dort, wo du das Abo abgeschlossen hast, um Premium zu behalten';

  @override
  String get deleteAccountBodyNeutral =>
      'Du wirst sofort auf allen Geräten abgemeldet. Nach 7 Tagen werden dein Profil, deine persönlichen Listen und Nutzungsdaten dauerhaft gelöscht. Melde dich innerhalb dieser 7 Tage an, um das Löschen abzubrechen. Gemeinsame Familienlisten bleiben bei der Familie; gehört dir eine Familie, geht sie an das am längsten dabei befindliche Mitglied über. Die Verlängerung des Abos wird deaktiviert.';

  @override
  String premiumPlanFamily(int count) {
    return 'Premium für die Familie: bis zu $count Personen, gemeinsames AI-Kontingent';
  }

  @override
  String get premiumShared => 'Ein Mitglied deiner Familie bezahlt dieses Abo';

  @override
  String get premiumChangePlan => 'Tarif wechseln';

  @override
  String get premiumChangePlanHint =>
      'Der neue Tarif gilt sofort. Google Play rechnet die bereits bezahlte Zeit an';

  @override
  String premiumNotInPlan(String feature) {
    return '„$feature“ ist in deinem Tarif nicht enthalten';
  }

  @override
  String premiumOnlyInPlans(String plans) {
    return 'Nur in den Tarifen: $plans';
  }

  @override
  String get premiumNoticeOtherGoogle =>
      'Dieses Abo gehört zu einem anderen Google-Konto. Der Tarif lässt sich nur dort wechseln';

  @override
  String get premiumPopular => 'Am beliebtesten';

  @override
  String get legalTerms => 'Nutzungsbedingungen';

  @override
  String get legalRights => 'Urheberrecht';

  @override
  String errorLine(String title, String hint) {
    return '$title. $hint';
  }

  @override
  String get errorNetwork => 'Keine Internetverbindung';

  @override
  String get errorNetworkHint => 'Verbindung prüfen und erneut versuchen';

  @override
  String get errorTimeout => 'Der Server antwortet zu langsam';

  @override
  String get errorTimeoutHint => 'In einer Minute erneut versuchen';

  @override
  String get errorServer => 'Pora ist vorübergehend nicht erreichbar';

  @override
  String get errorServerHint => 'In ein paar Minuten erneut versuchen';

  @override
  String get errorUnknown => 'Etwas ist schiefgelaufen';

  @override
  String get errorUnknownHint =>
      'Erneut versuchen. Falls das nicht hilft, bitte an den Support schreiben';

  @override
  String get errorSession => 'Erneute Anmeldung nötig';

  @override
  String get errorSessionHint => 'Bitte abmelden und wieder anmelden';

  @override
  String get errorForbidden => 'Kein Zugriff';

  @override
  String get errorForbiddenHint => 'Den Besitzer der Liste um Zugriff bitten';

  @override
  String get errorNotFound => 'Das gibt es nicht mehr';

  @override
  String get errorNotFoundHint => 'Vielleicht hat es jemand gelöscht';

  @override
  String get errorConflict => 'Die Daten haben sich geändert';

  @override
  String get errorConflictHint => 'Ansicht aktualisieren und erneut versuchen';

  @override
  String get errorInvalid => 'Eine Angabe stimmt nicht';

  @override
  String get errorInvalidHint => 'Angaben prüfen und erneut versuchen';

  @override
  String get errorFile => 'Die Datei ist zu groß';

  @override
  String get errorFileHint => 'Eine kleinere Datei wählen';

  @override
  String get errorRate => 'Zu viele Versuche';

  @override
  String get errorRateHint => 'Kurz warten und erneut versuchen';

  @override
  String get errorStorage => 'Speichern auf dem Gerät nicht möglich';

  @override
  String get errorStorageHint =>
      'Freien Speicher prüfen und die App neu starten';

  @override
  String get errorNotSaved => 'Diese Daten sind noch nicht geladen';

  @override
  String get errorNotSavedHint => 'Zum Anzeigen mit dem Internet verbinden';

  @override
  String get errorListLimit => 'Mehr Listen sind nicht möglich';

  @override
  String get errorListLimitHint =>
      'Eine Liste löschen oder einen Premium-Tarif wählen';

  @override
  String get errorAiLimit => 'Das heutige AI-Pora-Limit ist erreicht';

  @override
  String get errorAiLimitHint => 'Morgen geht es weiter';

  @override
  String get errorAiBudget => 'Das AI-Pora-Limit für diesen Monat ist erreicht';

  @override
  String get errorAiBudgetHint => 'Es erneuert sich am Monatsersten';

  @override
  String get errorAiDown => 'AI Pora antwortet gerade nicht';

  @override
  String get errorAiKey => 'Der AI-Dienst hat den Schlüssel abgelehnt';

  @override
  String get errorAiKeyHint =>
      'Schlüssel und Guthaben in den AI-Einstellungen prüfen';

  @override
  String get errorPremium => 'Das gibt es mit Premium';

  @override
  String get errorPremiumHint => 'Zum Fortfahren einen Tarif wählen';

  @override
  String get errorPlan => 'Das ist im aktuellen Tarif nicht enthalten';

  @override
  String get errorPlanHint => 'Zum Fortfahren den Tarif wechseln';

  @override
  String get errorSeePlans => 'Tarife';

  @override
  String get errorPurchase => 'Google Play hat den Kauf nicht bestätigt';

  @override
  String get errorPurchaseHint => 'Kurz warten und Käufe wiederherstellen';

  @override
  String get errorPurchaseTaken => 'Das Abo gehört zu einem anderen Pora-Konto';

  @override
  String get errorPurchaseTakenHint =>
      'Mit dem Konto anmelden, mit dem es gekauft wurde';

  @override
  String get errorBilling => 'Zahlungen sind vorübergehend nicht möglich';

  @override
  String get errorRecipeLink => 'Das sieht nicht nach einem Link aus';

  @override
  String get errorRecipeLinkHint =>
      'Die vollständige Adresse der Rezeptseite kopieren';

  @override
  String get errorRecipePage => 'Die Rezeptseite ließ sich nicht öffnen';

  @override
  String get errorRecipePageHint => 'Link prüfen oder einen anderen einfügen';

  @override
  String get errorRecipeEmpty => 'Auf der Seite wurden keine Zutaten gefunden';

  @override
  String get errorRecipeEmptyHint =>
      'Einen Link zu einer Seite mit dem ganzen Rezept einfügen';

  @override
  String get errorRecipeVideo => 'Das Rezept im Video war nicht lesbar';

  @override
  String get errorRecipeVideoHint =>
      'Ein Video mit Zutaten in der Beschreibung wählen';

  @override
  String get errorCodeWrong => 'Der Code stimmt nicht';

  @override
  String get errorCodeWrongHint => 'Code prüfen oder einen neuen anfordern';

  @override
  String get errorCodeExpired => 'Der Code ist abgelaufen';

  @override
  String get errorCodeExpiredHint => 'Einen neuen Code anfordern';

  @override
  String get errorPhone => 'Die Telefonnummer stimmt nicht';

  @override
  String get errorRecipePartly => 'Einige Produkte wurden nicht hinzugefügt';

  @override
  String get errorRecipePartlyHint => 'Liste prüfen und fehlende ergänzen';

  @override
  String get chatApplyRetryHint =>
      'Zum Abschließen erneut auf die Schaltfläche tippen';

  @override
  String get errorChatApply => 'Nicht alle Änderungen wurden übernommen';

  @override
  String get errorNotify => 'Benachrichtigung konnte nicht gesendet werden';

  @override
  String get errorNotifications =>
      'Benachrichtigungen konnten nicht geladen werden';

  @override
  String get errorInviteCode => 'Einladung konnte nicht erstellt werden';

  @override
  String get errorInviteCodeHint => 'Prüfe den Code oder bitte um einen neuen';

  @override
  String get errorCodeSend => 'Code konnte nicht gesendet werden';

  @override
  String get errorCodeSent => 'Code erneut gesendet';

  @override
  String get friendsTitle => 'Freunde';

  @override
  String get friendsLoadFailed => 'Freunde konnten nicht geladen werden';

  @override
  String get friendsEmptyTitle => 'Füge deinen ersten Freund hinzu';

  @override
  String get friendsEmptyHint =>
      'Freunde kannst du ohne Links und Codes in Listen einladen und sehen, wie oft sie einkaufen.';

  @override
  String get friendsIncomingTitle => 'Freundschaftsanfragen';

  @override
  String get friendsInvitationsTitle => 'Einladungen zu Listen';

  @override
  String friendsInvitedBy(String name) {
    return 'Eingeladen von $name';
  }

  @override
  String get friendsAccept => 'Annehmen';

  @override
  String get friendsDecline => 'Ablehnen';

  @override
  String friendsWeek(int added, int bought) {
    return 'Letzte 7 Tage: $added hinzugefügt, $bought gekauft';
  }

  @override
  String get friendsWeekNone => 'In den letzten 7 Tagen nichts';

  @override
  String get friendsSuggestionsTitle => 'Aus deinen Listen';

  @override
  String get friendsAdd => 'Hinzufügen';

  @override
  String get friendsAddAsFriend => 'Als Freund hinzufügen';

  @override
  String get friendsWaitingTitle => 'Wartet auf Antwort';

  @override
  String get friendsCancelRequest => 'Zurückziehen';

  @override
  String get friendsMyCode => 'Dein Code';

  @override
  String get friendsMyCodeHint =>
      'Sende ihn einem Freund. Er gibt ihn einmal ein, danach braucht ihr keine Codes mehr.';

  @override
  String get friendsShareCode => 'Code teilen';

  @override
  String friendsShareText(String code) {
    return 'Füge mich in Pora als Freund hinzu: „Freunde“, Code $code';
  }

  @override
  String get friendsAddTitle => 'Per Code hinzufügen';

  @override
  String get friendsCodePlaceholder => 'Code des Freundes';

  @override
  String get friendsCodeWrong => 'Diesen Code gibt es nicht';

  @override
  String get friendsRequestSent => 'Anfrage gesendet';

  @override
  String get friendsNowFriends => 'Ihr seid jetzt Freunde';

  @override
  String get friendsRequestExists =>
      'Du hast schon angefragt oder ihr seid Freunde';

  @override
  String get friendsOwnCode => 'Das ist dein eigener Code';

  @override
  String get friendsOwnCodeHint => 'Gib den Code deines Freundes ein';

  @override
  String get friendsShareActivity => 'Freunden meine Aktivität zeigen';

  @override
  String get friendsShareActivityHint =>
      'Freunde sehen, wie viel du hinzugefügt und gekauft hast. Artikelnamen sehen nur Mitglieder gemeinsamer Listen; für sie ist die Aktivität dort immer sichtbar.';

  @override
  String get friendsNoName => 'Ohne Namen';

  @override
  String get friendsInvite => 'In eine Liste einladen';

  @override
  String get friendsInviteTitle => 'Freunde einladen';

  @override
  String get friendsInviteSent => 'Einladung gesendet';

  @override
  String get friendsInviteExists => 'Schon eingeladen oder in der Liste';

  @override
  String get friendsAlreadyInList => 'In der Liste';

  @override
  String get friendsNoSharedLists => 'Noch keine gemeinsamen Listen';

  @override
  String get friendsRemove => 'Freund entfernen';

  @override
  String get friendsRemoveTitle =>
      'Freund entfernen? Gemeinsame Listen bleiben.';

  @override
  String get friendActivitySharedOnly => 'Nur eure gemeinsamen Listen zählen';

  @override
  String get friendActivityRecent => 'Neueste in gemeinsamen Listen';

  @override
  String get friendActivityRecentEmpty => 'In gemeinsamen Listen noch nichts';

  @override
  String friendActivityAdded(String list) {
    return 'Hinzugefügt, $list';
  }

  @override
  String friendActivityBought(String list) {
    return 'Gekauft, $list';
  }

  @override
  String get friendActivityFailed => 'Aktivität konnte nicht geladen werden';

  @override
  String get friendActivityClosed => 'Aktivität ist verborgen';

  @override
  String get friendActivityClosedHint =>
      'Nur Freunde und Mitglieder gemeinsamer Listen sehen sie';
}
