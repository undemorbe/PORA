import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/features/auth_and_validation/domain/password_rules.dart';
import 'package:pora/core/internal/errors/api_error_code.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/localization/l10n/generated/app_localizations.dart';

class LoginField extends StatelessWidget {
  const LoginField({
    super.key,
    required this.controller,
    this.autofillHint = AutofillHints.username,
  });

  final TextEditingController controller;
  final String autofillHint;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return TextFormField(
      controller: controller,
      autocorrect: false,
      enableSuggestions: false,
      textInputAction: TextInputAction.next,
      autofillHints: [autofillHint],
      inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'\s'))],
      decoration: InputDecoration(
        labelText: l.passwordLoginLabel,
        errorMaxLines: 3,
      ),
      validator: (value) => PasswordRules.checkLogin(value ?? '') == null
          ? null
          : l.passwordLoginInvalid,
    );
  }
}

/// Пароль с кнопкой «показать». [loginForRules] задан — проверяется как новый
/// пароль, иначе достаточно, чтобы поле не было пустым.
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    required this.label,
    this.loginForRules,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final TextEditingController? loginForRules;

  /// `null` — после поля есть следующее.
  final VoidCallback? onSubmitted;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _hidden = true;

  String? _validate(String? value) {
    final l = context.l10n;
    final password = value ?? '';
    if (password.isEmpty) return l.passwordRequired;
    final login = widget.loginForRules;
    if (login == null) return null;
    return switch (PasswordRules.checkPassword(password, login: login.text)) {
      null => null,
      PasswordIssue.tooShort => l.passwordTooShort,
      PasswordIssue.tooLong => l.passwordTooLong,
      PasswordIssue.sameAsLogin => l.passwordSameAsLogin,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final isNew = widget.loginForRules != null;
    final onSubmitted = widget.onSubmitted;
    return TextFormField(
      controller: widget.controller,
      obscureText: _hidden,
      autocorrect: false,
      enableSuggestions: false,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: onSubmitted == null
          ? TextInputAction.next
          : TextInputAction.done,
      autofillHints: [
        isNew ? AutofillHints.newPassword : AutofillHints.password,
      ],
      onFieldSubmitted: onSubmitted == null ? null : (_) => onSubmitted(),
      decoration: InputDecoration(
        labelText: widget.label,
        helperText: isNew ? l.passwordTooShort : null,
        errorMaxLines: 3,
        suffixIcon: IconButton(
          onPressed: () => setState(() => _hidden = !_hidden),
          tooltip: _hidden ? l.passwordShow : l.passwordHide,
          icon: PhosphorIcon(
            _hidden ? PhosphorIconsRegular.eye : PhosphorIconsRegular.eyeSlash,
            size: 22,
          ),
        ),
      ),
      validator: _validate,
    );
  }
}

/// Текст ошибки сервера; [rejected] — для неверного пароля, [fallback] — для
/// остального.
String passwordFailureText(
  AppLocalizations l,
  Failure failure, {
  required String rejected,
  required String fallback,
}) => switch (failure) {
  RateLimitFailure() => l.tooManyAttempts,
  NetworkFailure() || TimeoutFailure() => l.noInternet,
  ApiFailure(code: ApiErrorCode.loginTaken) => l.passwordLoginTaken,
  ApiFailure(code: ApiErrorCode.invalidCredentials) => rejected,
  _ => fallback,
};
