import 'package:pora/core/internal/errors/failure.dart';
import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:pora/core/features/auth_and_validation/presentation/controller/auth_store.dart';
import 'package:pora/core/features/auth_and_validation/presentation/widgets/auth_email_field.dart';
import 'package:pora/core/features/auth_and_validation/presentation/widgets/auth_layout.dart';
import 'package:pora/core/features/auth_and_validation/presentation/widgets/privacy_link.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/router/app_router.gr.dart';
import 'package:pora/core/internal/widgets/pora_buttons.dart';
import 'package:pora/core/internal/widgets/pora_snackbar.dart';

/// Запасной вход: код на почту. Основной — `PasswordAuthPage`.
@RoutePage()
class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _auth = AuthStore();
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
      PoraSnackbar.show(
        context,
        message: l.authErrorInvalidEmail,
        type: PoraSnackType.failure,
      );
      return;
    }
    await _auth.sendOtp(destination: destination);
    if (!mounted) return;
    if (_auth.success == true) {
      context.router.navigate(
        OTPConfirmationRoute(authStore: _auth, destination: destination),
      );
    } else {
      PoraSnackbar.failure(
        context,
        _auth.failure ?? const UnexpectedFailure('code is not sent'),
        title: l.errorCodeSend,
        onRetry: _submit,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AuthLayout(
      title: l.authSwitchToEmail,
      subtitle: l.authEmailSubtitle,
      action: Observer(
        builder: (_) => PoraPrimaryButton(
          isLoading: _auth.isLoading,
          label: l.authJoinButton,
          onPressed: _submit,
        ),
      ),
      footer: const PrivacyLink(),
      children: [AuthEmailField(controller: _destination)],
    );
  }
}
