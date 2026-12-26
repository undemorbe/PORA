import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:pora/core/features/lists/domain/shopping_trip.dart';
import 'package:pora/core/internal/logging/logger.dart';
import 'package:pora/core/internal/notifications/live_activity_bridge.dart';
import 'package:pora/core/internal/notifications/trip_notification.dart';

/// Где система показывает поход вне приложения.
abstract interface class TripSurface {
  /// [start] — начало похода; иначе только обновить уже показанное: то, что
  /// пользователь смахнул, заново не поднимаем.
  Future<void> show(ShoppingTrip trip, {required bool start});

  Future<void> end();
}

/// Поход в магазин на экране блокировки: идёт, пока открыт режим «В магазине».
class ShoppingTripService {
  ShoppingTripService({TripSurface? surface})
    : _surface = surface ?? _platformSurface();

  static final ShoppingTripService instance = ShoppingTripService();

  final TripSurface? _surface;
  Future<void> _queue = Future.value();
  String? _activeListId;

  /// Список, по которому сейчас идёт поход.
  String? get activeListId => _activeListId;

  static TripSurface? _platformSurface() => switch (defaultTargetPlatform) {
    _ when kIsWeb => null,
    TargetPlatform.iOS => const LiveActivityTripSurface(),
    TargetPlatform.android => TripNotification.instance,
    _ => null,
  };

  /// Начинает поход или обновляет идущий. Пустой поход завершается.
  Future<void> show(ShoppingTrip trip) {
    if (trip.items.isEmpty) return end();
    final start = _activeListId != trip.listId;
    _activeListId = trip.listId;
    return _enqueue((surface) => surface.show(trip, start: start));
  }

  Future<void> end() {
    _activeListId = null;
    return _enqueue((surface) => surface.end());
  }

  /// Поход, переживший прошлый запуск: экрана «В магазине» под ним уже нет.
  Future<void> endStale() => _activeListId == null ? end() : Future.value();

  /// Строго по очереди: запоздавшее обновление не поднимет законченный поход.
  Future<void> _enqueue(Future<void> Function(TripSurface surface) action) {
    final surface = _surface;
    if (surface == null) return Future.value();
    return _queue = _queue.then((_) async {
      try {
        await action(surface);
      } catch (e, s) {
        Logger.talker.warning('Shopping trip surface failed', e, s);
      }
    });
  }
}
