import 'package:material_ui/material_ui.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:get_it/get_it.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/features/notifications/presentation/store/notifications_store.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/theme/context_colors.dart';

/// Колокольчик со счётчиком непрочитанных.
class NotifBell extends StatelessWidget {
  const NotifBell({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final store = GetIt.I<NotificationsStore>();
    final c = context.colors;
    return Observer(
      builder: (_) {
        final count = store.unreadCount;
        return IconButton(
          onPressed: onTap,
          tooltip: context.l10n.notificationsTitle,
          icon: Badge(
            isLabelVisible: count > 0,
            backgroundColor: c.primary,
            textColor: c.onPrimary,
            label: Text(count > 9 ? '9+' : '$count'),
            child: const Icon(PhosphorIconsRegular.bell, size: 26),
          ),
        );
      },
    );
  }
}
