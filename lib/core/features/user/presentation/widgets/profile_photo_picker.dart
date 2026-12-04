import 'package:material_ui/material_ui.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/features/user/presentation/store/user_profile_store.dart';

class ProfilePhotoPickerUserCreation extends StatelessWidget {
  const ProfilePhotoPickerUserCreation({
    super.key,
    this.onTap,
    required this.userProfileStore,
  });

  final VoidCallback? onTap;
  final UserProfileStore userProfileStore;

  ImageProvider? _getImageProvider(UserProfileStore store) {
    if (store.profileImage != null) {
      return FileImage(store.profileImage!);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Observer(
      builder: (context) {
        final imageProvider = _getImageProvider(userProfileStore);
        final isLoading = userProfileStore.isLoadingImage;
        return _buildPickerStack(context, imageProvider, isLoading);
      },
    );
  }

  Widget _buildPickerStack(
    BuildContext context,
    ImageProvider? imageProvider,
    bool? isLoading,
  ) {
    return GestureDetector(
      onTap: isLoading == true ? null : onTap,
      child: SizedBox(
        width: 70,
        height: 70,
        child: Stack(
          children: [
            Container(
              width: 120,
              height: 120,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: context.colors.surface,
                shape: BoxShape.circle,
                image: imageProvider != null
                    ? DecorationImage(image: imageProvider, fit: BoxFit.cover)
                    : null,
              ),
              child: imageProvider == null
                  ? PhosphorIcon(
                      PhosphorIconsRegular.user,
                      size: 46,
                      color: context.colors.primary,
                    )
                  : null,
            ),
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: context.colors.primary,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Theme.of(context).colorScheme.surface,
                    width: 3,
                  ),
                ),
                child: PhosphorIcon(
                  PhosphorIconsFill.camera,
                  size: 17,
                  color: context.colors.onPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
