import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pora/core/features/auth_and_validation/domain/entity/social_auth.dart';
import 'package:pora/core/features/auth_and_validation/domain/usecase/social_auth.dart';
import 'package:pora/core/features/auth_and_validation/presentation/widgets/password_fields.dart';
import 'package:pora/core/features/auth_and_validation/presentation/widgets/social_sign_in.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/router/app_router.gr.dart';
import 'package:pora/core/internal/widgets/pora_rows_card.dart';
import 'package:pora/core/internal/widgets/pora_setting_row.dart';
import 'package:pora/core/internal/widgets/pora_snackbar.dart';

/// Привязка Telegram для восстановления доступа. Скрыта, если на сервере нет
/// бота.
class TelegramLinkCard extends StatefulWidget {
  const TelegramLinkCard({super.key, required this.hasPassword});

  final bool hasPassword;

  @override
  State<TelegramLinkCard> createState() => _TelegramLinkCardState();
}

class _TelegramLinkCardState extends State<TelegramLinkCard> {
  final _social = GetIt.I<SocialAuth>();

  /// `null` — недоступно или ещё не загружено.
  bool? _linked;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final providers = await _social.providers();
    if (!providers.contains(SocialProvider.telegram)) return;
    final links = await _social.links();
    if (!mounted || links.isLeft) return;
    setState(() => _linked = links.right.contains(SocialProvider.telegram));
  }

  Future<void> _link() async {
    if (_busy) return;
    String? password;
    if (widget.hasPassword) {
      password = await _askPassword(context);
      if (password == null || !mounted) return;
    }
    setState(() => _busy = true);
    final started = await _social.begin(
      provider: SocialProvider.telegram,
      purpose: SocialPurpose.link,
      currentPassword: password,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    final l = context.l10n;
    if (started.isLeft) {
      PoraSnackbar.show(
        context,
        message: socialFailureText(l, started.left),
        type: PoraSnackType.failure,
      );
      return;
    }
    final linked = await context.router.push<bool>(
      SocialAuthRoute(auth: started.right),
    );
    if (linked != true || !mounted) return;
    setState(() => _linked = true);
    PoraSnackbar.show(
      context,
      message: l.telegramLinked,
      type: PoraSnackType.success,
    );
  }

  @override
  Widget build(BuildContext context) {
    final linked = _linked;
    if (linked == null) return const SizedBox.shrink();
    final l = context.l10n;
    return PoraRowsCard(
      children: [
        PoraSettingRow(
          icon: socialIcon(SocialProvider.telegram),
          label: l.telegramRecovery,
          subtitle: linked ? l.telegramLinkedHint : l.telegramLinkHint,
          trailing: const PoraChevron(),
          onTap: _link,
        ),
      ],
    );
  }
}

/// `null` — отменено.
Future<String?> _askPassword(BuildContext context) =>
    showDialog<String>(context: context, builder: (_) => const _AskPassword());

class _AskPassword extends StatefulWidget {
  const _AskPassword();

  @override
  State<_AskPassword> createState() => _AskPasswordState();
}

class _AskPasswordState extends State<_AskPassword> {
  final _form = GlobalKey<FormState>();
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (_form.currentState!.validate()) {
      Navigator.of(context).pop(_password.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      title: Text(l.socialLinkTitle),
      content: Form(
        key: _form,
        child: PasswordField(
          controller: _password,
          label: l.passwordCurrentLabel,
          onSubmitted: _submit,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.cancel),
        ),
        TextButton(onPressed: _submit, child: Text(l.socialContinue)),
      ],
    );
  }
}
