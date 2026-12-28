import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:pora/core/internal/errors/api_error_code.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/errors/failure_mapper.dart';
import 'package:pora/core/internal/errors/failure_text.dart';
import 'package:pora/core/internal/localization/l10n/generated/app_localizations.dart';

void main() {
  const raw = 'pq: raw server text';
  final languages = AppLocalizations.supportedLocales.map(
    lookupAppLocalizations,
  );
  final ru = lookupAppLocalizations(
    AppLocalizations.supportedLocales.firstWhere((l) => l.languageCode == 'ru'),
  );

  final failures = <Failure>[
    for (final code in ApiErrorCode.values)
      ApiFailure(code: code, message: raw),
    for (final status in [400, 401, 402, 403, 404, 409, 413, 418, 500, 503])
      ApiFailure(code: ApiErrorCode.unknown, message: raw, statusCode: status),
    const RateLimitFailure(message: raw),
    const NetworkFailure(raw),
    const TimeoutFailure(raw),
    const ServerFailure(raw),
    const CacheFailure(raw),
    const CacheMissFailure(raw),
    const ValidationFailure(raw),
    const UnexpectedFailure(raw),
  ];

  test('ни одна ошибка не показывает текст сервера, во всех языках', () {
    for (final l in languages) {
      for (final failure in failures) {
        final line = FailureText.of(l, failure).line(l);
        expect(line, isNot(contains(raw)), reason: '${l.localeName} $failure');
        expect(line.trim(), isNotEmpty);
      }
    }
  });

  test('каждая ошибка вне русского языка переведена', () {
    for (final l in languages.where((l) => l.localeName != 'ru')) {
      for (final failure in failures) {
        final line = FailureText.of(l, failure).line(l);
        expect(
          line,
          isNot(matches(RegExp('[а-яё]', caseSensitive: false))),
          reason: '${l.localeName} $failure',
        );
      }
    }
  });

  test('у каждого кода сервера, кроме общих, свой текст', () {
    const generic = {ApiErrorCode.internalError, ApiErrorCode.unknown};
    for (final code in ApiErrorCode.values) {
      final text = FailureText.of(ru, ApiFailure(code: code, message: raw));
      expect(
        text.title == ru.errorUnknown,
        generic.contains(code),
        reason: code.wire,
      );
    }
  });

  test('неизвестная причина называет, что не получилось на этом экране', () {
    final text = FailureText.of(
      ru,
      const UnexpectedFailure(raw),
      title: ru.changeFailed,
    );
    expect(text.title, ru.changeFailed);
    expect(text.hint, ru.errorUnknownHint);
    expect(text.canRetry, isTrue);
  });

  test('известная причина важнее названия действия', () {
    final text = FailureText.of(
      ru,
      const NetworkFailure(),
      title: ru.changeFailed,
    );
    expect(text.title, ru.errorNetwork);
    expect(text.canRetry, isTrue);
  });

  test('лимит и тариф: повтор не предлагаем', () {
    FailureRemedy remedy(ApiErrorCode code) =>
        FailureText.of(ru, ApiFailure(code: code, message: raw)).remedy;
    expect(remedy(ApiErrorCode.aiLimitReached), FailureRemedy.none);
    expect(remedy(ApiErrorCode.premiumRequired), FailureRemedy.plans);
    expect(remedy(ApiErrorCode.planUpgradeRequired), FailureRemedy.plans);
    expect(remedy(ApiErrorCode.aiUnavailable), FailureRemedy.retry);
  });

  test('коды, которые шлёт бэкенд, распознаются', () {
    for (final wire in [
      'TOO_MANY_REQUESTS',
      'QUERY_TIMEOUT',
      'AI_UNAVAILABLE',
      'PURCHASE_INVALID',
      'PURCHASE_TAKEN',
      'BILLING_UNAVAILABLE',
    ]) {
      expect(ApiErrorCode.fromWire(wire), isNot(ApiErrorCode.unknown));
    }
  });

  test('обрыв сети без Dio — это «нет интернета», а не неизвестная ошибка', () {
    expect(
      FailureMapper.map(const SocketException('x')),
      isA<NetworkFailure>(),
    );
    expect(FailureMapper.map(http.ClientException('x')), isA<NetworkFailure>());
    expect(FailureMapper.map(TimeoutException('x')), isA<TimeoutFailure>());
  });
}
