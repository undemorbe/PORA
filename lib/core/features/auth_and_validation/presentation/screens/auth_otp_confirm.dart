import 'package:pora/core/internal/errors/failure.dart';
import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:pora/core/features/auth_and_validation/presentation/controller/auth_store.dart';
import 'package:pora/core/features/auth_and_validation/presentation/open_app.dart';
import 'package:pora/core/features/auth_and_validation/presentation/widgets/auth_layout.dart';
import 'package:pora/core/features/auth_and_validation/presentation/widgets/pinput.dart';
import 'package:pora/core/features/auth_and_validation/presentation/widgets/resend_otp.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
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
      PoraSnackbar.failure(
        context,
        auth.failure ?? const UnexpectedFailure('code is not checked'),
        title: context.l10n.signInFailed,
      );
      return;
    }
    await openAppAfterSignIn(context.router, needsProfile: auth.needsProfile);
  }

  Future<void> _resend() async {
    final auth = widget.authStore;
    await auth.sendOtp(destination: widget.destination);
    if (!mounted) return;
    final l = context.l10n;
    if (auth.success == true) {
      PoraSnackbar.show(
        context,
        message: l.errorCodeSent,
        type: PoraSnackType.success,
      );
      return;
    }
    PoraSnackbar.failure(
      context,
      auth.failure ?? const UnexpectedFailure('code is not sent'),
      title: l.errorCodeSend,
    );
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
      footer: Center(child: ResendOtp(onTap: _resend)),
      children: [
        PinputRoundedWithCustomCursor(
          controller: _code,
          onCompleted: (_) => _verify(),
        ),
      ],
    );
  }
}
