import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/features/auth_and_validation/domain/service/device_auth.dart';
import 'package:pora/core/features/auth_and_validation/domain/usecase/quick_sign_in.dart';
import 'package:pora/core/features/auth_and_validation/presentation/open_app.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/widgets/pora_snackbar.dart';
import 'package:pora/core/internal/widgets/soft_motion.dart';

IconData deviceAuthIcon(DeviceAuthMethod method) => switch (method) {
  DeviceAuthMethod.faceId => PhosphorIconsRegular.scanSmiley,
  DeviceAuthMethod.touchId ||
  DeviceAuthMethod.biometrics => PhosphorIconsRegular.fingerprint,
  DeviceAuthMethod.screenLock => PhosphorIconsRegular.lockKey,
};

/// Возвращает в аккаунт, из которого вышли. Без сохранённого входа места
/// не занимает.
class QuickSignInButton extends StatefulWidget {
  const QuickSignInButton({super.key, this.onReady, this.hidden = false});

  /// Известно, будет ли кнопка, или ждать ответа дольше не стоит.
  final VoidCallback? onReady;

  /// Прячет кнопку, не теряя ответа: форма переключена на регистрацию.
  final bool hidden;

  @override
  State<QuickSignInButton> createState() => _QuickSignInButtonState();
}

class _QuickSignInButtonState extends State<QuickSignInButton> {
  DeviceAuthMethod? _method;
  bool _busy = false;
  Timer? _patience;

  /// Экран уже показали без ответа: кнопка раздвинет форму плавно.
  bool _late = false;
  bool _settled = false;

  static const _maxWait = Duration(milliseconds: 400);

  @override
  void initState() {
    super.initState();
    _patience = Timer(_maxWait, () {
      _late = true;
      widget.onReady?.call();
    });
    unawaited(_load());
  }

  @override
  void dispose() {
    _patience?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final method = await GetIt.I<QuickSignIn>().offer();
    if (!mounted) return;
    setState(() {
      _method = method;
      _settled = true;
    });
    _patience?.cancel();
    widget.onReady?.call();
  }

  Future<void> _signIn() async {
    if (_busy) return;
    final l = context.l10n;
    setState(() => _busy = true);
    final result = await GetIt.I<QuickSignIn>().signIn(
      title: l.quickSignInTitle,
      reason: l.quickSignInReason,
    );
    if (!mounted) return;
    if (result == QuickSignInResult.success) {
      await openAppAfterSignIn(context.router, needsProfile: false);
      return;
    }
    setState(() {
      _busy = false;
      if (result == QuickSignInResult.expired) _method = null;
    });
    final message = switch (result) {
      QuickSignInResult.success || QuickSignInResult.cancelled => null,
      QuickSignInResult.lockedOut => l.quickSignInLocked,
      QuickSignInResult.unavailable => l.quickSignInUnavailable,
      QuickSignInResult.expired => l.quickSignInExpired,
      QuickSignInResult.failed => l.errorLine(
        l.signInFailed,
        l.errorNetworkHint,
      ),
    };
    if (message != null) {
      PoraSnackbar.show(context, message: message, type: PoraSnackType.failure);
    }
  }

  @override
  Widget build(BuildContext context) {
    final method = _method;
    return SoftSize(
      // До показа экрана место занимаем сразу, без анимации.
      key: ValueKey(_settled && !_late),
      child: method == null || widget.hidden
          ? const SizedBox(width: double.infinity)
          : _button(context, method),
    );
  }

  Widget _button(BuildContext context, DeviceAuthMethod method) {
    return Padding(
      padding: const EdgeInsets.only(bottom: PoraSpacing.xl),
      child: OutlinedButton.icon(
        onPressed: _busy ? null : _signIn,
        icon: PhosphorIcon(deviceAuthIcon(method), size: 22),
        label: Text(
          context.l10n.quickSignInButton(method.name),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
