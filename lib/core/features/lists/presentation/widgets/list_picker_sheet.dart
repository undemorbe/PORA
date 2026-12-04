import 'package:material_ui/material_ui.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:get_it/get_it.dart';
import 'package:pora/core/features/groups/presentation/store/groups_store.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';

/// Выбор списка: возвращает `list.id` или `null`, если закрыли.
Future<String?> showListPickerSheet(BuildContext context) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) =>
        ListPickerBody(onPick: (id) => Navigator.of(context).pop(id)),
  );
}

/// Список списков из общего [GroupsStore]; [before] — строки над ним.
class ListPickerBody extends StatelessWidget {
  const ListPickerBody({
    super.key,
    required this.onPick,
    this.before = const [],
  });

  final ValueChanged<String> onPick;
  final List<Widget> before;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final store = GetIt.I<GroupsStore>();
    return SafeArea(
      top: false,
      child: Observer(
        builder: (_) => ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(vertical: PoraSpacing.lg),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: PoraSpacing.lg),
              child: Text(l.listPickerTitle, style: PoraText.title),
            ),
            const SizedBox(height: PoraSpacing.sm),
            ...before,
            for (final g in store.groups)
              ListTile(
                title: Text(g.list.name, style: PoraText.bodyLarge),
                subtitle: g.isPersonal ? null : Text(l.sharedList),
                onTap: () => onPick(g.list.id),
              ),
            if (store.groups.isEmpty && before.isEmpty)
              Padding(
                padding: const EdgeInsets.all(PoraSpacing.lg),
                child: Text(
                  l.listPickerEmpty,
                  style: PoraText.body.copyWith(
                    color: context.colors.textMuted,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
