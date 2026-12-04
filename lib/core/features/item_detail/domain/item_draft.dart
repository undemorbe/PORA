import 'package:pora/core/features/add_item/domain/add_item_defaults.dart';
import 'package:pora/core/features/lists/domain/entity/products/product.dart';

/// Правка товара до нажатия «Сохранить».
class ItemDraft {
  ItemDraft(this.source)
    : quantity = source.quantity < 1 ? 1 : source.quantity,
      unit = source.unit,
      section = source.section,
      urgent = source.urgent,
      remindDays = (source.remindEveryDay ?? 0) > 0
          ? source.remindEveryDay
          : null;

  final ProductEntity source;
  int quantity;
  String unit;
  String section;
  bool urgent;

  /// `null` — напоминание выключено.
  int? remindDays;

  bool get isChanged {
    final s = ItemDraft(source);
    return quantity != s.quantity ||
        unit != s.unit ||
        section != s.section ||
        urgent != s.urgent ||
        remindDays != s.remindDays;
  }

  /// Граммы и миллилитры меняем сотнями, остальное — по одному.
  int get _step => unit == 'г' || unit == 'мл' ? 100 : 1;

  bool get canDecrement => quantity > _step;
  void increment() => quantity += _step;
  void decrement() {
    if (canDecrement) quantity -= _step;
  }

  void toggleRemind(bool on) =>
      remindDays = on ? AddItemDefaults.remindDaysMax : null;
}
