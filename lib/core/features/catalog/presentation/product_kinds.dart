import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/widgets.dart';
import 'package:get_it/get_it.dart';
import 'package:pora/core/features/catalog/domain/product_catalog.dart';
import 'package:pora/core/features/catalog/domain/product_icons.dart';

/// Виды товаров по названиям. Для незнакомых просит картинку у сервера
/// и перестраивается, когда она приходит.
class ProductKinds extends StatefulWidget {
  const ProductKinds({super.key, required this.names, required this.builder});

  final List<String> names;
  final Widget Function(BuildContext context, List<ProductKind> kinds) builder;

  @override
  State<ProductKinds> createState() => _ProductKindsState();
}

class _ProductKindsState extends State<ProductKinds> {
  final ProductIcons? _icons = GetIt.I.isRegistered<ProductIcons>()
      ? GetIt.I<ProductIcons>()
      : null;

  @override
  void initState() {
    super.initState();
    _icons?.addListener(_refresh);
    _request();
  }

  @override
  void didUpdateWidget(ProductKinds old) {
    super.didUpdateWidget(old);
    if (!listEquals(old.names, widget.names)) _request();
  }

  @override
  void dispose() {
    _icons?.removeListener(_refresh);
    super.dispose();
  }

  void _request() => widget.names.forEach(_icons?.request ?? (_) {});

  void _refresh() => setState(() {});

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, widget.names.map(ProductCatalog.match).toList());
}
