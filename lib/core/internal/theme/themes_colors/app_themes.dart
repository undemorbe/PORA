import 'package:material_ui/material_ui.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';
import 'package:pora/core/internal/theme/themes_colors/dark_colors/app_colors_dark.dart';
import 'package:pora/core/internal/theme/themes_colors/light_colors/app_colors.dart';

abstract class PoraTheme {
  static final ThemeData light = _build(
    Brightness.light,
    AppColors.light,
    toggleOff: PoraColors.toggleOff,
  );

  static final ThemeData dark = _build(
    Brightness.dark,
    AppColors.dark,
    toggleOff: PoraColorsDark.toggleOff,
  );

  static ThemeData _build(
    Brightness brightness,
    AppColors c, {
    required Color toggleOff,
  }) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.primary,
      onPrimary: c.onPrimary,
      secondary: c.primary,
      onSecondary: c.onPrimary,
      error: c.danger,
      onError: c.onPrimary,
      surface: c.bg,
      onSurface: c.ink,
      onSurfaceVariant: c.textMuted,
      surfaceContainerHighest: c.surface,
      outline: c.border,
    );
    const buttonShape = RoundedRectangleBorder(borderRadius: PoraRadii.button);
    const buttonSize = Size.fromHeight(PoraSizes.buttonHeight);
    OutlineInputBorder field(BorderSide side) =>
        OutlineInputBorder(borderRadius: PoraRadii.input, borderSide: side);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: kPoraFontFamily,
      scaffoldBackgroundColor: c.bg,
      colorScheme: scheme,
      dividerColor: c.divider,
      cardColor: c.surface,
      textTheme: TextTheme(
        displaySmall: PoraText.display,
        headlineMedium: PoraText.title,
        titleLarge: PoraText.heading,
        titleMedium: PoraText.navTitle,
        bodyLarge: PoraText.bodyLarge,
        bodyMedium: PoraText.body,
        bodySmall: PoraText.caption,
        labelLarge: PoraText.button,
        labelSmall: PoraText.overline,
      ).apply(bodyColor: c.ink, displayColor: c.ink),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: c.primary,
          foregroundColor: c.onPrimary,
          minimumSize: buttonSize,
          elevation: 0,
          textStyle: PoraText.button,
          shape: buttonShape,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: c.surface,
          foregroundColor: c.ink,
          minimumSize: buttonSize,
          side: BorderSide.none,
          textStyle: PoraText.button,
          shape: buttonShape,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: c.primary,
          textStyle: PoraText.button,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surfaceAlt,
        hintStyle: PoraText.body.copyWith(color: c.textSubtle),
        contentPadding: const EdgeInsets.all(16),
        border: field(BorderSide.none),
        enabledBorder: field(BorderSide.none),
        focusedBorder: field(BorderSide(color: c.primary, width: 2)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.bg,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: PoraRadii.tileR),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.bg,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: PoraRadii.tile),
      ),
      popupMenuTheme: PopupMenuThemeData(
        // Тень на тёмном фоне не видна — меню отделяет цвет.
        color: brightness == Brightness.dark ? c.surfaceAlt : c.bg,
        surfaceTintColor: Colors.transparent,
        textStyle: PoraText.body.copyWith(color: c.ink),
        shape: const RoundedRectangleBorder(borderRadius: PoraRadii.button),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 64,
        indicatorColor: Colors.transparent,
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            size: 26,
            color: s.contains(WidgetState.selected) ? c.primary : c.textMuted,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => PoraText.small.copyWith(
            fontWeight: FontWeight.w500,
            color: s.contains(WidgetState.selected) ? c.primary : c.textMuted,
          ),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: const WidgetStatePropertyAll(Colors.white),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? c.primary : toggleOff,
        ),
      ),
    );
  }
}
