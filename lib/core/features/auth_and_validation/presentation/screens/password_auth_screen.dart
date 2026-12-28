import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/services.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pora/core/features/auth_and_validation/domain/entity/social_auth.dart';
import 'package:pora/core/features/auth_and_validation/domain/usecase/social_auth.dart';
import 'package:pora/core/features/auth_and_validation/presentation/controller/password_auth_store.dart';
import 'package:pora/core/features/auth_and_validation/presentation/open_app.dart';
import 'package:pora/core/features/auth_and_validation/presentation/widgets/auth_layout.dart';
import 'package:pora/core/features/auth_and_validation/presentation/widgets/password_fields.dart';
import 'package:pora/core/features/auth_and_validation/presentation/widgets/privacy_link.dart';
import 'package:pora/core/features/auth_and_validation/presentation/widgets/quick_sign_in_button.dart';
import 'package:pora/core/features/auth_and_validation/presentation/widgets/social_sign_in.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/router/app_router.gr.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';
import 'package:pora/core/internal/widgets/pora_buttons.dart';
import 'package:pora/core/internal/widgets/pora_snackbar.dart';
import 'package:pora/core/internal/widgets/soft_motion.dart';

/// Первый экран без сессии: вход и регистрация по логину и паролю.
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

  final _social = GetIt.I<SocialAuth>();

  /// `null` — сервер ещё не ответил: место под кнопки занято заранее.
  List<SocialProvider>? _providers;
  bool _quickSignInReady = false;
  bool _startingSocial = false;

  @override
  void initState() {
    super.initState();
    unawaited(_loadProviders());
    unawaited(_resumeSocial());
  }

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

  Future<void> _loadProviders() async {
    final providers = await _social.providers();
    if (mounted) setState(() => _providers = providers);
  }

  void _showForm() {
    if (mounted && !_quickSignInReady) setState(() => _quickSignInReady = true);
  }

  /// Приложение выгрузили, пока пользователь подтверждал вход.
  Future<void> _resumeSocial() async {
    final auth = await _social.interrupted();
    if (auth == null || !mounted) return;
    await context.router.push(SocialAuthRoute(auth: auth));
  }

  Future<void> _startSocial(
    SocialProvider provider, [
    SocialPurpose purpose = SocialPurpose.signIn,
  ]) async {
    setState(() => _startingSocial = true);
    final started = await _social.begin(provider: provider, purpose: purpose);
    if (!mounted) return;
    setState(() => _startingSocial = false);
    if (started.isLeft) {
      PoraSnackbar.show(
        context,
        message: socialFailureText(context.l10n, started.left),
        type: PoraSnackType.failure,
      );
      return;
    }
    await context.router.push(SocialAuthRoute(auth: started.right));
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
        final busy = _store.isLoading || _startingSocial;
        final hasTelegram =
            _providers?.contains(SocialProvider.telegram) ?? false;
        return AuthLayout(
          visible: _quickSignInReady,
          title: registering ? l.passwordRegisterTitle : l.authTitle,
          subtitle: registering
              ? l.passwordRegisterSubtitle
              : l.passwordSignInSubtitle,
          logo: Image.asset(
            'assets/app_logo.png',
            width: 104,
            height: 104,
            excludeFromSemantics: true,
          ),
          action: PoraPrimaryButton(
            isLoading: _store.isLoading,
            label: registering
                ? l.passwordRegisterButton
                : l.passwordSignInButton,
            onPressed: _submit,
          ),
          footer: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SoftSize(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!registering && (hasTelegram || _providers == null))
                      _LateContent(
                        ready: hasTelegram,
                        child: TextButton(
                          onPressed: busy
                              ? null
                              : () => _startSocial(
                                  SocialProvider.telegram,
                                  SocialPurpose.recover,
                                ),
                          child: Text(
                            l.passwordForgot,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    _LateContent(
                      ready: _providers != null,
                      child: SocialSignInButtons(
                        providers: _providers ?? SocialProvider.values,
                        onPressed: busy ? null : _startSocial,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: busy ? null : _toggleMode,
                child: Text(
                  registering ? l.passwordToSignIn : l.passwordToRegister,
                  textAlign: TextAlign.center,
                ),
              ),
              TextButton(
                onPressed: busy
                    ? null
                    : () => context.router.push(const AuthRoute()),
                child: Text(l.authSwitchToEmail, textAlign: TextAlign.center),
              ),
              const PrivacyLink(),
            ],
          ),
          children: [
            QuickSignInButton(hidden: registering, onReady: _showForm),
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
            SoftSize(
              child: registering
                  ? Padding(
                      padding: const EdgeInsets.only(top: PoraSpacing.lg),
                      child: Text(
                        hasTelegram
                            ? l.passwordRecoverHint
                            : l.passwordNoRecovery,
                        style: PoraText.small.copyWith(
                          color: context.colors.textMuted,
                        ),
                      ),
                    )
                  : const SizedBox(width: double.infinity),
            ),
          ],
        );
      },
    );
  }
}

/// Держит место под [child], пока сервер не ответил, затем проявляет его.
class _LateContent extends StatelessWidget {
  const _LateContent({required this.ready, required this.child});

  final bool ready;
  final Widget child;

  @override
  Widget build(BuildContext context) => ExcludeFocus(
    excluding: !ready,
    child: IgnorePointer(
      ignoring: !ready,
      child: AnimatedOpacity(
        opacity: ready ? 1 : 0,
        duration: PoraMotionSpec.fadeDuration,
        child: child,
      ),
    ),
  );
}
