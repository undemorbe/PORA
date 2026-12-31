import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/features/lists/domain/usecase/start_shopping_trip.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/widgets/pora_snackbar.dart';

/// Спрашивает семью, что взять. Без сети в очередь не ставится:
/// уведомление через пару часов только запутает.
class CallFamilyButton extends StatefulWidget {
  const CallFamilyButton({super.key, required this.listId});

  final String listId;

  @override
  State<CallFamilyButton> createState() => _CallFamilyButtonState();
}

class _CallFamilyButtonState extends State<CallFamilyButton> {
  bool _busy = false;

  Future<void> _call() async {
    setState(() => _busy = true);
    final result = await GetIt.I<StartShoppingTripUseCase>().call(
      lid: widget.listId,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    final l = context.l10n;
    if (result.isLeft && result.left is! RateLimitFailure) {
      PoraSnackbar.failure(
        context,
        result.left,
        title: l.callFamilyFailed,
        onRetry: _call,
      );
      return;
    }
    final (message, type) = switch (result) {
      _ when result.isLeft => (l.callFamilyRecent, PoraSnackType.info),
      _ when result.right > 0 => (l.callFamilySent, PoraSnackType.success),
      _ => (l.callFamilyNobody, PoraSnackType.info),
    };
    PoraSnackbar.show(context, message: message, type: type);
  }

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: _busy ? null : _call,
    style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
    icon: const Icon(PhosphorIconsRegular.users, size: 20),
    label: Text(context.l10n.callFamily),
  );
}
