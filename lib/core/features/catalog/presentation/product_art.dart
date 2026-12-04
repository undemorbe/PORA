import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:pora/core/features/catalog/domain/product_catalog.dart';

/// Картинка продукта. [muted] — серая, для уже купленного.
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
    return SvgPicture.asset(
      'assets/products/${kind.art}.svg',
      width: size,
      height: size,
      excludeFromSemantics: true,
      colorFilter: muted ? _greyscale : null,
    );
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
