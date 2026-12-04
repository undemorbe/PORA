import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:get_it/get_it.dart';
import 'package:pora/core/features/auth_and_validation/presentation/controller/auth_store.dart';
import 'package:pora/core/features/auth_and_validation/presentation/widgets/auth_layout.dart';
import 'package:pora/core/features/auth_and_validation/presentation/widgets/pinput.dart';
import 'package:pora/core/features/auth_and_validation/presentation/widgets/resend_otp.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/notifications/device_token_sync.dart';
import 'package:pora/core/internal/router/app_router.gr.dart';
import 'package:pora/core/internal/router/guard/auth_state.dart';
import 'package:pora/core/internal/widgets/pora_buttons.dart';
import 'package:pora/core/internal/widgets/pora_snackbar.dart';

@RoutePage()
class OTPConfirmationPage extends StatefulWidget {
  const OTPConfirmationPage({
    super.key,
    required this.authStore,
    required this.destination,
  });

  final AuthStore authStore;
  final String destination;

  @override
  State<OTPConfirmationPage> createState() => _OTPConfirmationPageState();
}

class _OTPConfirmationPageState extends State<OTPConfirmationPage> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    final auth = widget.authStore;
    // Код уходит сам после шестой цифры; кнопка не должна отправить его снова.
    if (auth.isLoading == true) return;
    await auth.verifyOtp(destination: widget.destination, code: _code.text);
    if (!mounted) return;
    if (auth.success != true) {
      _code.clear();
      PoraSnackbar.show(
        context,
        message: auth.scaffoldMessage ?? context.l10n.otpInvalid,
        type: PoraSnackType.failure,
      );
      return;
    }
    if (auth.needsProfile) {
      await context.router.replaceAll([UserCreateProfileRoute()]);
      return;
    }
    GetIt.I<AuthState>().setAuthenticated();
    unawaited(syncDeviceToken());
    await context.router.replaceAll([const MainShellRoute()]);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AuthLayout(
      title: l.otpTitle,
      subtitle: '${l.otpEnterCodeSentTo.trim()} ${widget.destination}',
      action: Observer(
        builder: (_) => PoraPrimaryButton(
          label: l.otpVerifyButton,
          isLoading: widget.authStore.isLoading,
          onPressed: _verify,
        ),
      ),
      footer: Center(
        child: ResendOtp(
          onTap: () =>
              widget.authStore.sendOtp(destination: widget.destination),
        ),
      ),
      children: [
        PinputRoundedWithCustomCursor(
          controller: _code,
          onCompleted: (_) => _verify(),
        ),
      ],
    );
  }
}
