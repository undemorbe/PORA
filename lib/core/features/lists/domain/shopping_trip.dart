import 'package:pora/core/features/catalog/domain/product_catalog.dart';

/// Товар похода: только то, что нужно показать вне приложения.
class TripItem {
  const TripItem({required this.id, required this.name, this.amount = ''});

  factory TripItem.fromJson(Map<String, dynamic> json) => TripItem(
    id: json['id'] as String,
    name: json['name'] as String,
    amount: json['amount'] as String? ?? '',
  );

  final String id;
  final String name;

  /// «2 л»; пусто для одной штуки.
  final String amount;

  Map<String, dynamic> toJson() {
    final kind = ProductCatalog.match(name);
    return {
      'id': id,
      'name': name,
      'amount': amount,
      'face': {'art': kind.art, 'tint': kind.tint},
    };
  }
}

/// Подписи похода, уже переведённые: в нативном коде и фоновом изоляте
/// локализации приложения нет.
class TripLabels {
  const TripLabels({
    required this.take,
    required this.next,
    required this.done,
    required this.channel,
  });

  factory TripLabels.fromJson(Map<String, dynamic> json) => TripLabels(
    take: json['take'] as String,
    next: json['next'] as String,
    // Уведомление могло остаться от прошлой версии приложения.
    done: json['done'] as String? ?? '',
    channel: json['channel'] as String,
  );

  /// Кнопка «Взято».
  final String take;

  /// «Дальше» — перед названием следующего товара.
  final String next;

  /// «Всё куплено» — последний кадр Live Activity.
  final String done;

  /// Название канала уведомлений Android.
  final String channel;

  Map<String, dynamic> toJson() => {
    'take': take,
    'next': next,
    'done': done,
    'channel': channel,
  };
}

/// Поход в магазин по одному списку — то, что видно вне приложения: iOS Live
/// Activity (экран блокировки, Dynamic Island) и Android Live Update.
///
/// Формат JSON общий с `ShoppingTripAttributes.swift`.
class ShoppingTrip {
  const ShoppingTrip({
    required this.listId,
    required this.listName,
    required this.total,
    required this.left,
    required this.items,
    required this.labels,
  });

  factory ShoppingTrip.fromJson(Map<String, dynamic> json) => ShoppingTrip(
    listId: json['listId'] as String,
    listName: json['listName'] as String,
    total: json['total'] as int,
    left: json['left'] as int,
    items: [
      for (final i in json['items'] as List)
        TripItem.fromJson(i as Map<String, dynamic>),
    ],
    labels: TripLabels.fromJson(json['labels'] as Map<String, dynamic>),
  );

  final String listId;
  final String listName;

  /// Сколько товаров было в походе всего.
  final int total;

  /// Сколько ещё взять. Может быть больше `items.length` — см. [capped].
  final int left;

  /// Оставшиеся товары в порядке показа, первый — текущий.
  final List<TripItem> items;
  final TripLabels labels;

  int get done => total - left;

  TripItem? get current => items.firstOrNull;
  TripItem? get next => items.length > 1 ? items[1] : null;

  /// Поход после «Взято» на текущем товаре.
  ShoppingTrip takeCurrent() =>
      items.isEmpty ? this : _copyWith(left: left - 1, items: items.sublist(1));

  /// ActivityKit принимает не больше 4 КБ: отдаём начало очереди и короткие
  /// названия, остальное дошлёт приложение.
  ShoppingTrip capped({required int maxItems, required int maxChars}) {
    String cut(String s) => s.runes.length <= maxChars
        ? s
        : '${String.fromCharCodes(s.runes.take(maxChars - 1))}…';
    return _copyWith(
      listName: cut(listName),
      items: [
        for (final i in items.take(maxItems))
          TripItem(id: i.id, name: cut(i.name), amount: cut(i.amount)),
      ],
    );
  }

  ShoppingTrip _copyWith({
    String? listName,
    int? left,
    List<TripItem>? items,
  }) => ShoppingTrip(
    listId: listId,
    listName: listName ?? this.listName,
    total: total,
    left: left ?? this.left,
    items: items ?? this.items,
    labels: labels,
  );

  Map<String, dynamic> toJson() => {
    'listId': listId,
    'listName': listName,
    'total': total,
    'left': left,
    'items': [for (final i in items) i.toJson()],
    'labels': labels.toJson(),
  };
}
