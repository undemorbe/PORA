import 'package:pora/core/internal/errors/api_error_code.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/localization/l10n/generated/app_localizations.dart';

/// Что человек может сделать с ошибкой прямо здесь.
enum FailureRemedy {
  /// Повтор того же действия может помочь.
  retry,

  /// Нужен другой тариф.
  plans,

  /// Повтор ничего не изменит: надо исправить ввод или подождать.
  none,
}

/// Ошибка словами для человека: что случилось и что делать.
///
/// Текст сервера и исключения сюда не попадает: он уже записан в лог
/// в `FailureMapper`.
class FailureText {
  const FailureText(this.title, [this.hint, this.remedy = FailureRemedy.none]);

  /// [title] — что не получилось в этом месте экрана («Не удалось сохранить»).
  /// Нужен там, где причина неизвестна и сама по себе ничего не объясняет.
  factory FailureText.of(AppLocalizations l, Failure failure, {String? title}) {
    const retry = FailureRemedy.retry;
    return switch (failure) {
      NetworkFailure() => FailureText(
        l.errorNetwork,
        l.errorNetworkHint,
        retry,
      ),
      TimeoutFailure() => FailureText(
        l.errorTimeout,
        l.errorTimeoutHint,
        retry,
      ),
      CacheMissFailure() => FailureText(
        l.errorNotSaved,
        l.errorNotSavedHint,
        retry,
      ),
      CacheFailure() => FailureText(l.errorStorage, l.errorStorageHint, retry),
      ValidationFailure() => FailureText(l.errorInvalid, l.errorInvalidHint),
      ApiFailure() =>
        _byCode(l, failure.code) ??
            _byStatus(l, failure, title) ??
            _unknown(l, title),
      _ => _unknown(l, title),
    };
  }

  final String title;
  final String? hint;
  final FailureRemedy remedy;

  bool get canRetry => remedy == FailureRemedy.retry;

  /// Одной строкой — для снекбара и подписи под полем.
  String line(AppLocalizations l) {
    final hint = this.hint;
    return hint == null ? title : l.errorLine(title, hint);
  }

  static FailureText _unknown(AppLocalizations l, String? title) => FailureText(
    title ?? l.errorUnknown,
    l.errorUnknownHint,
    FailureRemedy.retry,
  );

  static FailureText? _byCode(AppLocalizations l, ApiErrorCode code) {
    const retry = FailureRemedy.retry;
    const plans = FailureRemedy.plans;
    return switch (code) {
      ApiErrorCode.invalidInput => FailureText(
        l.errorInvalid,
        l.errorInvalidHint,
      ),
      ApiErrorCode.invalidPhone => FailureText(
        l.errorPhone,
        l.errorInvalidHint,
      ),
      ApiErrorCode.otpExpired => FailureText(
        l.errorCodeExpired,
        l.errorCodeExpiredHint,
      ),
      ApiErrorCode.otpIncorrect => FailureText(
        l.errorCodeWrong,
        l.errorCodeWrongHint,
      ),
      ApiErrorCode.invalidCredentials => FailureText(l.passwordWrong),
      ApiErrorCode.loginTaken => FailureText(l.passwordLoginTaken),
      ApiErrorCode.socialCodeInvalid => FailureText(l.socialCodeInvalid),
      ApiErrorCode.socialTaken => FailureText(l.socialTaken),
      ApiErrorCode.socialNotLinked => FailureText(l.socialNotLinked),
      ApiErrorCode.socialUnavailable => FailureText(l.socialUnavailable),
      ApiErrorCode.unauthorized ||
      ApiErrorCode.accessTokenExpired ||
      ApiErrorCode.refreshTokenExpired => FailureText(
        l.errorSession,
        l.errorSessionHint,
      ),
      ApiErrorCode.notFound => FailureText(
        l.errorNotFound,
        l.errorNotFoundHint,
      ),
      ApiErrorCode.forbidden => FailureText(
        l.errorForbidden,
        l.errorForbiddenHint,
      ),
      ApiErrorCode.conflict => FailureText(
        l.errorConflict,
        l.errorConflictHint,
        retry,
      ),
      ApiErrorCode.fileTooLarge => FailureText(l.errorFile, l.errorFileHint),
      ApiErrorCode.premiumRequired => FailureText(
        l.errorPremium,
        l.errorPremiumHint,
        plans,
      ),
      ApiErrorCode.planUpgradeRequired => FailureText(
        l.errorPlan,
        l.errorPlanHint,
        plans,
      ),
      ApiErrorCode.listLimitReached => FailureText(
        l.errorListLimit,
        l.errorListLimitHint,
        plans,
      ),
      ApiErrorCode.itemSetLimitReached => FailureText(l.itemSetsLimit),
      ApiErrorCode.aiLimitReached => FailureText(
        l.errorAiLimit,
        l.errorAiLimitHint,
      ),
      ApiErrorCode.aiBudgetExceeded => FailureText(
        l.errorAiBudget,
        l.errorAiBudgetHint,
      ),
      ApiErrorCode.aiUnavailable => FailureText(
        l.errorAiDown,
        l.errorTimeoutHint,
        retry,
      ),
      ApiErrorCode.purchaseInvalid => FailureText(
        l.errorPurchase,
        l.errorPurchaseHint,
      ),
      ApiErrorCode.purchaseTaken => FailureText(
        l.errorPurchaseTaken,
        l.errorPurchaseTakenHint,
      ),
      ApiErrorCode.billingUnavailable => FailureText(
        l.errorBilling,
        l.errorServerHint,
        retry,
      ),
      ApiErrorCode.tooManyRequests => _rate(l),
      ApiErrorCode.queryTimeout => FailureText(
        l.errorTimeout,
        l.errorTimeoutHint,
        retry,
      ),
      ApiErrorCode.friendSelf => FailureText(
        l.friendsOwnCode,
        l.friendsOwnCodeHint,
      ),
      ApiErrorCode.internalError || ApiErrorCode.unknown => null,
    };
  }

  /// Кода нет: ответил прокси или чужой сервер.
  static FailureText? _byStatus(
    AppLocalizations l,
    ApiFailure failure,
    String? title,
  ) {
    if (failure is RateLimitFailure) return _rate(l);
    final code = switch (failure.statusCode) {
      400 || 422 => ApiErrorCode.invalidInput,
      401 => ApiErrorCode.unauthorized,
      402 => ApiErrorCode.premiumRequired,
      403 => ApiErrorCode.forbidden,
      404 => ApiErrorCode.notFound,
      409 => ApiErrorCode.conflict,
      413 => ApiErrorCode.fileTooLarge,
      _ => null,
    };
    if (code != null) return _byCode(l, code);
    if ((failure.statusCode ?? 0) < 500) return null;
    return FailureText(
      title ?? l.errorServer,
      l.errorServerHint,
      FailureRemedy.retry,
    );
  }

  static FailureText _rate(AppLocalizations l) =>
      FailureText(l.errorRate, l.errorRateHint, FailureRemedy.retry);
}
