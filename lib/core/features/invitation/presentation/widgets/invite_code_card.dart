import 'package:material_ui/material_ui.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';
import 'package:pora/core/internal/theme/themes_colors/light_colors/app_colors.dart';
import 'package:pora/core/internal/widgets/pora_card.dart';
import 'package:pora/core/internal/widgets/pora_pill.dart';

/// Карточка кода приглашения с кнопкой «Копировать».
class InviteCodeCard extends StatelessWidget {
  const InviteCodeCard({
    super.key,
    required this.code,
    this.onCopy,
    this.controller,
  });

  final String code;
  final TextEditingController? controller;
  final VoidCallback? onCopy;

  @override
  Widget build(BuildContext context) {
    return PoraCard(
      padding: const EdgeInsets.fromLTRB(18, 16, PoraSpacing.lg, 16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.householdInviteCodeLabel,
                  style: PoraText.small,
                ),
                const SizedBox(height: PoraSpacing.xs),
                controller != null
                    ? TextField(
                        controller: controller,
                        style: PoraText.code,
                        autocorrect: false,
                        decoration: InputDecoration(
                          disabledBorder: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          border: InputBorder.none,
                          hintText: "gW3...",
                          contentPadding: .zero,
                        ),
                      )
                    : Text(code, style: PoraText.code),
              ],
            ),
          ),
          controller == null
              ? InkWell(
                  borderRadius: BorderRadius.circular(14),
                  enableFeedback: true,
                  splashColor: PoraColors.success,
                  onTap: onCopy,

                  child: PoraPill(label: context.l10n.householdCopyPill),
                )
              : const SizedBox.shrink(),
        ],
      ),
    );
  }
}
