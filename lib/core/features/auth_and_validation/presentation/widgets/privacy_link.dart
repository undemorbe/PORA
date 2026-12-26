import 'package:material_ui/material_ui.dart';
import 'package:pora/core/features/auth_and_validation/presentation/controller/privacy_store.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';

/// Согласие с условиями — на каждом экране, где можно завести аккаунт.
class PrivacyLink extends StatelessWidget {
  const PrivacyLink({super.key});

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: PrivacyStore().openPrivacy,
      child: Text(
        context.l10n.authPrivatePolicy,
        textAlign: TextAlign.center,
        style: PoraText.small.copyWith(
          color: context.colors.textMuted,
          decoration: TextDecoration.underline,
        ),
      ),
    );
  }
}
