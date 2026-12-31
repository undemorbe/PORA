import 'package:material_ui/material_ui.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:get_it/get_it.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/network/connectivity/connectivity_store.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';
import 'package:pora/core/internal/widgets/soft_motion.dart';

/// Строка «нет сети» над содержимым. Онлайн места не занимает.
class OfflineNote extends StatelessWidget {
  const OfflineNote({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Observer(
      builder: (_) => SoftSize(
        child: GetIt.I<ConnectivityStore>().online
            ? const SizedBox(width: double.infinity)
            : Padding(
                padding: const EdgeInsets.only(bottom: PoraSpacing.md),
                child: Row(
                  children: [
                    Icon(
                      PhosphorIconsRegular.wifiSlash,
                      size: 18,
                      color: c.textMuted,
                    ),
                    const SizedBox(width: PoraSpacing.sm),
                    Expanded(
                      child: Text(
                        context.l10n.offlineReadBanner,
                        style: PoraText.caption.copyWith(color: c.textMuted),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
