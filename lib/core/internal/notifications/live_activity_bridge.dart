import 'dart:io';

import 'package:flutter/services.dart';
import 'package:pora/core/features/catalog/domain/product_catalog.dart';
import 'package:pora/core/features/lists/domain/shopping_trip.dart';
import 'package:pora/core/internal/logging/logger.dart';
import 'package:pora/core/internal/notifications/shopping_trip_service.dart';

/// Мост к нативному iOS LiveActivity (ActivityKit) через MethodChannel.
class LiveActivityBridge {
  const LiveActivityBridge._();

  static const MethodChannel _channel = MethodChannel('pora/live_activity');

  static bool get _supported => Platform.isIOS;

  /// Запускает (или обновляет, если уже идёт для itemId) Live Activity с уже
  /// локализованными title/subtitle и картинкой [product]. Возвращает `true`, если натив принял.
  static Future<bool> start({
    required String itemId,
    required String title,
    required ProductKind product,
    String subtitle = '',
    String actionLabel = '',
  }) async {
    if (!_supported) return false;
    try {
      final ok = await _channel.invokeMethod<bool>('start', {
        'itemId': itemId,
        'title': title,
        'subtitle': subtitle,
        'actionLabel': actionLabel,
        'art': product.art,
        'tint': product.tint,
      });
      return ok ?? false;
    } on MissingPluginException {
      // Нативный target ещё не добавлен — тихо падаем на notification-fallback.
      return false;
    } on PlatformException catch (e) {
      Logger.talker.warning('LiveActivity start failed: ${e.message}');
      return false;
    }
  }

  /// Завершает Live Activity для [itemId] (товар куплен / отменён).
  static Future<void> end(String itemId) async {
    await _invoke('end', {'itemId': itemId});
  }

  /// Показывает поход в магазин. Без [start] только обновляет идущий.
  static Future<void> showTrip(ShoppingTrip trip, {required bool start}) =>
      _invoke('showTrip', {...trip.toJson(), 'start': start});

  static Future<void> endTrip() => _invoke('endTrip');

  static Future<void> _invoke(String method, [Object? arguments]) async {
    if (!_supported) return;
    try {
      await _channel.invokeMethod<void>(method, arguments);
    } on MissingPluginException {
      // no-op
    } on PlatformException catch (e) {
      Logger.talker.warning('LiveActivity $method failed: ${e.message}');
    }
  }
}

/// Поход в магазин как Live Activity: экран блокировки и Dynamic Island.
class LiveActivityTripSurface implements TripSurface {
  const LiveActivityTripSurface();

  @override
  Future<void> show(ShoppingTrip trip, {required bool start}) =>
      LiveActivityBridge.showTrip(
        trip.capped(maxItems: 12, maxChars: 40),
        start: start,
      );

  @override
  Future<void> end() => LiveActivityBridge.endTrip();
}
