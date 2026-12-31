// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get language => 'Langue';

  @override
  String sendAgainAfter(int seconds) {
    return 'Renvoyer dans $seconds s';
  }

  @override
  String get authPrivatePolicy =>
      'En continuant, vous acceptez les\nConditions d’utilisation et la Politique de confidentialité';

  @override
  String get authTitle => 'Connexion';

  @override
  String get authSubtitle =>
      'Saisissez votre téléphone ou e-mail, nous enverrons un code.';

  @override
  String get authJoinButton => 'Recevoir un code';

  @override
  String get userCreateProfileNameRequired =>
      'Et si vous nous disiez votre prénom ?';

  @override
  String get authEmailSubtitle =>
      'Saisissez votre e-mail, nous enverrons un code.';

  @override
  String get authErrorInvalidEmail => 'Adresse e-mail invalide';

  @override
  String get authErrorInvalidPhone => 'Téléphone ou e-mail invalide !';

  @override
  String authPhoneSendOtp(String isPhone) {
    String _temp0 = intl.Intl.selectLogic(isPhone, {
      'true': 'sur Telegram',
      'false': 'par e-mail',
      'other': 'à cette adresse',
    });
    return 'Le code arrive $_temp0';
  }

  @override
  String get otpTitle => 'Saisissez le code';

  @override
  String get otpEnterCodeSentTo => 'Envoyé à';

  @override
  String get otpResend => 'Renvoyer';

  @override
  String get otpVerifyButton => 'Se connecter';

  @override
  String get otpValidationLength => 'Saisissez le code à 6 chiffres';

  @override
  String get otpValidationDigits => 'Le code ne contient que des chiffres';

  @override
  String get authSwitchToEmail => 'Se connecter avec un e-mail';

  @override
  String get listUrgent => 'Urgent';

  @override
  String get listAdd => 'Ajouter';

  @override
  String get predictionsAddToList => 'Ajouter à la liste';

  @override
  String get predictionsDismiss => 'Non merci';

  @override
  String get itemDetailMarkBought => 'Marquer comme acheté';

  @override
  String get itemDetailDelete => 'Retirer de la liste';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsPrivacy => 'Confidentialité et données';

  @override
  String get settingsAboutPora => 'À propos de Pora';

  @override
  String get settingsLogout => 'Se déconnecter';

  @override
  String get settingsInvitePill => 'Inviter';

  @override
  String get householdInviteTitle => 'Inviter à la liste';

  @override
  String get householdInviteDescription =>
      'Envoyez le lien. Toute personne qui l’ouvre peut ajouter et cocher des articles.';

  @override
  String get householdShareLink => 'Partager le lien';

  @override
  String get householdCopyCode => 'Copié dans le presse-papiers !';

  @override
  String get householdInviteCodeLabel => 'Code d’invitation';

  @override
  String get householdCopyPill => 'Copier';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsReadAll => 'Tout lire';

  @override
  String get userCreateProfileTitle => 'Comment vous appelez-vous ?';

  @override
  String get userCreateProfileSubtitle =>
      'Visible par les personnes avec qui vous partagez des listes.';

  @override
  String get userCreateProfileNameHint => 'Votre nom';

  @override
  String get userCreateProfileSkip => 'Ignorer';

  @override
  String get userCreateProfileNext => 'Terminé';

  @override
  String get searchHint => 'Produit ou recette…';

  @override
  String get searchNothingFound => 'Aucun résultat';

  @override
  String get insightsTitle => 'Analyses';

  @override
  String get recipeImportTitle => 'Recette depuis un lien';

  @override
  String get recipeIngredients => 'Ingrédients';

  @override
  String recipeAddToListCta(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(
      locale: localeName,
    );
    final String countString = countNumberFormat.format(count);

    return 'Ajouter à la liste : $countString';
  }

  @override
  String get recipeParseButton => 'Analyser';

  @override
  String get navList => 'Listes';

  @override
  String get navPora => 'Pora';

  @override
  String get navProfile => 'Profil';

  @override
  String peopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personnes',
      one: '$count personne',
    );
    return '$_temp0';
  }

  @override
  String productsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count produits',
      one: '$count produit',
    );
    return '$_temp0';
  }

  @override
  String listsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count listes',
      one: '$count liste',
    );
    return '$_temp0';
  }

  @override
  String get update => 'Actualiser';

  @override
  String get connectionSuccess => 'Rejoint';

  @override
  String get familiesNoUrgent => 'Rien d’urgent';

  @override
  String get errorDuringLoading => 'Impossible de charger les données';

  @override
  String get familiesCreate => 'Créer';

  @override
  String get familiesConnect => 'Rejoindre';

  @override
  String get newList => 'Nouvelle liste';

  @override
  String get listNamePlaceholder => 'Nom de la liste';

  @override
  String get cancel => 'Annuler';

  @override
  String get personal => 'Personnel';

  @override
  String get notify => 'Notifier';

  @override
  String get notifyEveryone => 'Tout le monde';

  @override
  String get notifyRecipients => 'À';

  @override
  String get notifyAddCustom => 'Ajouter un nom';

  @override
  String get notifyMessageLabel => 'Message';

  @override
  String notifyHint(String itemName) {
    return 'Prendre $itemName en urgence';
  }

  @override
  String get notifySend => 'Envoyer';

  @override
  String get notifySent => 'Notification envoyée';

  @override
  String get advancedSettings => 'Assistant Pora';

  @override
  String get appearance => 'Thème';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get themeSystem => 'Système';

  @override
  String get granted => 'Autorisé';

  @override
  String get denied => 'Refusé';

  @override
  String get requestPermission => 'Autoriser';

  @override
  String get askBeforeDelete => 'Demander avant de supprimer';

  @override
  String get about => 'À propos';

  @override
  String get version => 'Version';

  @override
  String get deleteItemTitle => 'Supprimer l’article ?';

  @override
  String get deleteItemBody => 'Cette action est irréversible.';

  @override
  String get dontAskAgain => 'Ne plus demander';

  @override
  String get delete => 'Supprimer';

  @override
  String get returnToList => 'Retour à la liste';

  @override
  String get nooneToNotify => 'Personne à notifier';

  @override
  String get notFound => 'Introuvable';

  @override
  String get recipeEmptyHint =>
      'Collez le lien d’une recette et touchez « Analyser ». Décochez ensuite ce que vous avez déjà à la maison.';

  @override
  String get done => 'Terminé';

  @override
  String get pushToken => 'Jeton push';

  @override
  String get resync => 'Synchroniser';

  @override
  String get membersScreenTitle => 'Membres';

  @override
  String get owner => 'Propriétaire';

  @override
  String get member => 'Membre';

  @override
  String get productName => 'Nom';

  @override
  String get section => 'Section';

  @override
  String get unit => 'Unité';

  @override
  String get priorityHigh => 'Élevée';

  @override
  String get priorityMed => 'Moyenne';

  @override
  String get priorityLow => 'Faible';

  @override
  String get urgent => 'Urgent';

  @override
  String get remindEvery => 'Rappeler tous les';

  @override
  String get days => 'j';

  @override
  String get customValue => 'Personnalisé…';

  @override
  String get save => 'Enregistrer';

  @override
  String addedByName(String name) {
    return 'Ajouté par : $name';
  }

  @override
  String get splashLoadingSlow => 'Presque terminé…';

  @override
  String get groupDeletionTitle =>
      'Supprimer cette liste ? Elle disparaîtra pour tout le monde.';

  @override
  String get retry => 'Réessayer';

  @override
  String get supportMessage => 'Avis et assistance';

  @override
  String get supportMessageBottomSheetTopDescription =>
      'Votre message sera envoyé à l’équipe d’assistance. Merci de donner le plus de détails possible.';

  @override
  String get supportMessageBottomSheetSendButton => 'Envoyer';

  @override
  String get supportMessageBottomSheetUnderButtonText =>
      'Nous vous répondrons dès que possible, par e-mail ou dans l’application !';

  @override
  String get predictionsNothingSoon =>
      'Rien à racheter. Un produit apparaîtra ici quand il sera temps de le racheter.';

  @override
  String get predictionsSectionSoon => 'Bientôt épuisé';

  @override
  String get refresh => 'Actualiser';

  @override
  String get fallbackTip1 =>
      'Conservez les herbes comme un bouquet : dans un verre d’eau, couvertes d’un sachet — elles tiennent 2 semaines.';

  @override
  String get fallbackTip2 =>
      'Ajoutez le sel à la pâte en dernier — il ralentit la levure.';

  @override
  String get fallbackTip3 =>
      'Pour que les oignons ne piquent pas les yeux, placez-les 15 minutes au congélateur avant de les couper.';

  @override
  String get fallbackTip4 =>
      'Soupe trop salée ? Une pomme de terre crue plongée 10 minutes absorbe l’excès de sel.';

  @override
  String get fallbackTip5 =>
      'Testez la fraîcheur d’un œuf dans l’eau : il coule — frais, il flotte — à jeter.';

  @override
  String get fallbackTip6 =>
      'Réchauffez la pizza dans une poêle couverte — la pâte redevient croustillante.';

  @override
  String get fallbackTip7 =>
      'La viande congelée se tranche plus finement — 20 minutes au congélateur avant de la couper.';

  @override
  String get fallbackTip8 =>
      'Roulez le citron sur le plan de travail avant de le couper — vous obtiendrez plus de jus.';

  @override
  String get fallbackTip9 =>
      'Une pincée de sucre dans la sauce tomate atténue l’acidité.';

  @override
  String get fallbackTip10 =>
      'Le pain se garde un mois au congélateur ; on peut le griller directement sans le décongeler.';

  @override
  String get aiTipOfDayLabel => 'Conseil du jour';

  @override
  String get aiTipOfDayTopic => 'aujourd’hui';

  @override
  String get aiCtaTitle => 'Demander à l’assistant';

  @override
  String get chatSample1 => 'Que puis-je cuisiner avec du poulet et du riz ?';

  @override
  String get chatSample2 =>
      'Par quoi remplacer la crème fraîche dans une pâte ?';

  @override
  String get chatSample3 =>
      'Comment conserver les herbes pour qu’elles ne fanent pas ?';

  @override
  String get chatSample4 => 'Recette de dîner rapide en 20 minutes';

  @override
  String get chatSample5 =>
      'Comment utiliser mes légumes avant qu’ils ne s’abîment ?';

  @override
  String get chatSample6 =>
      'Faites une liste de courses pour 3 petits-déjeuners simples';

  @override
  String get chatSample7 => 'Que cuisiner pour deux avec un petit budget ?';

  @override
  String get chatSample8 =>
      'Combien de temps garder du riz cuit au réfrigérateur ?';

  @override
  String get chatSample9 =>
      'Proposez-moi un dîner végétarien riche en protéines';

  @override
  String get chatSample10 =>
      'Par quoi remplacer le beurre dans cette recette ?';

  @override
  String get chatSample11 => 'Prévoyez trois dîners avec ce que j’ai déjà';

  @override
  String get chatSample12 => 'Que cuisiner avec des restes en 15 minutes ?';

  @override
  String get chatSample13 =>
      'Suggérez une recette sans allergènes à partir de ma liste';

  @override
  String get chatSample14 => 'Comment rendre ce plat moins cher ?';

  @override
  String get chatTyping => 'PORA écrit…';

  @override
  String get chatInputHint => 'Demandez n’importe quoi…';

  @override
  String get tipTopicHerbs => 'herbes';

  @override
  String get tipTopicBaking => 'pâtisserie';

  @override
  String get tipTopicSoups => 'soupes';

  @override
  String get tipTopicMeat => 'viande';

  @override
  String get tipTopicFish => 'poisson';

  @override
  String get tipTopicVegetables => 'légumes';

  @override
  String get tipTopicStorage => 'conservation des aliments';

  @override
  String get tipTopicKitchenHacks => 'astuces de cuisine';

  @override
  String get tipTopicSpices => 'épices';

  @override
  String get tipTopicDough => 'pâte';

  @override
  String get tipTopicBreakfast => 'petits-déjeuners';

  @override
  String get tipTopicDinner => 'dîners';

  @override
  String get tipTopicsSectionTitle => 'Thèmes des astuces';

  @override
  String get tipTopicsSectionDescription =>
      'Choisissez les thèmes dont l’astuce est tirée';

  @override
  String get tipTopicsAddCustom => 'Ajouter votre propre thème';

  @override
  String get tipTopicsCustomLabel => 'Personnalisé';

  @override
  String get tipTopicsPredefinedLabel => 'Prédéfini';

  @override
  String get tipTopicsEmpty =>
      'Aucun thème sélectionné — l’astuce sera générale';

  @override
  String get insightsChampionKicker => 'Ce que vous achetez le plus';

  @override
  String insightsChampionSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'acheté $count fois',
      one: 'acheté une fois',
    );
    return '$_temp0';
  }

  @override
  String insightsStreakDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours d’affilée',
      one: '$days jour d’affilée',
    );
    return '$_temp0';
  }

  @override
  String get insightsStreakSubtitle => 'vous êtes lancé — continuez';

  @override
  String insightsFreqEvery(int days) {
    return '~tous les $days j';
  }

  @override
  String get insightsPopular => 'Vous achetez souvent';

  @override
  String get insightsStatsProducts => 'produits';

  @override
  String get insightsEmpty =>
      'Pas encore de données — commencez à ajouter des produits';

  @override
  String get notificationsClearAll => 'Tout effacer';

  @override
  String get notificationsDelete => 'Supprimer';

  @override
  String get notificationsGroupToday => 'Aujourd’hui';

  @override
  String get notificationsGroupYesterday => 'Hier';

  @override
  String get notificationsEmptyTitle => 'Tout est calme';

  @override
  String get notificationsEmptyBody =>
      'Les nouvelles notifications apparaîtront ici';

  @override
  String get offlineWriteBlocked =>
      'Pas d’Internet — la modification ne sera pas enregistrée';

  @override
  String get offlineSavedQueued => 'Enregistré. Envoi dès le retour du réseau';

  @override
  String offlineSyncDropped(int count) {
    return 'Modifications non synchronisées : $count';
  }

  @override
  String get offlineReadBanner => 'Hors ligne. Dernière liste enregistrée.';

  @override
  String get chatImportRecipeCta => 'Importer une recette';

  @override
  String get listsEmptyTitle => 'Vous n’avez encore aucune liste';

  @override
  String get aiConfigRow => 'Modèle Pora-AI personnalisé';

  @override
  String get aiConfigRowSubtitle => 'Votre clé OpenRouter et vos modèles';

  @override
  String get aiConfigTitle => 'Modèle Pora-AI';

  @override
  String get aiConfigIntro =>
      'Connectez votre propre clé API OpenRouter et choisissez les modèles de Pora-AI. Laissez un champ vide pour utiliser la valeur par défaut de l\'application.';

  @override
  String get aiConfigApiKeyLabel => 'Clé API OpenRouter';

  @override
  String get aiConfigApiKeyHint => 'sk-or-...';

  @override
  String get aiConfigModelsSection => 'Modèles';

  @override
  String get aiConfigPoraModelLabel => 'Modèle PORA-AI';

  @override
  String get aiConfigPoraModelHint => 'ex. openai/gpt-4o-mini';

  @override
  String get aiConfigTipsModelLabel => 'Modèle des conseils (Tips)';

  @override
  String get aiConfigTipsModelHint => 'Vide — comme par défaut';

  @override
  String get aiConfigNeedKeyNote =>
      'Saisissez votre clé API pour choisir des modèles';

  @override
  String get aiConfigReset => 'Réinitialiser par défaut';

  @override
  String get aiConfigSaved => 'Paramètres Pora-AI enregistrés';

  @override
  String get aiConfigResetDone => 'Paramètres Pora-AI par défaut restaurés';

  @override
  String get aiConfigInfoTitle => 'Comment connecter votre modèle';

  @override
  String get aiConfigInfoBody =>
      '1. Créez un compte gratuit sur openrouter.ai.\n2. Ouvrez Keys, créez une nouvelle clé API et collez-la ici.\n3. Sur openrouter.ai/models, copiez un identifiant de modèle (par exemple openai/gpt-4o-mini ou anthropic/claude-3.5-sonnet).\n4. Collez l\'identifiant dans le champ PORA-AI. Le champ Tips est facultatif — laissez-le vide pour réutiliser le modèle par défaut avec votre clé.\n\nVotre clé est stockée uniquement sur cet appareil et sert uniquement à vos requêtes Pora-AI.';

  @override
  String get aiConfigInfoClose => 'Compris';

  @override
  String get supportEmptyError => 'Veuillez d\'abord écrire un message';

  @override
  String get supportSent => 'Message envoyé — nous vous répondrons bientôt';

  @override
  String get supportFailed => 'Impossible d’envoyer le message';

  @override
  String get feedbackKindProblem => 'Problème';

  @override
  String get feedbackKindIdea => 'Idée';

  @override
  String get feedbackKindOther => 'Autre';

  @override
  String get feedbackHintProblem =>
      'Décrivez ce qui s’est mal passé et les étapes pour le reproduire...';

  @override
  String get feedbackHintIdea =>
      'Décrivez la fonctionnalité que vous aimeriez avoir...';

  @override
  String get supportSheetHint => 'Décrivez votre problème ou votre avis...';

  @override
  String get shortcutAddItem => 'Ajouter un article';

  @override
  String importantReminderTitle(String product) {
    return 'Acheter $product';
  }

  @override
  String importantReminderFrom(String user) {
    return 'de $user';
  }

  @override
  String get importantReminderBody => 'Marquer comme acheté une fois fait';

  @override
  String get importantReminderMarkBought => 'Acheté';

  @override
  String get liveActivityTestRow => 'Tester Live Activity';

  @override
  String get liveActivityTestSample => 'Lait';

  @override
  String get listPickerTitle => 'Ajouter à quelle liste ?';

  @override
  String get listPickerEmpty => 'Aucune liste — créez-en une d\'abord';

  @override
  String get predictionsAdded => 'Ajouté à la liste';

  @override
  String get tripNext => 'Ensuite';

  @override
  String get tripChannel => 'Courses en cours';

  @override
  String get shortcutOpenLists => 'Ouvrir les listes';

  @override
  String get shortcutOpenPora => 'Demander à Pora-AI';

  @override
  String insightsPeriodDays(int days) {
    return '$days j';
  }

  @override
  String insightsStreakBest(int days) {
    return 'Record : $days';
  }

  @override
  String get insightsStreakStart =>
      'Ouvrez Pora chaque jour pour lancer une série';

  @override
  String get insightsKpiAdded => 'ajoutés';

  @override
  String get insightsKpiBought => 'achetés';

  @override
  String get insightsKpiCompletion => 'des ajouts achetés';

  @override
  String get insightsKpiActiveDays => 'jours actifs';

  @override
  String get insightsKpiMinutes => 'minutes dans l\'app';

  @override
  String get insightsKpiSessions => 'sessions';

  @override
  String insightsAvgSession(String minutes) {
    return '≈$minutes min par session';
  }

  @override
  String get insightsActivityTitle => 'Ajoutés et achetés';

  @override
  String get insightsActivityEmpty => 'Aucune activité sur cette période';

  @override
  String get insightsHeatmapTitle => 'Activité · 4 dernières semaines';

  @override
  String get insightsLess => 'moins';

  @override
  String get insightsMore => 'plus';

  @override
  String get insightsRhythmTitle => 'Votre rythme';

  @override
  String get insightsPartMorning => 'Matin';

  @override
  String get insightsPartAfternoon => 'Après-midi';

  @override
  String get insightsPartEvening => 'Soir';

  @override
  String get insightsPartNight => 'Nuit';

  @override
  String get insightsPeakMorning => 'Vous êtes surtout actif le matin';

  @override
  String get insightsPeakAfternoon => 'Vous êtes surtout actif l\'après-midi';

  @override
  String get insightsPeakEvening => 'Vous êtes surtout actif le soir';

  @override
  String get insightsPeakNight => 'Vous êtes surtout actif la nuit';

  @override
  String insightsPeakWeekday(String day) {
    return 'Jour le plus actif — $day';
  }

  @override
  String get insightsCategoriesTitle => 'Ce que vous ajoutez';

  @override
  String get insightsDueSoonTitle => 'À racheter bientôt';

  @override
  String get insightsDueNow => 'maintenant';

  @override
  String insightsDueInDays(int days) {
    return 'dans ~$days j';
  }

  @override
  String get insightsTopBoughtTitle => 'Les plus achetés sur la période';

  @override
  String get insightsEngagementTitle => 'Votre usage de Pora';

  @override
  String get insightsKpiListsOpened => 'listes ouvertes';

  @override
  String get insightsKpiListsCreated => 'listes créées';

  @override
  String get insightsKpiRecipes => 'recettes importées';

  @override
  String get insightsKpiAi => 'messages à Pora';

  @override
  String get insightsKpiDeleted => 'articles supprimés';

  @override
  String get insightsAllTimeTitle => 'Depuis le début';

  @override
  String get insightsKpiReminders => 'avec rappel';

  @override
  String get insightsKpiUrgent => 'urgents';

  @override
  String get insightsLocalNote =>
      'Les statistiques d\'usage sont calculées sur votre appareil';

  @override
  String get insightsNoUsageYet => 'Les stats apparaîtront au fil de l\'usage';

  @override
  String get settingsDeleteAccount => 'Supprimer le compte';

  @override
  String get deleteAccountTitle => 'Supprimer le compte ?';

  @override
  String get deleteAccountBody =>
      'Vous serez immédiatement déconnecté de tous les appareils. Après 7 jours, votre profil, vos listes personnelles et vos données d’utilisation seront définitivement supprimés. Pour annuler, connectez-vous pendant ces 7 jours. Les listes familiales partagées restent à la famille ; si vous en êtes propriétaire, elle passe au membre le plus ancien. Le renouvellement de l’abonnement Google Play sera désactivé.';

  @override
  String get deleteAccountConfirmTitle => 'Vraiment supprimer le compte ?';

  @override
  String get deleteAccountConfirmBody =>
      'Après 7 jours, le compte et ses données ne pourront plus être récupérés.';

  @override
  String get deleteAccountScheduled =>
      'Votre compte sera supprimé dans 7 jours. Reconnectez-vous pour annuler';

  @override
  String get deleteAccountFailed => 'Impossible de supprimer le compte';

  @override
  String get chatReportAi => 'Signaler';

  @override
  String get chatReportSent => 'Merci, nous allons examiner cette réponse.';

  @override
  String get chatReportFailed => 'Impossible d’envoyer le signalement';

  @override
  String get aiDisclaimer =>
      'Pora AI peut se tromper. Vérifiez les informations importantes.';

  @override
  String get groupLeaveTitle => 'Quitter cette liste ? Les autres la gardent.';

  @override
  String get groupDeleteOwnerOnly =>
      'Seul le propriétaire peut supprimer cette liste';

  @override
  String get groupDeleteFailed => 'Impossible de supprimer la liste';

  @override
  String get groupLeaveFailed => 'Impossible de quitter la liste';

  @override
  String get listNoProductsTitle => 'Aucun produit pour l’instant';

  @override
  String get listNoProductsSubtitle =>
      'Écrivez ci-dessous ce qu’il faut acheter';

  @override
  String get unitPcs => 'pc';

  @override
  String get unitG => 'g';

  @override
  String get unitKg => 'kg';

  @override
  String get unitMl => 'ml';

  @override
  String get unitL => 'l';

  @override
  String get unitPack => 'paq.';

  @override
  String get sectionProduce => 'Fruits et légumes';

  @override
  String get sectionDairy => 'Produits laitiers';

  @override
  String get sectionMeat => 'Viande et poisson';

  @override
  String get sectionPantry => 'Épicerie';

  @override
  String get sectionDrinks => 'Boissons';

  @override
  String get sectionBread => 'Pain';

  @override
  String get sectionMisc => 'Divers';

  @override
  String get sectionOther => 'Autre';

  @override
  String get predictionBoughtRegularly => 'Acheté régulièrement';

  @override
  String get predictionBoughtToday => 'acheté aujourd’hui';

  @override
  String get predictionBoughtYesterday => 'acheté hier';

  @override
  String predictionBoughtDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'acheté il y a $days jours',
      one: 'acheté il y a $days jour',
    );
    return '$_temp0';
  }

  @override
  String get homeTitle => 'Listes';

  @override
  String itemsLeft(int count) {
    return 'encore $count';
  }

  @override
  String get allBought => 'Tout est acheté';

  @override
  String get listEmpty => 'Vide';

  @override
  String get haveInviteCode => 'J’ai un code d’invitation';

  @override
  String get sharedList => 'Liste partagée';

  @override
  String get sharedListHint => 'Vous pouvez inviter d’autres personnes';

  @override
  String get quickAddHint => 'Lait 2 l, pain';

  @override
  String get quickAddFailed => 'Ajout impossible';

  @override
  String get changeFailed => 'Enregistrement impossible';

  @override
  String get more => 'Plus';

  @override
  String editItem(String name) {
    return 'Modifier : $name';
  }

  @override
  String get search => 'Rechercher';

  @override
  String get addFromRecipe => 'Ajouter depuis une recette';

  @override
  String get deleteList => 'Supprimer la liste';

  @override
  String get leaveList => 'Quitter la liste';

  @override
  String get shopMode => 'Au magasin';

  @override
  String get shopTaken => 'C’est pris';

  @override
  String shopLater(String name) {
    return 'Plus tard, d’abord $name';
  }

  @override
  String shopUndo(String name) {
    return 'Annuler : $name';
  }

  @override
  String get shopBack => 'Retour à la liste';

  @override
  String get callFamily => 'Demander à la famille';

  @override
  String get callFamilySent => 'Votre famille a été prévenue';

  @override
  String get callFamilyNobody =>
      'Personne dans la famille n’a activé les notifications';

  @override
  String get callFamilyRecent => 'Votre famille est déjà au courant';

  @override
  String get callFamilyFailed => 'Impossible de prévenir la famille';

  @override
  String shopAdded(String names) {
    return 'Ajouté : $names';
  }

  @override
  String get itemSetsAdd => 'Ajouter un ensemble';

  @override
  String get itemSetsSave => 'Enregistrer comme ensemble';

  @override
  String get itemSetsTitle => 'Ensembles';

  @override
  String get itemSetsMine => 'Mes ensembles';

  @override
  String get itemSetsBuiltin => 'Ensembles prêts';

  @override
  String get itemSetsPersonal => 'Personnel';

  @override
  String get itemSetsAlready => 'Déjà dans la liste';

  @override
  String itemSetsAddCount(int count) {
    return 'Ajouter $count';
  }

  @override
  String itemSetsAdded(int count) {
    return 'Articles ajoutés : $count';
  }

  @override
  String get itemSetsName => 'Nom';

  @override
  String get itemSetsItems => 'Articles séparés par des virgules';

  @override
  String get itemSetsSaveAction => 'Enregistrer';

  @override
  String get itemSetsEdit => 'Modifier';

  @override
  String get itemSetsDelete => 'Supprimer';

  @override
  String itemSetsDeleteConfirm(String name) {
    return 'Supprimer l’ensemble « $name » ?';
  }

  @override
  String get itemSetsLimit =>
      'Vous avez déjà 50 ensembles : supprimez ceux qui ne servent plus';

  @override
  String get itemSetsSaved => 'Ensemble enregistré';

  @override
  String get itemSetsEmpty => 'Pas encore d’ensembles à vous';

  @override
  String get itemSetsLoadFailed => 'Impossible de charger vos ensembles';

  @override
  String get setBbqName => 'Barbecue';

  @override
  String get setBbqItems =>
      'Viande 1 kg, Oignons 500 g, Charbon 1 pack, Ketchup, Galettes, Légumes';

  @override
  String get setBreakfastName => 'Petits-déjeuners de la semaine';

  @override
  String get setBreakfastItems =>
      'Œufs 10 pcs, Lait 2 l, Pain, Fromage, Fromage blanc, Fruits';

  @override
  String get setCleaningName => 'Ménage';

  @override
  String get setCleaningItems =>
      'Liquide vaisselle, Éponges 1 pack, Sacs poubelle 1 pack, Essuie-tout, Nettoyant sol';

  @override
  String get setBakingName => 'Pâtisserie';

  @override
  String get setBakingItems =>
      'Farine 1 kg, Sucre 1 kg, Œufs 10 pcs, Beurre, Levure chimique';

  @override
  String get setTripName => 'Pour la route';

  @override
  String get setTripItems => 'Eau 2 l, Sandwichs, Fruits, Lingettes, En-cas';

  @override
  String get joinListTitle => 'Code d’invitation';

  @override
  String get joinListHint =>
      'La personne qui vous invite le trouve dans le menu de la liste, « Inviter ».';

  @override
  String get joinListFailed => 'Ce code d’invitation n’est pas valide';

  @override
  String get loadFailed => 'Impossible de charger vos listes';

  @override
  String get itemRemind => 'Me le rappeler';

  @override
  String get notifyAboutItem => 'Prévenir les autres';

  @override
  String get homeWidgetEmpty => 'Aucune liste pour le moment';

  @override
  String get premiumTitle => 'Pora Premium';

  @override
  String get premiumHeadline => 'Plus d’aide pour vos courses';

  @override
  String get premiumActive => 'Premium est actif';

  @override
  String get premiumSettingsSubtitle => 'AI Pora et listes illimitées';

  @override
  String get premiumFeatureAi => 'AI Pora';

  @override
  String get premiumFeatureAiSub => 'Chat et conseils personnalisés';

  @override
  String get premiumFeatureLists => 'Listes illimitées';

  @override
  String premiumListsUsage(int used, int limit) {
    return '$used listes gratuites utilisées sur $limit';
  }

  @override
  String get premiumFeatureRecipes => 'Import de recettes';

  @override
  String get premiumFeatureRecipesSub =>
      'Les ingrédients d’un lien vont dans la liste, et l’IA les nettoie et les traduit';

  @override
  String get premiumSubscribe => 'S’abonner';

  @override
  String get premiumTryFree => 'Essayer gratuitement';

  @override
  String premiumTrial(String period) {
    return 'Essai gratuit : $period';
  }

  @override
  String premiumTerms(String price) {
    return '$price. L’abonnement est renouvelé automatiquement jusqu’à son annulation dans Google Play.';
  }

  @override
  String premiumTermsTrial(String trial, String price) {
    return 'Essai gratuit : $trial, puis $price. L’abonnement est renouvelé automatiquement. Annulez dans Google Play avant la fin de l’essai pour ne pas être débité.';
  }

  @override
  String get premiumRestore => 'Restaurer les achats';

  @override
  String get premiumManage => 'Gérer dans Google Play';

  @override
  String premiumRenewsOn(String date) {
    return 'Renouvellement le $date';
  }

  @override
  String premiumActiveUntil(String date) {
    return 'Actif jusqu’au $date';
  }

  @override
  String get premiumPaymentProblem => 'Problème de paiement';

  @override
  String get premiumPaymentProblemSub =>
      'Mettez à jour votre moyen de paiement dans Google Play pour garder Premium';

  @override
  String get premiumUnavailable =>
      'Les abonnements ne sont pas encore disponibles sur cet appareil';

  @override
  String get premiumPlansFailed =>
      'Impossible de charger les prix depuis Google Play';

  @override
  String get premiumNoticeActivated => 'Premium est activé. Merci !';

  @override
  String get premiumNoticePending =>
      'Le paiement est en cours. Premium sera activé ensuite';

  @override
  String get premiumNoticeDelayed =>
      'Achat pas encore confirmé. Premium sera activé au retour de la connexion';

  @override
  String get premiumNoticeOtherAccount =>
      'Cet abonnement est lié à un autre compte Pora';

  @override
  String get premiumNoticeNothing => 'Aucun abonnement actif trouvé';

  @override
  String get premiumNoticeFailed => 'L’achat n’a pas abouti. Réessayez';

  @override
  String get premiumFeatureWeekMenu => 'Menu de la semaine';

  @override
  String get premiumFeatureWeekMenuSub =>
      'L’IA planifie les repas et ce qu’il faut acheter';

  @override
  String get premiumFreeKept =>
      'Sans abonnement, vous gardez les listes familiales, le mode magasin et la synchronisation entre appareils.';

  @override
  String get premiumHowTitle => 'Comment fonctionne l’abonnement';

  @override
  String get premiumHowCancel => 'Résiliable à tout moment';

  @override
  String get premiumHowCancelSub =>
      'Dans Google Play. Premium reste actif jusqu’à la fin de la période payée';

  @override
  String get premiumHowAccount => 'Lié à votre compte Pora';

  @override
  String get premiumHowAccountSub =>
      'Connectez-vous sur un nouvel appareil : Premium s’active tout seul';

  @override
  String get premiumHowPersonal => 'Premium pour vous ou votre famille';

  @override
  String get premiumHowPersonalSub =>
      'Le forfait familial couvre aussi les membres de votre famille. Les listes partagées restent gratuites avec tous les forfaits';

  @override
  String periodDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: 'jour',
    );
    return '$_temp0';
  }

  @override
  String periodMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mois',
      one: 'mois',
    );
    return '$_temp0';
  }

  @override
  String periodYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ans',
      one: 'an',
    );
    return '$_temp0';
  }

  @override
  String get weekMenuTitle => 'Menu de la semaine';

  @override
  String get weekMenuCuisine => 'Cuisine';

  @override
  String get weekMenuCuisineHint => 'Au choix';

  @override
  String get weekMenuWishes => 'Préférences';

  @override
  String get weekMenuWishesHint => 'Par exemple sans poisson, rapide';

  @override
  String get weekMenuPeople => 'Portions';

  @override
  String get weekMenuGenerate => 'Créer le menu';

  @override
  String get weekMenuContinue => 'Continuer';

  @override
  String get weekMenuFailed => 'Le menu n’est pas complet';

  @override
  String weekMenuPortion(String size) {
    return 'Portion $size';
  }

  @override
  String get weekMenuToBuy => 'À acheter';

  @override
  String get weekMenuHave => 'Déjà acheté ou dans une liste';

  @override
  String weekMenuDishes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plats',
      one: '1 plat',
    );
    return '$_temp0';
  }

  @override
  String get mealBreakfast => 'Petit-déjeuner';

  @override
  String get mealLunch => 'Déjeuner';

  @override
  String get mealDinner => 'Dîner';

  @override
  String get listActionsApply => 'Appliquer';

  @override
  String listActionsCreate(String name) {
    return 'Nouvelle liste : $name';
  }

  @override
  String listActionsBought(String name) {
    return 'Acheté : $name';
  }

  @override
  String listActionsNotBought(String name) {
    return 'À racheter : $name';
  }

  @override
  String listActionsDelete(String name) {
    return 'Supprimer : $name';
  }

  @override
  String get exitConfirmTitle => 'Quitter Pora ?';

  @override
  String get exitConfirmAction => 'Quitter';

  @override
  String get askBeforeExit => 'Demander avant de quitter';

  @override
  String get settingsSounds => 'Sons';

  @override
  String get settingsHaptics => 'Vibrations';

  @override
  String get hintsNext => 'Suivant';

  @override
  String get hintsDone => 'Compris';

  @override
  String get hintsSkip => 'Passer';

  @override
  String hintsStep(int current, int total) {
    return '$current / $total';
  }

  @override
  String get hintHomeNewListTitle => 'Créez une liste';

  @override
  String get hintHomeNewListBody =>
      'Créez des listes séparées pour les courses, la maison ou une fête. Vous pouvez partager chacune avec votre famille.';

  @override
  String get hintHomeListTitle => 'Votre liste';

  @override
  String get hintHomeListBody =>
      'Touchez pour l’ouvrir. Les images montrent ce qu’il reste à acheter. Le menu à trois points permet d’inviter la famille ou de supprimer la liste.';

  @override
  String get hintHomeBellTitle => 'Notifications';

  @override
  String get hintHomeBellBody =>
      'Les rappels et les nouvelles de vos listes et de votre famille s’affichent ici.';

  @override
  String get hintListAddTitle => 'Ajoutez des produits';

  @override
  String get hintListAddBody =>
      'Tapez ce qu’il faut acheter et appuyez sur Entrée. Séparez plusieurs produits par des virgules : lait 2 l, pain.';

  @override
  String get hintListTileTitle => 'Cochez ce qui est acheté';

  @override
  String get hintListTileBody =>
      'Touchez un produit dès qu’il est dans le panier, touchez encore pour l’annuler. Appui long pour le modifier.';

  @override
  String get hintListShopTitle => 'Au magasin';

  @override
  String get hintListShopBody =>
      'Affiche un produit à la fois avec un grand bouton, pour cocher d’une seule main.';

  @override
  String get hintListMoreTitle => 'Plus d’actions';

  @override
  String get hintListMoreBody =>
      'Rechercher dans la liste, utiliser des ensembles de produits et inviter la famille.';

  @override
  String get hintListRecipeTitle => 'Des produits depuis une recette';

  @override
  String get hintListRecipeBody =>
      'Collez le lien d’une recette et ses ingrédients vont dans la liste. Inclus dans Premium.';

  @override
  String get hintShopTakeTitle => 'Produit trouvé ?';

  @override
  String get hintShopTakeBody =>
      'Touchez « C’est pris » et le suivant apparaît. En cas d’erreur, le bouton qui s’affiche au-dessus permet de le remettre. L’écran reste allumé.';

  @override
  String get hintShopLaterTitle => 'Pas encore au bon rayon ?';

  @override
  String get hintShopLaterBody =>
      'Reportez le produit : il passe à la fin et le suivant apparaît.';

  @override
  String get hintPoraSoonTitle => 'Bientôt épuisé';

  @override
  String get hintPoraSoonBody =>
      'Pora remarque à quelle fréquence vous achetez vos produits et vous dit quand en racheter. Les suggestions arrivent après quelques achats.';

  @override
  String get hintPoraInsightsTitle => 'Analyses';

  @override
  String get hintPoraInsightsBody =>
      'Voyez ce que vous achetez le plus et à quelle fréquence. Non inclus dans tous les forfaits Premium.';

  @override
  String get hintPoraChatTitle => 'Assistant';

  @override
  String get hintPoraChatBody =>
      'Il propose quoi cuisiner et ajoute les produits à une liste. Il peut se tromper : vérifiez ce qui est important. Inclus dans Premium.';

  @override
  String get hintPoraMenuTitle => 'Menu de la semaine';

  @override
  String get hintPoraMenuBody =>
      'Pora prépare un menu pour sept jours et ajoute les produits manquants à une liste. Non inclus dans tous les forfaits Premium.';

  @override
  String get helpTitle => 'Aide';

  @override
  String get helpReplayHints => 'Revoir les astuces';

  @override
  String get helpReplayHintsSubtitle =>
      'Dans les listes, le mode magasin et l’onglet Pora';

  @override
  String get helpReplayHintsDone =>
      'Les conseils s’afficheront à la prochaine ouverture de ces écrans';

  @override
  String get helpFaqTitle => 'Questions et réponses';

  @override
  String get helpFaqAddManyQ =>
      'Comment ajouter plusieurs produits d’un coup ?';

  @override
  String get helpFaqAddManyA =>
      'Écrivez-les sur une ligne, séparés par des virgules, par exemple : lait 2 l, pain, œufs 10. Les quantités et unités sont reconnues automatiquement.';

  @override
  String get helpFaqBoughtQ => 'Comment marquer un produit comme acheté ?';

  @override
  String get helpFaqBoughtA =>
      'Touchez sa vignette dans la liste. Touchez encore pour l’annuler. Pour changer la quantité ou d’autres détails, appuyez longuement sur la vignette.';

  @override
  String get helpFaqShareQ => 'Comment partager une liste avec ma famille ?';

  @override
  String get helpFaqShareA =>
      'Ouvrez la liste, touchez le menu à trois points et choisissez Inviter. Envoyez le code ou le lien à votre famille. Pour rejoindre la liste de quelqu’un, touchez « J’ai un code d’invitation » sur l’écran des listes.';

  @override
  String get helpFaqShopModeQ => 'Qu’est-ce que le mode magasin ?';

  @override
  String get helpFaqShopModeA =>
      'Un écran pour le magasin : un produit à la fois et un grand bouton pour le cocher. Il s’ouvre avec le bouton Au magasin dans une liste.';

  @override
  String get helpFaqPoraQ => 'Que montre l’onglet Pora ?';

  @override
  String get helpFaqPoraA =>
      'Les produits qui seront bientôt épuisés, selon la fréquence de vos achats. Ajoutez-les à une liste d’un seul geste.';

  @override
  String get helpFaqRecipeQ => 'Comment ajouter les produits d’une recette ?';

  @override
  String get helpFaqRecipeA =>
      'Ouvrez une liste, touchez « Ajouter depuis une recette », collez le lien et touchez « Analyser ». Décochez ce que vous avez déjà à la maison et ajoutez le reste. Sur Android, vous pouvez partager un lien avec Pora depuis le navigateur : il sera déjà rempli à l’ouverture de l’import. L’import de recettes est inclus dans Premium.';

  @override
  String get helpFaqPremiumQ =>
      'Qu’est-ce qui est gratuit et qu’est-ce qui est dans Premium ?';

  @override
  String get helpFaqPremiumA =>
      'Gratuit : listes familiales, rappels, mode magasin et synchronisation entre appareils. Premium : listes illimitées, import de recettes et assistant. Le menu de la semaine et les analyses ne sont pas inclus dans tous les forfaits.';

  @override
  String get helpFaqBoughtGoneQ => 'Où vont les produits achetés ?';

  @override
  String get helpFaqBoughtGoneA =>
      'Environ un jour après l’achat, ils disparaissent tout seuls de la liste. Les produits avec un rappel répété restent et reviennent dans les achats.';

  @override
  String get helpFaqSetsQ => 'Comment rajouter vite les mêmes produits ?';

  @override
  String get helpFaqSetsA =>
      'Enregistrez-les comme ensemble : ouvrez la liste, touchez le menu à trois points et choisissez « Enregistrer comme ensemble ». Ajoutez-les ensuite tous d’un coup avec « Ajouter un ensemble ».';

  @override
  String get helpFaqOfflineQ => 'Pora fonctionne-t-il sans Internet ?';

  @override
  String get helpFaqOfflineA =>
      'Les listes déjà ouvertes restent visibles hors ligne. Vous pouvez cocher, modifier et supprimer des produits : les changements partent au retour de la connexion. Pour ajouter un nouveau produit, il faut une connexion.';

  @override
  String get helpFaqDeleteAccountQ => 'Comment supprimer mon compte ?';

  @override
  String get helpFaqDeleteAccountA =>
      'Ouvrez l’onglet Profil et touchez Supprimer le compte en bas. Vos données sont supprimées après 7 jours. Connectez-vous avant pour annuler.';

  @override
  String get authPasswordSignIn =>
      'Se connecter avec identifiant et mot de passe';

  @override
  String get passwordSignInTitle => 'Identifiant et mot de passe';

  @override
  String get passwordSignInSubtitle =>
      'Saisissez votre identifiant et votre mot de passe.';

  @override
  String get passwordSignInButton => 'Se connecter';

  @override
  String get passwordRegisterTitle => 'Nouveau compte';

  @override
  String get passwordRegisterSubtitle =>
      'Choisissez un identifiant et un mot de passe. Ni téléphone ni e-mail requis.';

  @override
  String get passwordRegisterButton => 'Créer le compte';

  @override
  String get passwordToRegister => 'Pas de compte ? En créer un';

  @override
  String get passwordToSignIn => 'Déjà un compte ? Se connecter';

  @override
  String get passwordNoRecovery =>
      'Conservez votre mot de passe : sans lui, ce compte est irrécupérable.';

  @override
  String get socialDivider => 'Ou continuer avec';

  @override
  String socialSignInWith(String provider) {
    return 'Se connecter avec $provider';
  }

  @override
  String get passwordForgot => 'Mot de passe oublié ?';

  @override
  String get passwordRecoverHint =>
      'Conservez votre mot de passe. Pour pouvoir récupérer l’accès, associez ensuite Telegram : Profil, Identifiant et mot de passe.';

  @override
  String get socialTelegramSubtitle =>
      'Appuyez sur Démarrer dans le bot Pora. Il enverra un code : revenez avec son bouton ou saisissez le code ici.';

  @override
  String get socialWaitSubtitle =>
      'Confirmez la connexion dans le navigateur. Vous reviendrez ensuite ici.';

  @override
  String socialOpenAgain(String provider) {
    return 'Rouvrir $provider';
  }

  @override
  String get socialRecoverTitle => 'Récupérer l’accès';

  @override
  String get socialRecoverButton => 'Enregistrer et se connecter';

  @override
  String get socialLinkTitle => 'Associer Telegram';

  @override
  String get socialLinkButton => 'Associer';

  @override
  String get socialContinue => 'Continuer';

  @override
  String get socialCodeInvalid =>
      'Le code est incorrect ou a expiré. Vérifiez-le ou recommencez';

  @override
  String get socialTaken =>
      'Ce compte est déjà associé à un autre utilisateur Pora';

  @override
  String get socialNotLinked =>
      'Ce Telegram n’est associé à aucun compte Pora. Connectez-vous autrement ou créez un compte';

  @override
  String get socialUnavailable =>
      'Ce mode de connexion est indisponible pour le moment';

  @override
  String get socialCancelled => 'Connexion annulée';

  @override
  String get telegramRecovery => 'Récupération via Telegram';

  @override
  String get telegramLinkHint =>
      'Associez Telegram pour réinitialiser un mot de passe oublié';

  @override
  String get telegramLinkedHint => 'Appuyez pour associer un autre compte';

  @override
  String get telegramLinkedBadge => 'Associé';

  @override
  String get telegramLinked => 'Telegram associé';

  @override
  String get passwordLoginLabel => 'Identifiant';

  @override
  String get passwordLabel => 'Mot de passe';

  @override
  String get passwordNewLabel => 'Nouveau mot de passe';

  @override
  String get passwordCurrentLabel => 'Mot de passe actuel';

  @override
  String get passwordShow => 'Afficher le mot de passe';

  @override
  String get passwordHide => 'Masquer le mot de passe';

  @override
  String get passwordLoginInvalid =>
      '3 à 32 caractères : lettres latines, chiffres, point, tiret, tiret bas';

  @override
  String get passwordTooShort => 'Au moins 8 caractères';

  @override
  String get passwordTooLong => 'Le mot de passe est trop long';

  @override
  String get passwordSameAsLogin =>
      'Le mot de passe doit être différent de l\'identifiant';

  @override
  String get passwordRequired => 'Saisissez votre mot de passe';

  @override
  String get passwordWrong => 'Identifiant ou mot de passe incorrect';

  @override
  String get passwordCurrentWrong => 'Le mot de passe actuel est incorrect';

  @override
  String get passwordLoginTaken => 'Cet identifiant est déjà pris';

  @override
  String get signInFailed => 'Connexion impossible';

  @override
  String get passwordSettingsSubtitle => 'Pour se connecter sans code';

  @override
  String get passwordSaved => 'Mot de passe enregistré';

  @override
  String get quickSignInTitle => 'Connexion rapide';

  @override
  String quickSignInMethod(String method) {
    String _temp0 = intl.Intl.selectLogic(method, {
      'faceId': 'Face ID',
      'touchId': 'Touch ID',
      'screenLock': 'Verrouillage de l\'écran',
      'other': 'Empreinte ou visage',
    });
    return '$_temp0';
  }

  @override
  String quickSignInButton(String method) {
    String _temp0 = intl.Intl.selectLogic(method, {
      'faceId': 'Se connecter avec Face ID',
      'touchId': 'Se connecter avec Touch ID',
      'screenLock': 'Se connecter avec le code de l\'écran',
      'other': 'Se connecter par empreinte ou visage',
    });
    return '$_temp0';
  }

  @override
  String get quickSignInReason =>
      'Confirmez votre identité pour vous connecter à Pora';

  @override
  String get quickSignInExpired =>
      'La connexion enregistrée a expiré. Connectez-vous normalement';

  @override
  String get quickSignInLocked =>
      'Trop de tentatives. Déverrouillez l\'écran avec votre code et réessayez';

  @override
  String get quickSignInUnavailable =>
      'Impossible de vérifier votre identité sur cet appareil';

  @override
  String get logoutTitle => 'Se déconnecter ?';

  @override
  String get logoutKeepBody =>
      'La connexion rapide est activée : vous pourrez revenir sans mot de passe ni code. Oubliez le compte si une autre personne utilise l\'appareil.';

  @override
  String get logoutKeep => 'Se déconnecter';

  @override
  String get logoutForget => 'Se déconnecter et oublier le compte';

  @override
  String premiumActivePlan(String plan) {
    return 'Premium est actif : $plan';
  }

  @override
  String premiumAiLeft(int percent) {
    return 'Quota AI restant : $percent %';
  }

  @override
  String get premiumAiLeftSub => 'Renouvelé le premier jour du mois prochain';

  @override
  String premiumPlanAi(int count) {
    return 'Environ $count requêtes AI par mois';
  }

  @override
  String get insightsEntrySubtitle =>
      'Ce que vous achetez le plus et à quelle fréquence';

  @override
  String searchAddItem(String name) {
    return 'Ajouter « $name »';
  }

  @override
  String get renameList => 'Renommer la liste';

  @override
  String get premiumHowCancelSubNeutral =>
      'Là où vous vous êtes abonné. Premium reste actif jusqu’à la fin de la période payée';

  @override
  String get premiumPaymentProblemSubNeutral =>
      'Mettez à jour votre moyen de paiement là où vous vous êtes abonné pour garder Premium';

  @override
  String get deleteAccountBodyNeutral =>
      'Vous serez immédiatement déconnecté de tous les appareils. Après 7 jours, votre profil, vos listes personnelles et vos données d’utilisation seront définitivement supprimés. Pour annuler, connectez-vous pendant ces 7 jours. Les listes familiales partagées restent à la famille ; si vous en êtes propriétaire, elle passe au membre le plus ancien. Le renouvellement de l’abonnement sera désactivé.';

  @override
  String premiumPlanFamily(int count) {
    return 'Premium pour la famille : jusqu’à $count personnes, quota AI commun';
  }

  @override
  String get premiumShared => 'Un membre de votre famille paie cet abonnement';

  @override
  String get premiumChangePlan => 'Changer de forfait';

  @override
  String get premiumChangePlanHint =>
      'Le nouveau forfait prend effet immédiatement. Google Play déduit le temps déjà payé';

  @override
  String premiumNotInPlan(String feature) {
    return '« $feature » n’est pas inclus dans votre forfait';
  }

  @override
  String premiumOnlyInPlans(String plans) {
    return 'Seulement avec les forfaits : $plans';
  }

  @override
  String get premiumNoticeOtherGoogle =>
      'Cet abonnement est lié à un autre compte Google. Le forfait ne peut être changé que depuis ce compte';

  @override
  String get premiumPopular => 'Le plus populaire';

  @override
  String get legalTerms => 'Conditions d’utilisation';

  @override
  String get legalRights => 'Droits d’auteur';

  @override
  String errorLine(String title, String hint) {
    return '$title. $hint';
  }

  @override
  String get errorNetwork => 'Pas de connexion internet';

  @override
  String get errorNetworkHint => 'Vérifiez votre connexion et réessayez';

  @override
  String get errorTimeout => 'Le serveur met trop de temps à répondre';

  @override
  String get errorTimeoutHint => 'Réessayez dans une minute';

  @override
  String get errorServer => 'Pora est momentanément indisponible';

  @override
  String get errorServerHint => 'Réessayez dans quelques minutes';

  @override
  String get errorUnknown => 'Un problème est survenu';

  @override
  String get errorUnknownHint =>
      'Réessayez. Si cela ne suffit pas, écrivez à l’assistance';

  @override
  String get errorSession => 'Vous devez vous reconnecter';

  @override
  String get errorSessionHint => 'Déconnectez-vous puis reconnectez-vous';

  @override
  String get errorForbidden => 'Accès refusé';

  @override
  String get errorForbiddenHint =>
      'Demandez l’accès au propriétaire de la liste';

  @override
  String get errorNotFound => 'Cet élément n’existe plus';

  @override
  String get errorNotFoundHint => 'Un membre l’a peut-être supprimé';

  @override
  String get errorConflict => 'Les données ont déjà changé';

  @override
  String get errorConflictHint => 'Actualisez l’écran et réessayez';

  @override
  String get errorInvalid => 'Une information est incorrecte';

  @override
  String get errorInvalidHint => 'Vérifiez les informations et réessayez';

  @override
  String get errorFile => 'Le fichier est trop volumineux';

  @override
  String get errorFileHint => 'Choisissez un fichier plus petit';

  @override
  String get errorRate => 'Trop de tentatives';

  @override
  String get errorRateHint => 'Patientez un peu et réessayez';

  @override
  String get errorStorage => 'Enregistrement impossible sur l’appareil';

  @override
  String get errorStorageHint =>
      'Vérifiez l’espace libre et relancez l’application';

  @override
  String get errorNotSaved => 'Ces données ne sont pas encore téléchargées';

  @override
  String get errorNotSavedHint => 'Connectez-vous à internet pour les voir';

  @override
  String get errorListLimit => 'Vous ne pouvez plus créer de listes';

  @override
  String get errorListLimitHint =>
      'Supprimez une liste ou choisissez une offre Premium';

  @override
  String get errorAiLimit => 'La limite d’AI Pora du jour est atteinte';

  @override
  String get errorAiLimitHint => 'Vous pourrez continuer demain';

  @override
  String get errorAiBudget => 'La limite d’AI Pora du mois est atteinte';

  @override
  String get errorAiBudgetHint => 'Elle sera renouvelée le premier du mois';

  @override
  String get errorAiDown => 'AI Pora ne répond pas pour le moment';

  @override
  String get errorAiKey => 'Le service d’IA a refusé votre clé';

  @override
  String get errorAiKeyHint =>
      'Vérifiez la clé et le solde dans les réglages IA';

  @override
  String get errorPremium => 'Disponible avec Premium';

  @override
  String get errorPremiumHint => 'Choisissez une offre pour continuer';

  @override
  String get errorPlan => 'Non inclus dans votre offre';

  @override
  String get errorPlanHint => 'Changez d’offre pour continuer';

  @override
  String get errorSeePlans => 'Voir les offres';

  @override
  String get errorPurchase => 'Google Play n’a pas confirmé l’achat';

  @override
  String get errorPurchaseHint => 'Patientez un peu et restaurez les achats';

  @override
  String get errorPurchaseTaken =>
      'Cet abonnement est lié à un autre compte Pora';

  @override
  String get errorPurchaseTakenHint =>
      'Connectez-vous au compte utilisé pour l’achat';

  @override
  String get errorBilling => 'Le paiement est momentanément indisponible';

  @override
  String get errorRecipeLink => 'Ce lien ne semble pas valide';

  @override
  String get errorRecipeLinkHint =>
      'Copiez l’adresse complète de la page de la recette';

  @override
  String get errorRecipePage => 'La page de la recette ne s’ouvre pas';

  @override
  String get errorRecipePageHint => 'Vérifiez le lien ou collez-en un autre';

  @override
  String get errorRecipeEmpty => 'Aucun ingrédient trouvé sur cette page';

  @override
  String get errorRecipeEmptyHint =>
      'Collez le lien d’une page avec la recette complète';

  @override
  String get errorRecipeVideo => 'Impossible de lire la recette de cette vidéo';

  @override
  String get errorRecipeVideoHint =>
      'Choisissez une vidéo avec les ingrédients en description';

  @override
  String get errorCodeWrong => 'Ce code n’est pas valide';

  @override
  String get errorCodeWrongHint => 'Vérifiez-le ou demandez-en un nouveau';

  @override
  String get errorCodeExpired => 'Ce code a expiré';

  @override
  String get errorCodeExpiredHint => 'Demandez un nouveau code';

  @override
  String get errorPhone => 'Le numéro de téléphone est incorrect';

  @override
  String get errorRecipePartly => 'Certains produits n’ont pas été ajoutés';

  @override
  String get errorRecipePartlyHint =>
      'Vérifiez la liste et ajoutez ceux qui manquent';

  @override
  String get chatApplyRetryHint =>
      'Appuyez à nouveau sur le bouton pour terminer';

  @override
  String get errorChatApply =>
      'Certaines modifications n’ont pas été appliquées';

  @override
  String get errorNotify => 'Impossible d\'envoyer la notification';

  @override
  String get errorNotifications => 'Impossible de charger les notifications';

  @override
  String get errorInviteCode => 'Impossible de créer l\'invitation';

  @override
  String get errorInviteCodeHint =>
      'Vérifiez le code ou demandez-en un nouveau';

  @override
  String get errorCodeSend => 'Impossible d\'envoyer le code';

  @override
  String get errorCodeSent => 'Code renvoyé';

  @override
  String get friendsTitle => 'Amis';

  @override
  String get friendsLoadFailed => 'Impossible de charger vos amis';

  @override
  String get friendsEmptyTitle => 'Ajoutez votre premier ami';

  @override
  String get friendsEmptyHint =>
      'Invitez vos amis dans vos listes sans lien ni code et voyez à quelle fréquence ils font les courses.';

  @override
  String get friendsIncomingTitle => 'Demandes d’ami';

  @override
  String get friendsInvitationsTitle => 'Invitations à des listes';

  @override
  String friendsInvitedBy(String name) {
    return 'Invitation de $name';
  }

  @override
  String get friendsAccept => 'Accepter';

  @override
  String get friendsDecline => 'Refuser';

  @override
  String friendsWeek(int added, int bought) {
    return '7 derniers jours : $added ajoutés, $bought achetés';
  }

  @override
  String get friendsWeekNone => 'Rien ces 7 derniers jours';

  @override
  String get friendsSuggestionsTitle => 'Dans vos listes';

  @override
  String get friendsAdd => 'Ajouter';

  @override
  String get friendsAddAsFriend => 'Ajouter en ami';

  @override
  String get friendsWaitingTitle => 'En attente de réponse';

  @override
  String get friendsCancelRequest => 'Retirer';

  @override
  String get friendsMyCode => 'Votre code';

  @override
  String get friendsMyCodeHint =>
      'Envoyez-le à un ami. Il le saisit une fois, ensuite plus besoin de code.';

  @override
  String get friendsShareCode => 'Partager le code';

  @override
  String friendsShareText(String code) {
    return 'Ajoutez-moi en ami sur Pora : « Amis », code $code';
  }

  @override
  String get friendsAddTitle => 'Ajouter avec un code';

  @override
  String get friendsCodePlaceholder => 'Code de votre ami';

  @override
  String get friendsCodeWrong => 'Ce code n’existe pas';

  @override
  String get friendsRequestSent => 'Demande envoyée';

  @override
  String get friendsNowFriends => 'Vous êtes maintenant amis';

  @override
  String get friendsRequestExists =>
      'Demande déjà envoyée ou vous êtes déjà amis';

  @override
  String get friendsOwnCode => 'C’est votre propre code';

  @override
  String get friendsOwnCodeHint => 'Saisissez le code de votre ami';

  @override
  String get friendsShareActivity => 'Montrer mon activité à mes amis';

  @override
  String get friendsShareActivityHint =>
      'Vos amis voient combien d’articles vous ajoutez et achetez. Les noms ne sont visibles que des membres de vos listes partagées, qui y voient toujours l’activité.';

  @override
  String get friendsNoName => 'Sans nom';

  @override
  String get friendsInvite => 'Inviter dans une liste';

  @override
  String get friendsInviteTitle => 'Inviter des amis';

  @override
  String get friendsInviteSent => 'Invitation envoyée';

  @override
  String get friendsInviteExists => 'Déjà invité ou membre de la liste';

  @override
  String get friendsAlreadyInList => 'Dans la liste';

  @override
  String get friendsNoSharedLists => 'Aucune liste partagée pour l’instant';

  @override
  String get friendsRemove => 'Retirer des amis';

  @override
  String get friendsRemoveTitle =>
      'Retirer cet ami ? Les listes partagées restent.';

  @override
  String get friendActivitySharedOnly =>
      'Seules vos listes partagées sont comptées';

  @override
  String get friendActivityRecent => 'Récemment dans vos listes partagées';

  @override
  String get friendActivityRecentEmpty => 'Rien dans vos listes partagées';

  @override
  String friendActivityAdded(String list) {
    return 'Ajouté, $list';
  }

  @override
  String friendActivityBought(String list) {
    return 'Acheté, $list';
  }

  @override
  String get friendActivityFailed => 'Impossible de charger l’activité';

  @override
  String get friendActivityClosed => 'Activité masquée';

  @override
  String get friendActivityClosedHint =>
      'Seuls les amis et les membres des listes partagées la voient';
}
