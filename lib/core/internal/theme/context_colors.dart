import 'package:material_ui/material_ui.dart';
import 'package:pora/core/internal/theme/themes_colors/dark_colors/app_colors_dark.dart';
import 'package:pora/core/internal/theme/themes_colors/light_colors/app_colors.dart';

extension AppColorsX on BuildContext {
  AppColors get colors => Theme.of(this).brightness == Brightness.dark
      ? AppColors.dark
      : AppColors.light;
}

/// Цвета, зависящие от темы. В виджетах берите их отсюда, а не из
/// `PoraColors` — иначе тёмная тема получит светлые значения.
class AppColors {
  const AppColors._({
    required this.primary,
    required this.primaryDark,
    required this.primaryTint,
    required this.onPrimary,
    required this.danger,
    required this.ink,
    required this.inkInverse,
    required this.textMuted,
    required this.textSubtle,
    required this.surface,
    required this.surfaceAlt,
    required this.border,
    required this.divider,
    required this.bg,
  });

  static const AppColors light = AppColors._(
    primary: PoraColors.primary,
    primaryDark: PoraColors.primaryDark,
    primaryTint: PoraColors.primaryTint,
    onPrimary: PoraColors.inkInverse,
    danger: PoraColors.danger,
    ink: PoraColors.ink,
    inkInverse: PoraColors.inkInverse,
    textMuted: PoraColors.textMuted,
    textSubtle: PoraColors.textSubtle,
    surface: PoraColors.surface,
    surfaceAlt: PoraColors.surface,
    border: PoraColors.border,
    divider: PoraColors.divider,
    bg: PoraColors.bg,
  );

  static const AppColors dark = AppColors._(
    primary: PoraColorsDark.primary,
    primaryDark: PoraColorsDark.primaryDark,
    primaryTint: PoraColorsDark.primaryTint,
    onPrimary: PoraColorsDark.inkInverse,
    danger: PoraColorsDark.danger,
    ink: PoraColorsDark.ink,
    inkInverse: PoraColorsDark.inkInverse,
    textMuted: PoraColorsDark.textMuted,
    textSubtle: PoraColorsDark.textSubtle,
    surface: PoraColorsDark.surface,
    surfaceAlt: PoraColorsDark.surfaceAlt,
    border: PoraColorsDark.border,
    divider: PoraColorsDark.divider,
    bg: PoraColorsDark.bg,
  );

  final Color primary;

  /// Текст и иконки на [primaryTint].
  final Color primaryDark;
  final Color primaryTint;

  /// Текст на [primary].
  final Color onPrimary;
  final Color danger;
  final Color ink;
  final Color inkInverse;
  final Color textMuted;
  final Color textSubtle;
  final Color surface;
  final Color surfaceAlt;
  final Color border;
  final Color divider;
  final Color bg;
}
