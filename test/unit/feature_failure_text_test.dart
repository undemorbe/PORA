import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pora/core/features/auth_and_validation/data/datasource/remote/auth_remote.dart';
import 'package:pora/core/features/auth_and_validation/presentation/widgets/password_fields.dart';
import 'package:pora/core/features/auth_and_validation/presentation/widgets/social_sign_in.dart';
import 'package:pora/core/features/predictions_ai/presentation/ai_feedback.dart';
import 'package:pora/core/features/recipe/domain/recipe_import_failure.dart';
import 'package:pora/core/features/recipe/presentation/recipe_failure_text.dart';
import 'package:pora/core/internal/errors/api_error_code.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/errors/failure_text.dart';
import 'package:pora/core/internal/localization/l10n/generated/app_localizations.dart';
import 'package:pora/core/internal/network/api_client/api_client.dart';

final _l = lookupAppLocalizations(const Locale('ru'));

class _RefusingApi implements ApiClient {
  @override
  dynamic noSuchMethod(Invocation invocation) {
    final request = RequestOptions(path: '/authorize/verify-otp');
    throw DioException(
      requestOptions: request,
      type: DioExceptionType.badResponse,
      response: Response<dynamic>(
        requestOptions: request,
        statusCode: 400,
        data: {'code': 'OTP_INCORRECT', 'message': 'invalid otp'},
      ),
    );
  }
}

void main() {
  group('рецепт', () {
    String title(RecipeScrapeErrorKind kind) =>
        recipeFailureText(_l, RecipeImportFailure('raw', kind: kind)).title;

    test('у каждой причины свой текст', () {
      expect(title(RecipeScrapeErrorKind.invalidUrl), _l.errorRecipeLink);
      expect(title(RecipeScrapeErrorKind.http), _l.errorRecipePage);
      expect(title(RecipeScrapeErrorKind.noIngredients), _l.errorRecipeEmpty);
      expect(title(RecipeScrapeErrorKind.youtube), _l.errorRecipeVideo);
      expect(title(RecipeScrapeErrorKind.ai), _l.errorAiDown);
    });

    test('сайт не открылся — это не «нет интернета»', () {
      const failure = NetworkFailure('raw');
      expect(
        recipeFailureText(_l, failure, online: true).title,
        _l.errorRecipePage,
      );
      expect(recipeFailureText(_l, failure).title, _l.errorNetwork);
    });

    test('отказ AI объясняется его причиной', () {
      const failure = RecipeImportFailure(
        'raw',
        kind: RecipeScrapeErrorKind.ai,
        cause: NetworkFailure('raw'),
      );
      expect(recipeFailureText(_l, failure).title, _l.errorNetwork);
    });
  });

  test('непонятный сбой AI говорит об AI, а не о сервере', () {
    final text = aiFailureText(_l, const UnexpectedFailure('raw'));
    expect(text.title, _l.errorAiDown);
    expect(text.canRetry, isTrue);
  });

  test('неверный код из письма не выдаётся за сбой сети', () async {
    final res = await AuthRemoteImpl(apiClient: _RefusingApi()).verifyOtp(
      destination: 'me@example.com',
      otp: '000000',
      deviceToken: null,
      deviceType: 'ios',
    );
    expect((res.left as ApiFailure).code, ApiErrorCode.otpIncorrect);
    expect(FailureText.of(_l, res.left).title, _l.errorCodeWrong);
  });

  test('вход: частный случай, затем общий текст с советом', () {
    const wrong = UnexpectedFailure('raw');
    final password = passwordFailureText(
      _l,
      wrong,
      rejected: 'x',
      fallback: _l.changeFailed,
    );
    expect(password.title, _l.changeFailed);
    expect(password.hint, isNotNull);
    expect(
      socialFailureText(_l, const NetworkFailure('raw')).title,
      _l.errorNetwork,
    );
  });
}
