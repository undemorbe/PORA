import 'package:material_ui/material_ui.dart';
import 'package:get_it/get_it.dart';
import 'package:pora/core/features/settings/domain/entity/message_entity.dart';
import 'package:pora/core/features/settings/domain/usecase/send_support_msg.dart';
import 'package:pora/core/internal/errors/api_error_code.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/errors/failure_text.dart';
import 'package:pora/core/internal/localization/l10n/generated/app_localizations.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/widgets/pora_snackbar.dart';

/// Почему не ответил AI. Запрос со своим ключом идёт сразу к провайдеру:
/// его отказы приходят без кода Pora.
FailureText aiFailureText(AppLocalizations l, Failure failure) =>
    switch (failure) {
      ApiFailure(
        code: ApiErrorCode.unknown,
        statusCode: 401 || 402 || 403 || 404,
      ) =>
        FailureText(l.errorAiKey, l.errorAiKeyHint),
      ApiFailure(code: ApiErrorCode.unknown || ApiErrorCode.internalError)
          when failure is! RateLimitFailure =>
        _aiDown(l),
      ServerFailure() || UnexpectedFailure() => _aiDown(l),
      _ => FailureText.of(l, failure),
    };

FailureText _aiDown(AppLocalizations l) =>
    FailureText(l.errorAiDown, l.errorTimeoutHint, FailureRemedy.retry);

/// Жалоба на ответ AI (политика Google Play «AI-Generated Content»): уходит
/// в поддержку вместе с вопросом. `false` — отправить не удалось.
Future<bool> reportAiContent(
  BuildContext context, {
  required String question,
  required String answer,
}) async {
  final res = await GetIt.I<SendSupportMsgUseCase>().call(
    message: MessageEntity(
      title: 'AI content report',
      message: 'Question:\n$question\n\nAnswer:\n$answer',
    ),
  );
  if (context.mounted) {
    if (res.isRight) {
      PoraSnackbar.show(
        context,
        message: context.l10n.chatReportSent,
        type: PoraSnackType.success,
      );
    } else {
      PoraSnackbar.failure(
        context,
        res.left,
        title: context.l10n.chatReportFailed,
      );
    }
  }
  return res.isRight;
}
