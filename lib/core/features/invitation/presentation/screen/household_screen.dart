import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/features/auth_and_validation/presentation/widgets/auth_layout.dart';
import 'package:pora/core/features/invitation/presentation/store/invitations_store.dart';
import 'package:pora/core/features/invitation/presentation/widgets/invite_qr.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';
import 'package:pora/core/internal/widgets/pora_buttons.dart';
import 'package:pora/core/internal/widgets/pora_message.dart';
import 'package:pora/core/internal/widgets/pora_motion.dart';
import 'package:pora/core/internal/widgets/pora_snackbar.dart';
import 'package:pora/core/internal/network/connectivity/connectivity_guard.dart';

/// Пригласить людей в список: QR, код и ссылка сразу на одном экране.
@RoutePage()
class InvitePage extends StatefulWidget {
  const InvitePage({super.key, required this.familyId});

  final String familyId;

  @override
  State<InvitePage> createState() => _InvitePageState();
}

class _InvitePageState extends State<InvitePage> {
  final _store = InvitationsStore();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() => _store.generateLinkCode(familyId: widget.familyId);

  Future<void> _copy(String code) async {
    await _store.copyToClipboard(code);
    if (!mounted) return;
    PoraSnackbar.show(
      context,
      message: context.l10n.householdCopyCode,
      type: PoraSnackType.success,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Observer(
      builder: (context) {
        final code = _store.linkCode;
        final link = _store.linkUrl ?? code;
        return AuthLayout(
          title: l.householdInviteTitle,
          subtitle: l.householdInviteDescription,
          action: PoraPrimaryButton(
            label: l.householdShareLink,
            onPressed: link == null
                ? null
                : () => _store.shareLinkCode(linkCodeOrLinkUrl: link),
          ),
          children: [
            if (code != null && link != null) ...[
              InviteQr(data: link),
              const SizedBox(height: PoraSpacing.xl),
              Material(
                color: context.colors.surface,
                borderRadius: PoraRadii.input,
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  onTap: () => _copy(code),
                  title: Text(
                    code,
                    style: PoraText.code,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Icon(
                    PhosphorIconsRegular.copy,
                    semanticLabel: l.householdCopyPill,
                  ),
                ),
              ),
            ] else if (_store.isSuccess == false)
              PoraMessage(
                clip: PoraClip.failure(online: ConnectivityGuard.isOnline()),
                title: l.commonError,
                actionLabel: l.retry,
                onAction: _load,
              )
            else
              const SizedBox(height: 220, child: PoraLoader()),
          ],
        );
      },
    );
  }
}
