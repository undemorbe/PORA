import 'package:pora/core/features/add_item/domain/add_item_defaults.dart';
import 'package:pora/core/features/catalog/domain/product_catalog.dart';
import 'package:pora/core/features/item_detail/domain/usecase/add_item.dart';
import 'package:pora/core/features/item_detail/domain/usecase/delete_item.dart';
import 'package:pora/core/features/item_detail/domain/usecase/get_item.dart';
import 'package:pora/core/features/item_detail/domain/usecase/mark_item_bought.dart';
import 'package:pora/core/features/item_detail/domain/usecase/update_item.dart';
import 'package:pora/core/features/lists/domain/entity/products/product.dart';
import 'package:pora/core/features/lists/domain/usecase/create_list.dart';
import 'package:pora/core/features/predictions_ai/domain/lists/list_action.dart';

/// Выполняет подтверждённые пользователем изменения списков.
class ApplyListActionsUseCase {
  const ApplyListActionsUseCase({
    required this.createList,
    required this.addItem,
    required this.getItem,
    required this.updateItem,
    required this.markBought,
    required this.deleteItem,
  });

  final CreateListUseCase createList;
  final AddItemUseCase addItem;
  final GetItemUseCase getItem;
  final UpdateItemUseCase updateItem;
  final MarkItemBoughtUseCase markBought;
  final DeleteItemUseCase deleteItem;

  /// Возвращает то, что не получилось: повтор не задублирует выполненное.
  Future<List<ListAction>> call(List<ListAction> actions) async => [
    for (final action in actions) ...await _apply(action),
  ];

  Future<List<ListAction>> _apply(ListAction action) async {
    final bool ok;
    switch (action) {
      case CreateListAction(listName: final name, :final products):
        final res = await createList(name: name);
        if (res.isLeft) return [action];
        return call([
          for (final product in products)
            AddProductAction(
              listId: res.right,
              listName: name,
              product: product,
            ),
        ]);
      case AddProductAction(:final listId, :final product):
        ok = (await addItem(
          listId: listId,
          name: product.name,
          section: ProductCatalog.match(product.name).section,
          quantity: product.quantity,
          unit: product.unit,
          priority: AddItemDefaults.priorityLow,
          urgent: false,
          remindEveryDays: null,
        )).isRight;
      case UpdateProductAction(:final item, :final changed):
        ok = await _update(item, changed);
      case MarkBoughtAction(:final item, :final bought):
        ok = (await markBought(
          itemId: item.id,
          checked: bought,
          name: item.name,
        )).isRight;
      case DeleteProductAction(:final item):
        ok = (await deleteItem(itemId: item.id)).isRight;
    }
    return ok ? const [] : [action];
  }

  /// PUT перезаписывает товар целиком: всё, что AI не менял, берём свежим.
  Future<bool> _update(ProductEntity old, NewProduct changed) async {
    final res = await getItem(itemId: old.id);
    if (res.isLeft) return false;
    final item = res.right;
    final updated = await updateItem(
      itemId: old.id,
      name: changed.name == old.name ? item.name : changed.name,
      section: item.section,
      quantity: changed.quantity == old.quantity
          ? item.quantity
          : changed.quantity,
      unit: changed.unit == old.unit ? item.unit : changed.unit,
      priority: item.priority,
      urgent: item.urgent,
      checked: item.checked,
      remindEveryDays: item.remindEveryDay,
    );
    return updated.isRight;
  }
}
