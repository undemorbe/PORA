import 'dart:io';

import 'package:auto_route/auto_route.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:pora/core/features/predictions_ai/presentation/widgets/pora_chat_sheet.dart';
import 'package:pora/core/features/predictions_ai/presentation/widgets/tip_topics_editor.dart';
import 'package:pora/core/features/subscription/presentation/premium_gate.dart';
import 'package:pora/core/internal/widgets/fade_slide_in.dart';
import 'package:get_it/get_it.dart';
import 'package:liquid_glass_easy/liquid_glass_easy.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/features/item_detail/data/datasource/local_prefs.dart';
import 'package:pora/core/internal/router/app_router.gr.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/localization/l10n/locales.dart';
import 'package:pora/core/internal/localization/store/localization_store.dart';
import 'package:pora/core/internal/notifications/device_token_sync.dart';
import 'package:pora/core/internal/notifications/notification_service.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/theme/themes_colors/light_colors/app_colors.dart';
import 'package:pora/core/internal/theme/store/theme_store.dart';
import 'package:pora/core/internal/widgets/pora_rows_card.dart';
import 'package:pora/core/internal/widgets/pora_snackbar.dart';
import 'package:pora/core/internal/widgets/screen_back_header.dart';
import 'package:pora/core/internal/widgets/section_label.dart';

@RoutePage()
class AdvancedSettingsPage extends StatefulWidget {
  const AdvancedSettingsPage({super.key});

  @override
  State<AdvancedSettingsPage> createState() => _AdvancedSettingsPageState();
}

class _AdvancedSettingsPageState extends State<AdvancedSettingsPage> {
  AuthorizationStatus? _notifStatus;
  bool _askBeforeDelete = true;

  @override
  void initState() {
    super.initState();
    _refreshPermission();
    _loadDeletePref();
  }

  bool get _firebaseReady => Firebase.apps.isNotEmpty;

  Future<void> _refreshPermission() async {
    if (!_firebaseReady) return;
    try {
      final s = await FirebaseMessaging.instance.getNotificationSettings();
      if (!mounted) return;
      setState(() => _notifStatus = s.authorizationStatus);
    } catch (_) {
      /* Firebase не инициализирован / нет push profile */
    }
  }

  Future<void> _requestPermission() async {
    if (!_firebaseReady) return;
    try {
      final s = await FirebaseMessaging.instance.requestPermission();
      if (!mounted) return;
      setState(() => _notifStatus = s.authorizationStatus);
    } catch (_) {}
  }

  Future<void> _loadDeletePref() async {
    final skip = await GetIt.I<ItemDetailsPrefs>().shouldSkipDeleteConfirm();
    if (!mounted) return;
    setState(() => _askBeforeDelete = !skip);
  }

  Future<void> _setDeletePref(bool ask) async {
    setState(() => _askBeforeDelete = ask);
    await GetIt.I<ItemDetailsPrefs>().setSkipDeleteConfirm(!ask);
  }

  Future<void> _resyncDeviceToken() async {
    await syncDeviceToken(force: true);
    if (!mounted) return;
    PoraSnackbar.show(context, message: context.l10n.tokenSynced);
    setState(() {}); // rerender для обновления token preview
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          switchInCurve: Curves.easeOutCubic,
          child: ListView(
            key: ValueKey(context.l10n.advancedSettings),
            padding: const EdgeInsets.fromLTRB(
              PoraSpacing.screen,
              PoraSpacing.sm,
              PoraSpacing.screen,
              PoraSpacing.xxl,
            ),
            children: [
              FadeSlideIn(
                delay: const Duration(milliseconds: 40),
                child: ScreenBackHeader(title: l.advancedSettings),
              ),
              const SizedBox(height: PoraSpacing.lg),

              FadeSlideIn(
                delay: const Duration(milliseconds: 100),
                child: SectionLabel(l.appearance),
              ),
              const FadeSlideIn(
                delay: Duration(milliseconds: 140),
                child: _ThemePicker(),
              ),
              const SizedBox(height: PoraSpacing.lg),

              FadeSlideIn(
                delay: const Duration(milliseconds: 200),
                child: SectionLabel(l.language),
              ),
              const FadeSlideIn(
                delay: Duration(milliseconds: 240),
                child: _LanguagePicker(),
              ),
              const SizedBox(height: PoraSpacing.lg),

              FadeSlideIn(
                delay: const Duration(milliseconds: 300),
                child: SectionLabel(l.notificationsPermission),
              ),
              FadeSlideIn(
                delay: const Duration(milliseconds: 340),
                child: PoraRowsCard(
                  children: [
                    _PermissionRow(
                      status: _notifStatus,
                      onRequest: _requestPermission,
                    ),
                    _PushTokenRow(onResync: _resyncDeviceToken),
                  ],
                ),
              ),
              const SizedBox(height: PoraSpacing.lg),

              FadeSlideIn(
                delay: const Duration(milliseconds: 400),
                child: SectionLabel(l.confirmations),
              ),
              FadeSlideIn(
                delay: const Duration(milliseconds: 440),
                child: PoraRowsCard(
                  children: [
                    Platform.isIOS
                        ? ListTile(
                            title: Text(
                              l.askBeforeDelete,
                              style: PoraText.itemTitle,
                            ),
                            leading: const Icon(PhosphorIconsRegular.trash),
                            contentPadding: const EdgeInsets.only(left: 16),
                            trailing: LiquidGlassToggle(
                              value: _askBeforeDelete,
                              onChanged: _setDeletePref,
                            ),
                          )
                        : SwitchListTile(
                            title: Text(
                              l.askBeforeDelete,
                              style: PoraText.itemTitle,
                            ),
                            secondary: const Icon(PhosphorIconsRegular.trash),
                            value: _askBeforeDelete,
                            onChanged: _setDeletePref,
                          ),
                  ],
                ),
              ),
              const SizedBox(height: PoraSpacing.lg),

              FadeSlideIn(
                delay: const Duration(milliseconds: 470),
                child: SectionLabel(l.tipTopicsSectionTitle),
              ),
              const FadeSlideIn(
                delay: Duration(milliseconds: 490),
                child: TipTopicsEditor(),
              ),
              const SizedBox(height: PoraSpacing.lg),

              FadeSlideIn(
                delay: const Duration(milliseconds: 494),
                child: SectionLabel(l.aiModelSettingsSection),
              ),
              FadeSlideIn(
                delay: const Duration(milliseconds: 498),
                child: PoraRowsCard(
                  children: [
                    ListTile(
                      leading: const Icon(PhosphorIconsFill.robot),
                      title: Text(l.aiConfigRow, style: PoraText.itemTitle),
                      subtitle: Text(
                        l.aiConfigRowSubtitle,
                        style: PoraText.small.copyWith(
                          color: context.colors.textSubtle,
                        ),
                      ),
                      trailing: const Icon(PhosphorIconsRegular.caretRight),
                      onTap: () async {
                        if (await ensurePremium(context, source: 'ai_config') &&
                            context.mounted) {
                          context.router.push(const AiConfigRoute());
                        }
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: PoraSpacing.lg),

              FadeSlideIn(
                delay: const Duration(milliseconds: 500),
                child: SectionLabel(l.about),
              ),
              FadeSlideIn(
                delay: const Duration(milliseconds: 540),
                child: PoraRowsCard(
                  children: [
                    ListTile(
                      leading: const Icon(PhosphorIconsFill.sparkle),
                      title: Text(l.aiCtaTitle, style: PoraText.itemTitle),
                      subtitle: Text(
                        l.aiCtaSubtitle,
                        style: PoraText.small.copyWith(
                          color: context.colors.textSubtle,
                        ),
                      ),
                      trailing: const Icon(PhosphorIconsRegular.caretRight),
                      onTap: () => openPoraChatSheet(context),
                    ),
                    ListTile(
                      leading: const Icon(PhosphorIconsRegular.question),
                      title: Text(l.showTutorial, style: PoraText.itemTitle),
                      trailing: const Icon(PhosphorIconsRegular.caretRight),
                      onTap: () => context.router.push(
                        TutorialRoute(fromSettings: true),
                      ),
                    ),
                    ListTile(
                      leading: const Icon(PhosphorIconsRegular.broadcast),
                      title: Text(
                        l.liveActivityTestRow,
                        style: PoraText.itemTitle,
                      ),
                      trailing: const Icon(PhosphorIconsRegular.playCircle),
                      onTap: () =>
                          NotificationService.instance.importantReminder.show(
                            itemId: 'live-activity-test',
                            productName: l.liveActivityTestSample,
                            fromUser: 'PORA',
                          ),
                    ),
                    ListTile(
                      leading: const Icon(PhosphorIconsRegular.info),
                      title: Text(l.version, style: PoraText.itemTitle),
                      trailing: Text('1.0.0', style: PoraText.small),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThemePicker extends StatelessWidget {
  const _ThemePicker();

  @override
  Widget build(BuildContext context) {
    final store = GetIt.I<ThemeStore>();
    final l = context.l10n;
    return Observer(
      builder: (context) => RadioGroup<ThemeMode>(
        groupValue: store.themeMode,
        onChanged: (v) {
          if (v != null) store.setThemeMode(v);
        },
        child: PoraRowsCard(
          children: [
            for (final entry in const [
              (ThemeMode.system, PhosphorIconsRegular.deviceMobile),
              (ThemeMode.light, PhosphorIconsRegular.sun),
              (ThemeMode.dark, PhosphorIconsRegular.moon),
            ])
              RadioListTile<ThemeMode>.adaptive(
                value: entry.$1,
                activeColor: PoraColors.primary,
                radioBackgroundColor: WidgetStateColor.resolveWith((_) {
                  return Theme.of(context).colorScheme.onSurface;
                }),
                secondary: Icon(entry.$2),
                title: Text(_label(l, entry.$1), style: PoraText.itemTitle),
              ),
          ],
        ),
      ),
    );
  }

  String _label(dynamic l, ThemeMode m) => switch (m) {
    ThemeMode.system => l.themeSystem,
    ThemeMode.light => l.themeLight,
    ThemeMode.dark => l.themeDark,
  };
}

class _LanguagePicker extends StatelessWidget {
  const _LanguagePicker();

  static const _labels = {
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
      builder: (context) => RadioGroup<String>(
        groupValue: store.currentLocale,
        onChanged: (v) {
          if (v != null) store.setCurrentLocale(newLocale: v);
        },
        child: PoraRowsCard(
          children: [
            for (final locale in Locales.supportedLocales)
              RadioListTile<String>.adaptive(
                value: locale.languageCode,
                activeColor: PoraColors.primary,
                title: Text(
                  _labels[locale.languageCode] ?? locale.languageCode,
                  style: PoraText.itemTitle,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PushTokenRow extends StatelessWidget {
  const _PushTokenRow({required this.onResync});
  final VoidCallback onResync;

  @override
  Widget build(BuildContext context) {
    final token = NotificationService.instance.fcmToken;
    final preview = token == null
        ? '—'
        : '${token.substring(0, token.length.clamp(0, 12))}…';
    return ListTile(
      leading: const Icon(PhosphorIconsRegular.key),
      title: Text(context.l10n.pushToken, style: PoraText.itemTitle),
      subtitle: Text(
        preview,
        style: PoraText.small.copyWith(color: context.colors.textSubtle),
      ),
      trailing: TextButton(
        onPressed: onResync,
        child: Text(context.l10n.resync),
      ),
    );
  }
}

class _PermissionRow extends StatelessWidget {
  const _PermissionRow({required this.status, required this.onRequest});
  final AuthorizationStatus? status;
  final VoidCallback onRequest;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final (label, color, canRequest) = switch (status) {
      AuthorizationStatus.authorized ||
      AuthorizationStatus.provisional => (l.granted, PoraColors.success, false),
      AuthorizationStatus.denied => (l.denied, PoraColors.danger, true),
      _ => (l.notDetermined, context.colors.textMuted, true),
    };
    return ListTile(
      leading: const Icon(PhosphorIconsRegular.bell),
      title: Text(l.notificationsPermission, style: PoraText.itemTitle),
      subtitle: Text(label, style: PoraText.small.copyWith(color: color)),
      trailing: canRequest
          ? TextButton(onPressed: onRequest, child: Text(l.requestPermission))
          : const Icon(Icons.check, color: PoraColors.success),
    );
  }
}
