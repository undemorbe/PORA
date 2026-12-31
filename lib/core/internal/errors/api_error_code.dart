/// Backend error codes из контракта:
///   INVALID_INPUT / INVALID_PHONE / OTP_EXPIRED / OTP_INCORRECT /
///   INVALID_CREDENTIALS / LOGIN_TAKEN / SOCIAL_CODE_INVALID / SOCIAL_TAKEN /
///   SOCIAL_NOT_LINKED / SOCIAL_UNAVAILABLE / UNAUTHORIZED / ACCESS_TOKEN_EXPIRED / REFRESH_TOKEN_EXPIRED /
///   NOT_FOUND / FORBIDDEN / CONFLICT / FILE_TOO_LARGE / INTERNAL_ERROR /
///   PREMIUM_REQUIRED / LIST_LIMIT_REACHED / AI_LIMIT_REACHED /
///   AI_BUDGET_EXCEEDED / PLAN_UPGRADE_REQUIRED / AI_UNAVAILABLE /
///   PURCHASE_INVALID / PURCHASE_TAKEN / BILLING_UNAVAILABLE /
///   TOO_MANY_REQUESTS / QUERY_TIMEOUT / FRIEND_SELF
///
/// Приходит в теле ответа `{"code": "…", "message": "…"}`.
enum ApiErrorCode {
  invalidInput('INVALID_INPUT'),
  invalidPhone('INVALID_PHONE'),
  otpExpired('OTP_EXPIRED'),
  otpIncorrect('OTP_INCORRECT'),
  invalidCredentials('INVALID_CREDENTIALS'),
  loginTaken('LOGIN_TAKEN'),
  socialCodeInvalid('SOCIAL_CODE_INVALID'),
  socialTaken('SOCIAL_TAKEN'),
  socialNotLinked('SOCIAL_NOT_LINKED'),
  socialUnavailable('SOCIAL_UNAVAILABLE'),
  unauthorized('UNAUTHORIZED'),
  accessTokenExpired('ACCESS_TOKEN_EXPIRED'),
  refreshTokenExpired('REFRESH_TOKEN_EXPIRED'),
  notFound('NOT_FOUND'),
  forbidden('FORBIDDEN'),
  conflict('CONFLICT'),
  fileTooLarge('FILE_TOO_LARGE'),
  internalError('INTERNAL_ERROR'),
  premiumRequired('PREMIUM_REQUIRED'),
  listLimitReached('LIST_LIMIT_REACHED'),
  itemSetLimitReached('ITEM_SET_LIMIT_REACHED'),
  aiLimitReached('AI_LIMIT_REACHED'),
  aiBudgetExceeded('AI_BUDGET_EXCEEDED'),
  planUpgradeRequired('PLAN_UPGRADE_REQUIRED'),
  aiUnavailable('AI_UNAVAILABLE'),
  purchaseInvalid('PURCHASE_INVALID'),
  purchaseTaken('PURCHASE_TAKEN'),
  billingUnavailable('BILLING_UNAVAILABLE'),
  tooManyRequests('TOO_MANY_REQUESTS'),
  queryTimeout('QUERY_TIMEOUT'),
  friendSelf('FRIEND_SELF'),
  unknown('UNKNOWN');

  const ApiErrorCode(this.wire);

  /// Строка как приходит с бэка.
  final String wire;

  static ApiErrorCode fromWire(String? code) {
    if (code == null || code.isEmpty) return ApiErrorCode.unknown;
    for (final v in ApiErrorCode.values) {
      if (v.wire == code) return v;
    }
    return ApiErrorCode.unknown;
  }
}
