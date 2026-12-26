import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/features/auth_and_validation/domain/service/device_auth.dart';
import 'package:pora/core/features/auth_and_validation/domain/usecase/quick_sign_in.dart';
import 'package:pora/core/features/auth_and_validation/presentation/widgets/quick_sign_in_button.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/router/app_router.gr.dart';
import 'package:pora/core/internal/widgets/pora_rows_card.dart';
import 'package:pora/core/internal/widgets/pora_setting_row.dart';
import 'package:pora/core/internal/widgets/pora_snackbar.dart';

/// Способы входа: логин с паролем и быстрый вход. Второй скрыт, если на
/// устройстве нет ни биометрии, ни блокировки экрана.
class SignInSettingsCard extends StatefulWidget {
  const SignInSettingsCard({super.key});

  @override
  State<SignInSettingsCard> createState() => _SignInSettingsCardState();
}

class _SignInSettingsCardState extends State<SignInSettingsCard> {
  final _quick = GetIt.I<QuickSignIn>();
  DeviceAuthMethod? _method;
  bool _enabled = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final method = await _quick.method();
    final enabled = await _quick.isEnabled();
    if (!mounted) return;
    setState(() {
      _method = method;
      _enabled = enabled;
    });
  }

  Future<void> _setEnabled(bool on) async {
    if (_busy) return;
    _busy = true;
    try {
      on ? await _enable() : await _disable();
    } finally {
      _busy = false;
    }
  }

  Future<void> _disable() async {
    await _quick.forget();
    if (mounted) setState(() => _enabled = false);
  }

  Future<void> _enable() async {
    final l = context.l10n;
    final result = await _quick.enable(
      title: l.quickSignInTitle,
      reason: l.quickSignInReason,
    );
    if (!mounted) return;
    setState(() => _enabled = result == DeviceAuthResult.success);
    final message = switch (result) {
      DeviceAuthResult.success || DeviceAuthResult.cancelled => null,
      DeviceAuthResult.lockedOut => l.quickSignInLocked,
      DeviceAuthResult.unavailable => l.quickSignInUnavailable,
    };
    if (message != null) {
      PoraSnackbar.show(context, message: message, type: PoraSnackType.failure);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final method = _method;
    return PoraRowsCard(
      children: [
        PoraSettingRow(
          icon: PhosphorIconsRegular.password,
          label: l.passwordSignInTitle,
          subtitle: l.passwordSettingsSubtitle,
          trailing: const PoraChevron(),
          onTap: () => context.router.push(const PasswordSettingsRoute()),
        ),
        if (method != null)
          PoraSettingRow(
            icon: deviceAuthIcon(method),
            label: l.quickSignInTitle,
            subtitle: l.quickSignInMethod(method.name),
            trailing: Switch(value: _enabled, onChanged: _setEnabled),
          ),
      ],
    );
  }
}
