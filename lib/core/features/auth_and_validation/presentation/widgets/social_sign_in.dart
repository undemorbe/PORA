import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/features/auth_and_validation/domain/entity/social_auth.dart';
import 'package:pora/core/internal/errors/api_error_code.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/localization/l10n/generated/app_localizations.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';

IconData socialIcon(SocialProvider provider) => switch (provider) {
  SocialProvider.telegram => PhosphorIconsFill.telegramLogo,
  SocialProvider.google => PhosphorIconsBold.googleLogo,
  SocialProvider.apple => PhosphorIconsFill.appleLogo,
};

/// Кнопки-иконки входа. Пустой [providers] места не занимает.
class SocialSignInButtons extends StatelessWidget {
  const SocialSignInButtons({
    super.key,
    required this.providers,
    required this.onPressed,
  });

  final List<SocialProvider> providers;

  /// `null` — кнопки недоступны.
  final ValueChanged<SocialProvider>? onPressed;

  static const double _size = 56;

  @override
  Widget build(BuildContext context) {
    if (providers.isEmpty) return const SizedBox.shrink();
    final l = context.l10n;
    final c = context.colors;
    final onPressed = this.onPressed;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: PoraSpacing.md),
      child: Column(
        children: [
          Text(
            l.socialDivider,
            textAlign: TextAlign.center,
            style: PoraText.small.copyWith(color: c.textMuted),
          ),
          const SizedBox(height: PoraSpacing.md),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: PoraSpacing.lg,
            children: [
              for (final provider in providers)
                IconButton.outlined(
                  onPressed: onPressed == null
                      ? null
                      : () => onPressed(provider),
                  tooltip: l.socialSignInWith(provider.title),
                  style: IconButton.styleFrom(
                    fixedSize: const Size.square(_size),
                    foregroundColor: c.ink,
                    side: BorderSide(color: c.border),
                    shape: const RoundedRectangleBorder(
                      borderRadius: PoraRadii.button,
                    ),
                  ),
                  icon: PhosphorIcon(socialIcon(provider), size: 26),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Текст ошибки входа через сторонний аккаунт.
String socialFailureText(AppLocalizations l, Failure failure) =>
    switch (failure) {
      RateLimitFailure() => l.tooManyAttempts,
      NetworkFailure() || TimeoutFailure() => l.noInternet,
      ApiFailure(code: ApiErrorCode.socialCodeInvalid) => l.socialCodeInvalid,
      ApiFailure(code: ApiErrorCode.socialTaken) => l.socialTaken,
      ApiFailure(code: ApiErrorCode.socialNotLinked) => l.socialNotLinked,
      ApiFailure(code: ApiErrorCode.socialUnavailable) => l.socialUnavailable,
      ApiFailure(code: ApiErrorCode.invalidCredentials) =>
        l.passwordCurrentWrong,
      // Длина уже проверена: остаётся совпадение с логином.
      ApiFailure(code: ApiErrorCode.invalidInput) => l.passwordSameAsLogin,
      _ => l.signInFailed,
    };
