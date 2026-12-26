import 'package:flutter/foundation.dart';
import 'package:pora/core/internal/localization/l10n/generated/app_localizations.dart';

/// Подписка продаётся только в Google Play. App Store не принимает
/// приложения, которые упоминают чужой магазин, поэтому вне Android тексты
/// его не называют.
bool get mentionsGooglePlay => defaultTargetPlatform == TargetPlatform.android;

extension StoreTexts on AppLocalizations {
  String get cancelSubscriptionHint =>
      mentionsGooglePlay ? premiumHowCancelSub : premiumHowCancelSubNeutral;

  String get paymentProblemHint => mentionsGooglePlay
      ? premiumPaymentProblemSub
      : premiumPaymentProblemSubNeutral;

  String get deleteAccountWarning =>
      mentionsGooglePlay ? deleteAccountBody : deleteAccountBodyNeutral;
}
