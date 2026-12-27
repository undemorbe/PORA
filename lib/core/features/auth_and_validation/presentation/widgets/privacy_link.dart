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
    final l = context.l10n;
    final muted = PoraText.small.copyWith(color: context.colors.textMuted);
    final link = muted.copyWith(decoration: TextDecoration.underline);
    final store = PrivacyStore();
    return Column(
      children: [
        Text(l.authPrivatePolicy, textAlign: TextAlign.center, style: muted),
        Wrap(
          alignment: WrapAlignment.center,
          children: [
            TextButton(
              onPressed: store.openTerms,
              child: Text(l.legalTerms, style: link),
            ),
            TextButton(
              onPressed: store.openPrivacy,
              child: Text(l.settingsPrivacy, style: link),
            ),
          ],
        ),
      ],
    );
  }
}
