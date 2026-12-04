import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:get_it/get_it.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/localization/l10n/locales.dart';
import 'package:pora/core/internal/localization/store/localization_store.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/theme/store/theme_store.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';
import 'package:pora/core/internal/widgets/pora_setting_row.dart';

/// Значение справа, а при крупном системном шрифте — под названием.
class _ValueRow extends StatelessWidget {
  const _ValueRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final below = MediaQuery.textScalerOf(context).scale(1) > 1.25;
    return PoraSettingRow(
      icon: icon,
      label: label,
      subtitle: below ? value : null,
      trailing: below
          ? null
          : Text(
              value,
              style: PoraText.body.copyWith(color: context.colors.textMuted),
            ),
      onTap: onTap,
    );
  }
}

/// Строка с текущим значением; тап открывает список вариантов.
class _ChoiceRow<T> extends StatelessWidget {
  const _ChoiceRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final IconData icon;
  final String label;
  final T value;
  final Map<T, String> options;
  final ValueChanged<T> onChanged;

  Future<void> _pick(BuildContext context) async {
    final picked = await showModalBottomSheet<T>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            for (final e in options.entries)
              ListTile(
                selected: e.key == value,
                title: Text(e.value, style: PoraText.bodyLarge),
                trailing: e.key == value
                    ? const Icon(PhosphorIconsBold.check)
                    : null,
                onTap: () => Navigator.of(context).pop(e.key),
              ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) => _ValueRow(
    icon: icon,
    label: label,
    value: options[value] ?? '',
    onTap: () => _pick(context),
  );
}

class ThemeRow extends StatelessWidget {
  const ThemeRow({super.key});

  @override
  Widget build(BuildContext context) {
    final store = GetIt.I<ThemeStore>();
    final l = context.l10n;
    return Observer(
      builder: (_) => _ChoiceRow<ThemeMode>(
        icon: PhosphorIconsRegular.sun,
        label: l.appearance,
        value: store.themeMode,
        options: {
          ThemeMode.system: l.themeSystem,
          ThemeMode.light: l.themeLight,
          ThemeMode.dark: l.themeDark,
        },
        onChanged: store.setThemeMode,
      ),
    );
  }
}

class LanguageRow extends StatelessWidget {
  const LanguageRow({super.key});

  static const _names = {
    'ru': 'Русский',
    'en': 'English',
    'fr': 'Français',
    'de': 'Deutsch',
    'zh': '中文',
  };

  @override
  Widget build(BuildContext context) {
    final store = GetIt.I<LocalizationStore>();
    return Observer(
      builder: (_) => _ChoiceRow<String>(
        icon: PhosphorIconsRegular.globe,
        label: context.l10n.language,
        value: store.currentLocale,
        options: {
          for (final locale in Locales.supportedLocales)
            locale.languageCode:
                _names[locale.languageCode] ?? locale.languageCode,
        },
        onChanged: (v) => store.setCurrentLocale(newLocale: v),
      ),
    );
  }
}

/// Разрешение на уведомления: состояние, а если не выдано — запрос по тапу.
class PushPermissionRow extends StatefulWidget {
  const PushPermissionRow({super.key});

  @override
  State<PushPermissionRow> createState() => _PushPermissionRowState();
}

class _PushPermissionRowState extends State<PushPermissionRow> {
  AuthorizationStatus? _status;

  @override
  void initState() {
    super.initState();
    _update((fcm) => fcm.getNotificationSettings());
  }

  Future<void> _update(
    Future<NotificationSettings> Function(FirebaseMessaging) read,
  ) async {
    if (Firebase.apps.isEmpty) return;
    try {
      final settings = await read(FirebaseMessaging.instance);
      if (mounted) setState(() => _status = settings.authorizationStatus);
    } catch (_) {
      // Нет push-профиля — оставляем «не запрошено».
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final granted =
        _status == AuthorizationStatus.authorized ||
        _status == AuthorizationStatus.provisional;
    final label = granted
        ? l.granted
        : _status == AuthorizationStatus.denied
        ? l.denied
        : l.requestPermission;
    return _ValueRow(
      icon: PhosphorIconsRegular.bell,
      label: l.settingsNotifications,
      value: label,
      onTap: granted ? null : () => _update((fcm) => fcm.requestPermission()),
    );
  }
}
