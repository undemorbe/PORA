import 'package:auto_route/auto_route.dart';
import 'package:flutter/services.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pora/core/features/auth_and_validation/presentation/controller/password_auth_store.dart';
import 'package:pora/core/features/auth_and_validation/presentation/open_app.dart';
import 'package:pora/core/features/auth_and_validation/presentation/widgets/auth_layout.dart';
import 'package:pora/core/features/auth_and_validation/presentation/widgets/password_fields.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';
import 'package:pora/core/internal/widgets/pora_buttons.dart';
import 'package:pora/core/internal/widgets/pora_snackbar.dart';

/// Вход и регистрация по логину и паролю.
@RoutePage()
class PasswordAuthPage extends StatefulWidget {
  const PasswordAuthPage({super.key});

  @override
  State<PasswordAuthPage> createState() => _PasswordAuthPageState();
}

class _PasswordAuthPageState extends State<PasswordAuthPage> {
  final _store = PasswordAuthStore();
  final _form = GlobalKey<FormState>();
  final _login = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _login.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_store.isLoading || !_form.currentState!.validate()) return;
    final failure = await _store.submit(
      login: _login.text,
      password: _password.text,
    );
    if (!mounted) return;
    if (failure != null) {
      final l = context.l10n;
      PoraSnackbar.show(
        context,
        message: passwordFailureText(
          l,
          failure,
          rejected: l.passwordWrong,
          fallback: l.signInFailed,
        ),
        type: PoraSnackType.failure,
      );
      return;
    }
    TextInput.finishAutofillContext();
    await openAppAfterSignIn(context.router, needsProfile: _store.needsProfile);
  }

  void _toggleMode() {
    _form.currentState!.reset();
    _store.toggleMode();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Observer(
      builder: (_) {
        final registering = _store.isRegistering;
        return AuthLayout(
          title: registering ? l.passwordRegisterTitle : l.passwordSignInTitle,
          subtitle: registering
              ? l.passwordRegisterSubtitle
              : l.passwordSignInSubtitle,
          action: PoraPrimaryButton(
            isLoading: _store.isLoading,
            label: registering
                ? l.passwordRegisterButton
                : l.passwordSignInButton,
            onPressed: _submit,
          ),
          footer: TextButton(
            onPressed: _store.isLoading ? null : _toggleMode,
            child: Text(
              registering ? l.passwordToSignIn : l.passwordToRegister,
              textAlign: TextAlign.center,
            ),
          ),
          children: [
            Form(
              key: _form,
              child: AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    LoginField(
                      controller: _login,
                      autofillHint: registering
                          ? AutofillHints.newUsername
                          : AutofillHints.username,
                    ),
                    const SizedBox(height: PoraSpacing.lg),
                    PasswordField(
                      controller: _password,
                      label: l.passwordLabel,
                      loginForRules: registering ? _login : null,
                      onSubmitted: _submit,
                    ),
                  ],
                ),
              ),
            ),
            if (registering) ...[
              const SizedBox(height: PoraSpacing.lg),
              Text(
                l.passwordNoRecovery,
                style: PoraText.small.copyWith(color: context.colors.textMuted),
              ),
            ],
          ],
        );
      },
    );
  }
}
