import 'package:pora/core/features/lists/domain/entity/products/product.dart';

/// Товары, которые семья добавила, пока открыт режим «В магазине».
class AddedItems {
  AddedItems(Iterable<ProductEntity> known)
    : _known = {for (final p in known) p.id};

  final Set<String> _known;
  final _fresh = <String>{};

  List<String> names = const [];

  /// [items] — весь список вместе с купленным: иначе «Вернуть» выглядело бы
  /// как новый товар.
  void update(Iterable<ProductEntity> items) {
    for (final p in items) {
      if (_known.add(p.id)) _fresh.add(p.id);
    }
    names = [
      for (final p in items)
        if (_fresh.contains(p.id) && !p.checked) p.name,
    ];
  }

  void clear() {
    _fresh.clear();
    names = const [];
  }
}
