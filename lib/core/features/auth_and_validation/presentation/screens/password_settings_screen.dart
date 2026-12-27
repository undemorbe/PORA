import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/services.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pora/core/features/auth_and_validation/presentation/controller/password_settings_store.dart';
import 'package:pora/core/features/auth_and_validation/presentation/widgets/password_fields.dart';
import 'package:pora/core/features/auth_and_validation/presentation/widgets/telegram_link_card.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';
import 'package:pora/core/internal/widgets/pora_buttons.dart';
import 'package:pora/core/internal/widgets/pora_snackbar.dart';
import 'package:pora/core/internal/widgets/screen_back_header.dart';

/// Задать или сменить логин и пароль.
@RoutePage()
class PasswordSettingsPage extends StatefulWidget {
  const PasswordSettingsPage({super.key});

  @override
  State<PasswordSettingsPage> createState() => _PasswordSettingsPageState();
}

class _PasswordSettingsPageState extends State<PasswordSettingsPage> {
  final _store = PasswordSettingsStore();
  final _form = GlobalKey<FormState>();
  final _login = TextEditingController();
  final _current = TextEditingController();
  final _password = TextEditingController();

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _login.dispose();
    _current.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    await _store.load();
    if (mounted) _login.text = _store.login ?? '';
  }

  Future<void> _save() async {
    if (_store.isSaving || !_form.currentState!.validate()) return;
    final failure = await _store.save(
      login: _login.text,
      password: _password.text,
      currentPassword: _current.text,
    );
    if (!mounted) return;
    final l = context.l10n;
    if (failure != null) {
      PoraSnackbar.show(
        context,
        message: passwordFailureText(
          l,
          failure,
          rejected: l.passwordCurrentWrong,
          fallback: l.changeFailed,
        ),
        type: PoraSnackType.failure,
      );
      return;
    }
    TextInput.finishAutofillContext();
    PoraSnackbar.show(
      context,
      message: l.passwordSaved,
      type: PoraSnackType.success,
    );
    await context.router.maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            PoraSpacing.lg,
            PoraSpacing.sm,
            PoraSpacing.lg,
            PoraSpacing.xxl,
          ),
          children: [
            ScreenBackHeader(title: l.passwordSignInTitle),
            const SizedBox(height: PoraSpacing.lg),
            Observer(builder: (_) => _body(context)),
          ],
        ),
      ),
    );
  }

  Widget _body(BuildContext context) {
    final l = context.l10n;
    if (_store.loadFailure != null) {
      return Column(
        children: [
          Text(l.commonError, style: PoraText.body),
          const SizedBox(height: PoraSpacing.lg),
          PoraOutlineButton(label: l.retry, onPressed: _load),
        ],
      );
    }
    if (_store.login == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return Form(
      key: _form,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l.passwordSettingsSubtitle,
              style: PoraText.subtitle.copyWith(
                color: context.colors.textMuted,
              ),
            ),
            const SizedBox(height: PoraSpacing.xl),
            LoginField(controller: _login),
            const SizedBox(height: PoraSpacing.lg),
            if (_store.hasPassword) ...[
              PasswordField(
                controller: _current,
                label: l.passwordCurrentLabel,
              ),
              const SizedBox(height: PoraSpacing.lg),
            ],
            PasswordField(
              controller: _password,
              label: _store.hasPassword ? l.passwordNewLabel : l.passwordLabel,
              loginForRules: _login,
              onSubmitted: _save,
            ),
            const SizedBox(height: PoraSpacing.xxl),
            PoraPrimaryButton(
              isLoading: _store.isSaving,
              label: l.save,
              onPressed: _save,
            ),
            const SizedBox(height: PoraSpacing.xxl),
            TelegramLinkCard(hasPassword: _store.hasPassword),
          ],
        ),
      ),
    );
  }
}
