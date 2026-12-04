import 'package:pora/core/features/lists/domain/entity/products/product.dart';

/// Порядок товаров в режиме «В магазине»: отложенные уходят в конец.
/// Хранит только id, поэтому список может меняться под ним (семья добавила
/// товар, кто-то уже купил).
class ShopQueue {
  final List<String> _later = [];

  /// [toBuy] в порядке показа: первый — текущий, второй — следующий.
  List<ProductEntity> order(List<ProductEntity> toBuy) {
    final byId = {for (final p in toBuy) p.id: p};
    return [
      for (final p in toBuy)
        if (!_later.contains(p.id)) p,
      for (final id in _later) ?byId[id],
    ];
  }

  void postpone(String id) => _later
    ..remove(id)
    ..add(id);
}
