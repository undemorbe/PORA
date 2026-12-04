import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get_it/get_it.dart';
import 'package:pora/core/features/auth_and_validation/presentation/widgets/auth_layout.dart';
import 'package:pora/core/features/groups/presentation/store/groups_store.dart';
import 'package:pora/core/features/invitation/domain/invite_code.dart';
import 'package:pora/core/features/invitation/presentation/store/invitations_store.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';
import 'package:pora/core/internal/widgets/pora_buttons.dart';
import 'package:pora/core/internal/widgets/pora_snackbar.dart';

/// Вход в чужой список по коду. Из ссылки код приходит уже вписанным.
@RoutePage()
class InvitationConnectPage extends StatefulWidget {
  const InvitationConnectPage({
    super.key,
    @PathParam('link_code') required this.linkCode,
  });

  final String linkCode;

  @override
  State<InvitationConnectPage> createState() => _InvitationConnectPageState();
}

class _InvitationConnectPageState extends State<InvitationConnectPage> {
  final _store = InvitationsStore();
  late final _code = TextEditingController(text: widget.linkCode);
  bool _busy = false;
  bool _failed = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _join() async {
    if (_busy || _code.text.trim().isEmpty) return;
    final code = parseInviteCode(_code.text);
    if (code == null) {
      setState(() => _failed = true);
      return;
    }
    setState(() {
      _busy = true;
      _failed = false;
    });
    await _store.connectToFamily(code: code);
    if (!mounted) return;
    if (_store.isSuccess != true) {
      setState(() {
        _busy = false;
        _failed = true;
      });
      return;
    }
    unawaited(GetIt.I<GroupsStore>().load());
    PoraSnackbar.show(
      context,
      message: context.l10n.connectionSuccess,
      type: PoraSnackType.success,
    );
    await context.router.maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AuthLayout(
      title: l.joinListTitle,
      subtitle: l.joinListHint,
      action: PoraPrimaryButton(
        isLoading: _busy,
        label: l.familiesConnect,
        onPressed: _join,
      ),
      children: [
        TextField(
          controller: _code,
          autofocus: widget.linkCode.isEmpty,
          autocorrect: false,
          enableSuggestions: false,
          maxLength: 200,
          style: PoraText.code,
          onSubmitted: (_) => _join(),
          decoration: InputDecoration(
            hintText: l.householdInviteCodeLabel,
            counterText: '',
            errorText: _failed ? l.joinListFailed : null,
            errorMaxLines: 3,
          ),
        ),
      ],
    );
  }
}
