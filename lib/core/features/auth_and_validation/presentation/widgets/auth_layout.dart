import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';
import 'package:pora/core/internal/widgets/soft_motion.dart';
import 'package:pora/core/internal/widgets/winter/winter_frame.dart';

/// Шаг входа: вопрос, поле, кнопка. Кнопка идёт сразу за полем — её видно
/// и над клавиатурой.
class AuthLayout extends StatelessWidget {
  const AuthLayout({
    super.key,
    required this.title,
    required this.subtitle,
    required this.children,
    required this.action,
    this.footer,
    this.logo,
    this.visible = true,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;
  final Widget action;
  final Widget? footer;

  /// Знак приложения на первом шаге, где кнопки «назад» нет.
  final Widget? logo;

  /// Содержимое проявляется целиком, когда известен его состав.
  final bool visible;

  @override
  Widget build(BuildContext context) {
    final canPop = context.router.canPop();
    return Scaffold(
      body: WinterFrame(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: AnimatedOpacity(
                opacity: visible ? 1 : 0,
                duration: PoraMotionSpec.fadeDuration,
                curve: Curves.easeOut,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    PoraSpacing.screen,
                    PoraSpacing.sm,
                    PoraSpacing.screen,
                    PoraSpacing.xxl,
                  ),
                  children: [
                    SizedBox(
                      height: 48,
                      child: canPop
                          ? Align(
                              alignment: Alignment.centerLeft,
                              child: IconButton(
                                padding: EdgeInsets.zero,
                                alignment: Alignment.centerLeft,
                                onPressed: () => context.router.maybePop(),
                                tooltip: MaterialLocalizations.of(context)
                                    .backButtonTooltip,
                                icon: const Icon(
                                  PhosphorIconsRegular.caretLeft,
                                  size: 26,
                                ),
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(height: PoraSpacing.lg),
                    if (logo != null) ...[
                      Align(alignment: Alignment.centerLeft, child: logo),
                      const SizedBox(height: PoraSpacing.lg),
                    ],
                    SoftSize(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(title, style: PoraText.display),
                          const SizedBox(height: PoraSpacing.sm),
                          Text(
                            subtitle,
                            style: PoraText.subtitle.copyWith(
                              color: context.colors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: PoraSpacing.xxl),
                    ...children,
                    const SizedBox(height: PoraSpacing.xxl),
                    action,
                    if (footer != null) ...[
                      const SizedBox(height: PoraSpacing.md),
                      footer!,
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
