import 'package:pora/core/internal/widgets/pora_snackbar.dart';
import 'package:pora/core/internal/errors/failure_text.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kReleaseMode;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/features/auth_and_validation/presentation/controller/privacy_store.dart';
import 'package:pora/core/features/settings/presentation/store/settings_store.dart';
import 'package:pora/core/features/settings/presentation/widgets/delete_account_dialog.dart';
import 'package:pora/core/features/settings/presentation/widgets/logout_dialog.dart';
import 'package:pora/core/features/settings/presentation/widgets/sign_in_settings_card.dart';
import 'package:pora/core/features/settings/presentation/widgets/support_message_bottom_bar.dart';
import 'package:pora/core/features/subscription/presentation/store/subscription_store.dart';
import 'package:pora/core/internal/di/export.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/features/settings/presentation/widgets/preference_rows.dart';
import 'package:pora/core/features/settings/presentation/widgets/profile_card.dart';
import 'package:pora/core/internal/feedback/app_feedback.dart';
import 'package:pora/core/internal/router/app_router.gr.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';
import 'package:pora/core/internal/widgets/under_bar_inset.dart';
import 'package:pora/core/internal/widgets/pora_rows_card.dart';
import 'package:pora/core/internal/widgets/pora_setting_row.dart';
import 'package:talker_flutter/talker_flutter.dart';
import 'package:pora/core/internal/widgets/soft_motion.dart';
import 'package:pora/core/internal/widgets/winter/winter_frame.dart';

/// Профиль и все настройки на одном экране.
@RoutePage()
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late final SettingsStore settingsStore;

  final PrivacyStore privacyStore = PrivacyStore();
  bool _askBeforeDelete = true;
  bool _askBeforeExit = true;

  @override
  void initState() {
    super.initState();
    settingsStore = SettingsStore()..getUserMe();
    GetIt.I<ItemDetailsPrefs>().shouldSkipDeleteConfirm().then((skip) {
      if (mounted) setState(() => _askBeforeDelete = !skip);
    });
    GetIt.I<ExitConfirmPrefs>().isEnabled().then((ask) {
      if (mounted) setState(() => _askBeforeExit = ask);
    });
  }

  /// Debug-инструменты (Talker) — только вне release и при DEBUG=true.
  bool get _debugTools =>
      !kReleaseMode && dotenv.getBool('DEBUG', fallback: false);

  Future<void> _logout() async {
    if (!await GetIt.I<QuickSignIn>().isEnabled()) {
      return settingsStore.logout();
    }
    if (!mounted) return;
    final choice = await askLogoutChoice(context);
    if (choice == null) return;
    await settingsStore.logout(
      keepQuickSignIn: choice == LogoutChoice.keepQuickSignIn,
    );
  }

  Future<void> _deleteAccount() async {
    if (settingsStore.isDeletingAccount) return;
    if (!await confirmDeleteAccount(context)) return;
    if (!mounted) return;
    // После удаления открывается вход: сообщение должно пережить этот экран.
    final messenger = ScaffoldMessenger.of(context);
    final l = context.l10n;
    final ok = await settingsStore.deleteAccount();
    PoraSnackbar.showOn(
      messenger,
      message: ok
          ? l.deleteAccountScheduled
          : FailureText.of(
              l,
              settingsStore.failure ??
                  const UnexpectedFailure('account is not deleted'),
              title: l.deleteAccountFailed,
            ).line(l),
      type: ok ? PoraSnackType.success : PoraSnackType.failure,
    );
  }

  Future<void> _setAskBeforeDelete(bool ask) async {
    setState(() => _askBeforeDelete = ask);
    await GetIt.I<ItemDetailsPrefs>().setSkipDeleteConfirm(!ask);
  }

  Future<void> _setAskBeforeExit(bool ask) async {
    setState(() => _askBeforeExit = ask);
    await GetIt.I<ExitConfirmPrefs>().setEnabled(ask);
  }

  Future<void> _setSound(bool on) async {
    final saved = AppFeedback.instance.setSoundEnabled(on);
    setState(() {});
    await saved;
  }

  Future<void> _setHaptics(bool on) async {
    final saved = AppFeedback.instance.setHapticsEnabled(on);
    setState(() {});
    await saved;
  }

  Future<void> _about() async {
    final info = await PackageInfo.fromPlatform();
    if (!mounted) return;
    showAboutDialog(
      context: context,
      applicationName: 'Pora',
      applicationVersion: info.version,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      body: WinterFrame(
        child: SafeArea(
          bottom: false,
          child: RefreshIndicator.adaptive(
            onRefresh: settingsStore.getUserMe,
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                PoraSpacing.lg,
                PoraSpacing.sm,
                PoraSpacing.lg,
                PoraSpacing.xxl + underBarInset(context),
              ),
              children: [
                Text(l.navProfile, style: PoraText.display),
                const SizedBox(height: PoraSpacing.lg),
                Observer(
                  builder: (_) {
                    final user = settingsStore.user;
                    final name = '${user?.name ?? ''} ${user?.surname ?? ''}'
                        .trim();
                    return ProfileCard(
                      settingsStore: settingsStore,
                      name: name,
                      email: user?.phone ?? user?.email ?? '',
                      onTap: () async {
                        await context.router.push(
                          UserCreateProfileRoute(
                            isUpdating: true,
                            initialName: name,
                          ),
                        );
                        if (mounted) await settingsStore.getUserMe();
                      },
                    );
                  },
                ),
                const SizedBox(height: PoraSpacing.lg),
                PoraRowsCard(
                  children: [
                    PoraSettingRow(
                      icon: PhosphorIconsRegular.usersThree,
                      label: l.friendsTitle,
                      trailing: const PoraChevron(),
                      onTap: () => context.router.push(const FriendsRoute()),
                    ),
                    Observer(
                      builder: (_) {
                        final status = GetIt.I<SubscriptionStore>().status;
                        return SoftSize(
                          child: PoraSettingRow(
                            icon: PhosphorIconsRegular.crown,
                            label: l.premiumTitle,
                            subtitle: status == null
                                ? null
                                : status.premium
                                ? l.premiumActive
                                : l.premiumSettingsSubtitle,
                            trailing: const PoraChevron(),
                            onTap: () => context.router.push(
                              PremiumRoute(source: 'settings'),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: PoraSpacing.lg),
                PoraRowsCard(
                  children: [
                    const ThemeRow(),
                    const LanguageRow(),
                    const PushPermissionRow(),
                    PoraSettingRow(
                      icon: PhosphorIconsRegular.speakerHigh,
                      label: l.settingsSounds,
                      trailing: Switch(
                        value: AppFeedback.instance.soundEnabled,
                        onChanged: _setSound,
                      ),
                    ),
                    PoraSettingRow(
                      icon: PhosphorIconsRegular.vibrate,
                      label: l.settingsHaptics,
                      trailing: Switch(
                        value: AppFeedback.instance.hapticsEnabled,
                        onChanged: _setHaptics,
                      ),
                    ),
                    PoraSettingRow(
                      icon: PhosphorIconsRegular.warning,
                      label: l.askBeforeDelete,
                      trailing: Switch(
                        value: _askBeforeDelete,
                        onChanged: _setAskBeforeDelete,
                      ),
                    ),
                    // Кнопка «Назад» есть только на Android.
                    if (defaultTargetPlatform == TargetPlatform.android)
                      PoraSettingRow(
                        icon: PhosphorIconsRegular.signOut,
                        label: l.askBeforeExit,
                        trailing: Switch(
                          value: _askBeforeExit,
                          onChanged: _setAskBeforeExit,
                        ),
                      ),
                    PoraSettingRow(
                      icon: PhosphorIconsRegular.chatCircle,
                      label: l.advancedSettings,
                      trailing: const PoraChevron(),
                      onTap: () =>
                          context.router.push(const AdvancedSettingsRoute()),
                    ),
                  ],
                ),
                const SizedBox(height: PoraSpacing.lg),
                const SignInSettingsCard(),
                const SizedBox(height: PoraSpacing.lg),
                PoraRowsCard(
                  children: [
                    PoraSettingRow(
                      icon: PhosphorIconsRegular.question,
                      label: l.helpTitle,
                      trailing: const PoraChevron(),
                      onTap: () => context.router.push(const HelpRoute()),
                    ),
                    PoraSettingRow(
                      icon: PhosphorIconsRegular.lifebuoy,
                      label: l.supportMessage,
                      onTap: () => showSupportMessageSheet(
                        context,
                        onSend: (kind, text) async {
                          final sent = await settingsStore.sendSupportMessage(
                            text: text,
                            kind: kind,
                          );
                          if (sent) return null;
                          return settingsStore.failure ??
                              const UnexpectedFailure('message is not sent');
                        },
                      ),
                    ),
                    PoraSettingRow(
                      icon: PhosphorIconsRegular.lock,
                      label: l.settingsPrivacy,
                      onTap: privacyStore.openPrivacy,
                    ),
                    PoraSettingRow(
                      icon: PhosphorIconsRegular.fileText,
                      label: l.legalTerms,
                      onTap: privacyStore.openTerms,
                    ),
                    PoraSettingRow(
                      icon: PhosphorIconsRegular.copyright,
                      label: l.legalRights,
                      onTap: privacyStore.openRights,
                    ),
                    PoraSettingRow(
                      icon: PhosphorIconsRegular.info,
                      label: l.settingsAboutPora,
                      onTap: _about,
                    ),
                    if (_debugTools)
                      PoraSettingRow(
                        icon: PhosphorIconsRegular.bug,
                        label: 'Talker',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => TalkerScreen(talker: Logger.talker),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: PoraSpacing.lg),
                PoraRowsCard(
                  children: [
                    PoraSettingRow(
                      icon: PhosphorIconsRegular.signOut,
                      label: l.settingsLogout,
                      onTap: _logout,
                    ),
                    PoraSettingRow(
                      icon: PhosphorIconsRegular.trash,
                      label: l.settingsDeleteAccount,
                      danger: true,
                      onTap: _deleteAccount,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
