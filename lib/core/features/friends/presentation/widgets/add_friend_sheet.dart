import 'package:flutter/services.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/features/friends/presentation/friend_actions.dart';
import 'package:pora/core/features/friends/presentation/store/friends_store.dart';
import 'package:pora/core/features/invitation/domain/invite_code.dart';
import 'package:pora/core/internal/errors/api_error_code.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/errors/failure_text.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/links/share_conf.dart';
import 'package:pora/core/internal/network/connectivity/connectivity_guard.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';
import 'package:pora/core/internal/widgets/pora_buttons.dart';
import 'package:pora/core/internal/widgets/pora_snackbar.dart';

/// Добавить друга: ввести его код или отправить свой.
Future<void> showAddFriendSheet(BuildContext context) async {
  if (!await ConnectivityGuard.checkWrite(context) || !context.mounted) return;
  final message = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    builder: (_) => const _AddFriendSheet(),
  );
  if (message == null || !context.mounted) return;
  PoraSnackbar.show(context, message: message, type: PoraSnackType.success);
}

class _AddFriendSheet extends StatefulWidget {
  const _AddFriendSheet();

  @override
  State<_AddFriendSheet> createState() => _AddFriendSheetState();
}

class _AddFriendSheetState extends State<_AddFriendSheet> {
  final _store = GetIt.I<FriendsStore>();
  final _code = TextEditingController();
  FailureText? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  FailureText get _wrongCode => FailureText(
    context.l10n.friendsCodeWrong,
    context.l10n.errorInviteCodeHint,
  );

  FailureText _explain(Failure failure) => switch (failure) {
    ApiFailure(code: ApiErrorCode.notFound || ApiErrorCode.invalidInput) =>
      _wrongCode,
    _ => FriendActions.explain(
      context.l10n,
      failure,
      conflict: context.l10n.friendsRequestExists,
    ),
  };

  Future<void> _submit() async {
    if (_code.text.trim().isEmpty) return;
    final code = parseInviteCode(_code.text);
    if (code == null) return setState(() => _error = _wrongCode);
    setState(() => _error = null);
    final res = await _store.addByCode(code);
    if (!mounted || res == null) return;
    if (res.isLeft) return setState(() => _error = _explain(res.left));
    final l = context.l10n;
    Navigator.of(context)
        .pop(res.right.accepted ? l.friendsNowFriends : l.friendsRequestSent);
  }

  Future<void> _copy(String code) async {
    await Clipboard.setData(ClipboardData(text: code));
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
    final c = context.colors;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          PoraSpacing.xl,
          PoraSpacing.xl,
          PoraSpacing.xl,
          PoraSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Observer(
          builder: (context) {
            final mine = _store.overview?.code;
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.friendsAddTitle, style: PoraText.heading),
                const SizedBox(height: PoraSpacing.lg),
                TextField(
                  controller: _code,
                  autocorrect: false,
                  enableSuggestions: false,
                  onSubmitted: (_) => _submit(),
                  decoration: InputDecoration(
                    hintText: l.friendsCodePlaceholder,
                    errorText: _error?.line(l),
                    errorMaxLines: 4,
                  ),
                ),
                const SizedBox(height: PoraSpacing.md),
                PoraPrimaryButton(
                  label: l.friendsAdd,
                  isLoading: _store.busy.contains(FriendsStoreIds.addByCode),
                  onPressed: _submit,
                ),
                if (mine != null) ...[
                  const SizedBox(height: PoraSpacing.xxl),
                  Text(l.friendsMyCode, style: PoraText.heading),
                  const SizedBox(height: PoraSpacing.xs),
                  Text(
                    l.friendsMyCodeHint,
                    style: PoraText.subtitle.copyWith(color: c.textMuted),
                  ),
                  const SizedBox(height: PoraSpacing.md),
                  Material(
                    color: c.surfaceAlt,
                    borderRadius: PoraRadii.input,
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      onTap: () => _copy(mine),
                      title: Text(mine, style: PoraText.code),
                      trailing: Icon(
                        PhosphorIconsRegular.copy,
                        semanticLabel: l.householdCopyPill,
                      ),
                    ),
                  ),
                  const SizedBox(height: PoraSpacing.md),
                  PoraOutlineButton(
                    label: l.friendsShareCode,
                    onPressed: () => GetIt.I<SharingRepository>().shareText(
                      text: l.friendsShareText(mine),
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
