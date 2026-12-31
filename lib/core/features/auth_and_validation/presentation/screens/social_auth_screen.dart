import 'dart:async';

import 'package:pora/core/internal/errors/failure_text.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/services.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pora/core/features/auth_and_validation/domain/entity/social_auth.dart';
import 'package:pora/core/features/auth_and_validation/domain/service/social_browser.dart';
import 'package:pora/core/features/auth_and_validation/domain/service/social_returns.dart';
import 'package:pora/core/features/auth_and_validation/presentation/controller/social_auth_store.dart';
import 'package:pora/core/features/auth_and_validation/presentation/open_app.dart';
import 'package:pora/core/features/auth_and_validation/presentation/widgets/auth_layout.dart';
import 'package:pora/core/features/auth_and_validation/presentation/widgets/password_fields.dart';
import 'package:pora/core/features/auth_and_validation/presentation/widgets/pinput.dart';
import 'package:pora/core/features/auth_and_validation/presentation/widgets/social_sign_in.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/widgets/pora_buttons.dart';
import 'package:pora/core/internal/widgets/pora_snackbar.dart';

/// Ждёт подтверждения в боте или браузере. Код приходит ссылкой `pora://auth`
/// или вводится вручную (Telegram). После привязки возвращает `true`.
@RoutePage()
class SocialAuthPage extends StatefulWidget {
  const SocialAuthPage({super.key, required this.auth});

  final PendingSocialAuth auth;

  @override
  State<SocialAuthPage> createState() => _SocialAuthPageState();
}

class _SocialAuthPageState extends State<SocialAuthPage> {
  final _store = SocialAuthStore();
  final _returns = GetIt.I<SocialReturns>();
  final _browser = GetIt.I<SocialBrowser>();
  final _form = GlobalKey<FormState>();
  final _code = TextEditingController();
  final _password = TextEditingController();

  /// Логин при восстановлении неизвестен: совпадение с ним проверит сервер.
  final _unknownLogin = TextEditingController();

  bool get _typesCode => widget.auth.provider == SocialProvider.telegram;
  bool get _recovers => widget.auth.purpose == SocialPurpose.recover;

  @override
  void initState() {
    super.initState();
    _returns.addListener(_onReturn);
    // Ссылка могла прийти раньше экрана.
    WidgetsBinding.instance.addPostFrameCallback((_) => _onReturn());
  }

  @override
  void dispose() {
    _returns.removeListener(_onReturn);
    _code.dispose();
    _password.dispose();
    _unknownLogin.dispose();
    super.dispose();
  }

  void _onReturn() {
    if (!mounted) return;
    final back = _returns.take();
    if (back == null) return;
    unawaited(_browser.close());
    final code = back.code;
    if (code == null) {
      PoraSnackbar.show(context, message: context.l10n.socialCancelled);
      if (!_typesCode) unawaited(context.router.maybePop());
      return;
    }
    if (_typesCode) _code.text = code;
    // Для восстановления ещё нужен новый пароль.
    if (!_recovers) unawaited(_finish(code));
  }

  void _submit() {
    if (_recovers && !_form.currentState!.validate()) return;
    if (_code.text.length < 6) {
      _fail(FailureText(context.l10n.otpValidationLength));
      return;
    }
    unawaited(_finish(_code.text));
  }

  Future<void> _finish(String code) async {
    // Код уходит сам после шестой цифры; кнопка не должна отправить его снова.
    if (_store.isLoading) return;
    final failure = await _store.finish(
      widget.auth,
      code: code,
      password: _password.text,
    );
    if (!mounted) return;
    if (failure != null) {
      if (!_recovers) _code.clear();
      _fail(socialFailureText(context.l10n, failure));
      return;
    }
    if (widget.auth.purpose == SocialPurpose.link) {
      await context.router.maybePop(true);
      return;
    }
    if (_recovers) TextInput.finishAutofillContext();
    await openAppAfterSignIn(context.router, needsProfile: _store.needsProfile);
  }

  void _fail(FailureText text) => PoraSnackbar.failureText(context, text);

  Future<void> _openAgain() async {
    if (!await _browser.open(widget.auth) && mounted) {
      _fail(FailureText(context.l10n.socialUnavailable));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final provider = widget.auth.provider.title;
    final openAgain = l.socialOpenAgain(provider);
    return Observer(
      builder: (_) => AuthLayout(
        title: switch (widget.auth.purpose) {
          SocialPurpose.signIn => l.socialSignInWith(provider),
          SocialPurpose.recover => l.socialRecoverTitle,
          SocialPurpose.link => l.socialLinkTitle,
        },
        subtitle: _typesCode ? l.socialTelegramSubtitle : l.socialWaitSubtitle,
        action: PoraPrimaryButton(
          isLoading: _store.isLoading,
          label: !_typesCode
              ? openAgain
              : switch (widget.auth.purpose) {
                  SocialPurpose.signIn => l.otpVerifyButton,
                  SocialPurpose.recover => l.socialRecoverButton,
                  SocialPurpose.link => l.socialLinkButton,
                },
          onPressed: _typesCode ? _submit : _openAgain,
        ),
        footer: _typesCode
            ? TextButton(
                onPressed: _store.isLoading ? null : _openAgain,
                child: Text(openAgain, textAlign: TextAlign.center),
              )
            : null,
        children: [
          if (_typesCode)
            PinputRoundedWithCustomCursor(
              controller: _code,
              onCompleted: _recovers ? null : _finish,
            ),
          if (_recovers) ...[
            const SizedBox(height: PoraSpacing.xl),
            Form(
              key: _form,
              child: PasswordField(
                controller: _password,
                label: l.passwordNewLabel,
                loginForRules: _unknownLogin,
                onSubmitted: _submit,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
