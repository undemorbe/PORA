import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';

class ResendOtp extends StatefulWidget {
  const ResendOtp({super.key, required this.onTap});
  final VoidCallback onTap;
  @override
  State<ResendOtp> createState() => _ResendOtpState();
}

class _ResendOtpState extends State<ResendOtp> {
  bool _isTapped = false;
  int _secondsRemain = 30;
  Timer? _timer;

  // Код уже отправлен при входе на экран — повтор раньше 30 с сервер
  // отклонит (лимит отправки OTP), поэтому отсчёт идёт сразу.
  @override
  void initState() {
    super.initState();
    _isTapped = true;
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      _decrementSecond();
    });
  }

  void _decrementSecond() {
    if (_secondsRemain <= 0) {
      setState(() {
        _isTapped = false;
        _timer?.cancel();
        _secondsRemain = 30;
      });
    } else {
      setState(() {
        _secondsRemain--;
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // Высота одна и та же: отсчёт сменяется ссылкой без сдвига соседей.
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 48),
    child: Center(heightFactor: 1, child: _content(context)),
  );

  Widget _content(BuildContext context) {
    if (_isTapped) {
      return Text(
        context.l10n.sendAgainAfter(_secondsRemain),
        style: PoraText.body.copyWith(color: context.colors.primaryDark),
      );
    } else {}
    return InkWell(
      hoverColor: context.colors.primary,
      onTap: () {
        // Сразу блокируем повтор: двойной тап не шлёт второй запрос
        setState(() => _isTapped = true);
        _startTimer();
        widget.onTap();
      },
      child: Text(
        context.l10n.otpResend,
        style: PoraText.subtitle.copyWith(
          color: context.colors.primary,
          fontSize: 18,
        ),
      ),
    );
  }
}
