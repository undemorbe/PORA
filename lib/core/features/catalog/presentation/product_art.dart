import 'package:material_ui/material_ui.dart';
import 'package:pora/core/features/catalog/domain/product_catalog.dart';

/// 3D-картинка продукта. [muted] — серая, для уже купленного.
class ProductArt extends StatelessWidget {
  const ProductArt(
    this.kind, {
    super.key,
    required this.size,
    this.muted = false,
  });

  final ProductKind kind;
  final double size;
  final bool muted;

  static const _greyscale = ColorFilter.matrix(<double>[
    0.21, 0.72, 0.07, 0, 0, //
    0.21, 0.72, 0.07, 0, 0, //
    0.21, 0.72, 0.07, 0, 0, //
    0, 0, 0, 0.75, 0, //
  ]);

  @override
  Widget build(BuildContext context) {
    final art = Image.asset(
      'assets/products3d/${kind.art}.webp',
      width: size,
      height: size,
      // На плитке картинка мала: полный размер в памяти не нужен.
      cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).ceil(),
      excludeFromSemantics: true,
      gaplessPlayback: true,
      filterQuality: FilterQuality.medium,
    );
    return muted ? ColorFiltered(colorFilter: _greyscale, child: art) : art;
  }
}

/// Фон плитки: в тёмной теме чуть глуше, чтобы экран не слепил.
/// Текст на нём всегда тёмный — [productTileInk].
Color productTint(BuildContext context, ProductKind kind) {
  final tint = Color(kind.tint);
  return Theme.of(context).brightness == Brightness.dark
      ? Color.lerp(tint, Colors.black, 0.14)!
      : tint;
}

const productTileInk = Color(0xFF191919);
