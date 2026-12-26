import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:pora/core/features/auth_and_validation/presentation/controller/auth_store.dart';
import 'package:pora/core/features/auth_and_validation/presentation/controller/privacy_store.dart';
import 'package:pora/core/features/auth_and_validation/presentation/widgets/auth_destination_field.dart';
import 'package:pora/core/features/auth_and_validation/presentation/widgets/auth_layout.dart';
import 'package:pora/core/features/auth_and_validation/presentation/widgets/quick_sign_in_button.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/router/app_router.gr.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';
import 'package:pora/core/internal/widgets/pora_buttons.dart';
import 'package:pora/core/internal/widgets/pora_snackbar.dart';

@RoutePage()
class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _auth = AuthStore();
  final _privacy = PrivacyStore();
  final _destination = TextEditingController();

  @override
  void dispose() {
    _destination.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l = context.l10n;
    final destination = _destination.text;
    if (!_auth.isValid(text: destination)) {
      _showError(l.authErrorInvalidPhone);
      return;
    }
    await _auth.sendOtp(destination: destination);
    if (!mounted) return;
    if (_auth.success == true) {
      context.router.navigate(
        OTPConfirmationRoute(authStore: _auth, destination: destination),
      );
    } else {
      _showError(_auth.scaffoldMessage ?? l.commonError);
    }
  }

  void _showError(String message) =>
      PoraSnackbar.show(context, message: message, type: PoraSnackType.failure);

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AuthLayout(
      title: l.authTitle,
      subtitle: l.authSubtitle,
      logo: Image.asset(
        'assets/app_logo.png',
        width: 104,
        height: 104,
        excludeFromSemantics: true,
      ),
      action: Observer(
        builder: (_) => PoraPrimaryButton(
          isLoading: _auth.isLoading,
          label: l.authJoinButton,
          onPressed: _submit,
        ),
      ),
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextButton(
            onPressed: () => context.router.push(const PasswordAuthRoute()),
            child: Text(l.authPasswordSignIn, textAlign: TextAlign.center),
          ),
          TextButton(
            onPressed: _privacy.openPrivacy,
            child: Text(
              l.authPrivatePolicy,
              textAlign: TextAlign.center,
              style: PoraText.small.copyWith(
                color: context.colors.textMuted,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ],
      ),
      children: [
        const QuickSignInButton(),
        AuthDestinationField(controller: _destination),
      ],
    );
  }
}
