import 'package:material_ui/material_ui.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/features/settings/presentation/store/settings_store.dart';
import 'package:pora/core/features/settings/presentation/widgets/profile_photo_picker.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';
import 'package:pora/core/internal/widgets/pora_card.dart';
import 'package:pora/core/internal/widgets/pora_setting_row.dart';

/// Карточка профиля пользователя в настройках.
class ProfileCard extends StatelessWidget {
  const ProfileCard({
    super.key,
    this.name = '',
    this.email = '',
    this.onTap,
    required this.settingsStore,
  });

  final String name;
  final String email;
  final VoidCallback? onTap;
  final SettingsStore settingsStore;

  @override
  Widget build(BuildContext context) {
    return PoraCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(
        horizontal: PoraSpacing.lg,
        vertical: 14,
      ),
      child: Row(
        children: [
          Center(
            child: ProfilePhotoPickerSettings(
              onTap: () async {
                await settingsStore.setProfileImage();
              },
              settingsStore: settingsStore,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: PoraText.navTitle.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  email,
                  style: PoraText.caption.copyWith(
                    color: context.colors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const PoraChevron(),
        ],
      ),
    );
  }
}
