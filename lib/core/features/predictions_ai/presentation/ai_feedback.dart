import 'package:material_ui/material_ui.dart';
import 'package:get_it/get_it.dart';
import 'package:pora/core/features/settings/domain/entity/message_entity.dart';
import 'package:pora/core/features/settings/domain/usecase/send_support_msg.dart';
import 'package:pora/core/internal/errors/api_error_code.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/widgets/pora_snackbar.dart';

/// Ожидаемые отказы AI объясняем на языке пользователя.
String? aiErrorText(BuildContext context, ApiErrorCode? code) => switch (code) {
  ApiErrorCode.aiLimitReached => context.l10n.aiLimitReached,
  ApiErrorCode.aiBudgetExceeded => context.l10n.aiBudgetExceeded,
  ApiErrorCode.premiumRequired => context.l10n.aiPremiumRequired,
  ApiErrorCode.planUpgradeRequired => context.l10n.premiumNotInPlan(
    context.l10n.premiumFeatureWeekMenu,
  ),
  _ => null,
};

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
    PoraSnackbar.show(
      context,
      message: res.isRight
          ? context.l10n.chatReportSent
          : context.l10n.chatReportFailed,
    );
  }
  return res.isRight;
}
