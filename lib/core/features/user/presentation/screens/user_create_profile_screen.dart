import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get_it/get_it.dart';
import 'package:pora/core/features/auth_and_validation/presentation/widgets/auth_layout.dart';
import 'package:pora/core/features/user/presentation/store/user_profile_store.dart';
import 'package:pora/core/features/user/presentation/widgets/profile_photo_picker.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/notifications/device_token_sync.dart';
import 'package:pora/core/internal/router/app_router.gr.dart';
import 'package:pora/core/internal/router/guard/auth_state.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/widgets/pora_buttons.dart';

/// Имя и фото: последний шаг регистрации, он же — правка профиля.
@RoutePage()
class UserCreateProfilePage extends StatefulWidget {
  const UserCreateProfilePage({
    super.key,
    this.isUpdating = false,
    this.initialName = '',
  });

  final bool isUpdating;
  final String initialName;

  @override
  State<UserCreateProfilePage> createState() => _UserCreateProfilePageState();
}

class _UserCreateProfilePageState extends State<UserCreateProfilePage> {
  final _store = UserProfileStore();
  late final _name = TextEditingController(text: widget.initialName);
  bool _busy = false;
  bool _nameMissing = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save({bool skip = false}) async {
    if (_busy) return;
    final name = _name.text.trim();
    if (name.isEmpty && !skip) {
      setState(() => _nameMissing = true);
      return;
    }
    setState(() => _busy = true);
    await _store.pushUserInformation(name: skip ? '' : name);
    if (!mounted) return;
    if (widget.isUpdating) {
      await context.router.maybePop();
      return;
    }
    GetIt.I<AuthState>().setAuthenticated();
    unawaited(syncDeviceToken());
    await context.router.replaceAll([const MainShellRoute()]);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AuthLayout(
      title: l.userCreateProfileTitle,
      subtitle: l.userCreateProfileSubtitle,
      action: PoraPrimaryButton(
        isLoading: _busy,
        label: widget.isUpdating ? l.save : l.userCreateProfileNext,
        onPressed: _save,
      ),
      footer: widget.isUpdating
          ? null
          : TextButton(
              onPressed: () => _save(skip: true),
              child: Text(l.userCreateProfileSkip),
            ),
      children: [
        Center(
          child: ProfilePhotoPickerUserCreation(
            onTap: _store.setProfileImage,
            userProfileStore: _store,
          ),
        ),
        const SizedBox(height: PoraSpacing.xxl),
        TextField(
          controller: _name,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          maxLength: 60,
          onChanged: (_) {
            if (_nameMissing) setState(() => _nameMissing = false);
          },
          onSubmitted: (_) => _save(),
          decoration: InputDecoration(
            hintText: l.userCreateProfileNameHint,
            counterText: '',
            errorText: _nameMissing ? l.userCreateProfileNameRequired : null,
          ),
        ),
      ],
    );
  }
}
