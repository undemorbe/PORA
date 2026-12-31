import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/errors/failure_text.dart';
import 'package:pora/core/internal/widgets/pora_error.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/features/catalog/presentation/product_art.dart';
import 'package:pora/core/features/catalog/presentation/product_kinds.dart';
import 'package:pora/core/features/insights/domain/entity/popular_product.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';
import 'package:pora/core/internal/widgets/pora_motion.dart';
import 'package:pora/core/internal/widgets/soft_motion.dart';

/// «Скоро закончится»: картинка, когда брали, кнопка «В список».
class SoonProducts extends StatelessWidget {
  const SoonProducts({
    super.key,
    required this.products,
    required this.isLoading,
    required this.failure,
    this.onRetry,
    required this.onDismiss,
    required this.onAdd,
  });

  final List<PopularProductEntity> products;
  final bool isLoading;
  final Failure? failure;
  final VoidCallback? onRetry;
  final ValueChanged<String> onDismiss;
  final ValueChanged<PopularProductEntity> onAdd;

  @override
  Widget build(BuildContext context) => SoftSize(
    child: SizedBox(width: double.infinity, child: _content(context)),
  );

  Widget _content(BuildContext context) {
    if (isLoading && products.isEmpty) {
      return const PoraLoader(size: 88);
    }
    final failure = this.failure;
    if (products.isEmpty && failure != null) {
      return PoraErrorCard(
        FailureText.of(
          context.l10n,
          failure,
          title: context.l10n.errorDuringLoading,
        ),
        onRetry: onRetry,
      );
    }
    if (products.isEmpty) {
      return Text(
        context.l10n.predictionsNothingSoon,
        style: PoraText.body.copyWith(color: context.colors.textMuted),
      );
    }
    return Column(
      children: [
        for (final p in products)
          _SoonRow(
            key: ValueKey(p.name),
            product: p,
            onAdd: () => onAdd(p),
            onDismiss: () => onDismiss(p.name),
          ),
      ],
    );
  }

  /// Дней с последней покупки. `currentDay` с сервера — доля прошедшего
  /// цикла (часы с покупки / длина цикла / 24), поэтому дни = доля × цикл.
  /// `null`, если данных о цикле нет.
  @visibleForTesting
  static int? daysSinceBought(PopularProductEntity product) {
    if (product.howOftenEnds <= 0 || product.currentDay < 0) return null;
    return (product.currentDay * product.howOftenEnds).floor();
  }
}

class _SoonRow extends StatelessWidget {
  const _SoonRow({
    super.key,
    required this.product,
    required this.onAdd,
    required this.onDismiss,
  });

  final PopularProductEntity product;
  final VoidCallback onAdd;
  final VoidCallback onDismiss;

  String _meta(BuildContext context) {
    final l = context.l10n;
    return switch (SoonProducts.daysSinceBought(product)) {
      null => l.predictionBoughtRegularly,
      0 => l.predictionBoughtToday,
      1 => l.predictionBoughtYesterday,
      final days => l.predictionBoughtDaysAgo(days),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(bottom: PoraSpacing.md),
      child: Row(
        children: [
          ProductKinds(
            names: [product.name],
            builder: (context, kinds) => Container(
              width: 64,
              height: 64,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: productTint(context, kinds.single),
                borderRadius: PoraRadii.card,
              ),
              child: ProductArt(kinds.single, size: 48),
            ),
          ),
          const SizedBox(width: PoraSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name, style: PoraText.bodyLarge),
                Text(
                  _meta(context),
                  style: PoraText.small.copyWith(
                    color: context.colors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onDismiss,
            tooltip: l.predictionsDismiss,
            icon: Icon(
              PhosphorIconsRegular.x,
              size: 20,
              color: context.colors.textMuted,
            ),
          ),
          IconButton.filled(
            onPressed: onAdd,
            tooltip: l.predictionsAddToList,
            style: IconButton.styleFrom(
              foregroundColor: context.colors.onPrimary,
            ),
            icon: const Icon(PhosphorIconsBold.plus, size: 20),
          ),
        ],
      ),
    );
  }
}
