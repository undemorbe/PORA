import 'dart:convert';
import 'dart:ui' show Color;

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:pora/core/features/lists/domain/shopping_trip.dart';
import 'package:pora/core/internal/notifications/shopping_trip_service.dart';
import 'package:pora/core/internal/platform/pending_bought_queue.dart';

/// Поход в магазин на Android: постоянное уведомление с прогрессом. На
/// Android 16+ система показывает его как Live Update (чип в строке статуса).
class TripNotification implements TripSurface {
  TripNotification(this._local);

  static final TripNotification instance = TripNotification(
    FlutterLocalNotificationsPlugin(),
  );

  /// actionId кнопки «Взято».
  static const actionTake = 'TRIP_TAKE';

  static const notificationId = 0x7219;
  static const _channelId = 'shopping_trip';
  static const _payloadType = 'trip';
  static const _accent = Color(0xFFC2553B);

  /// Больше — деления на полосе сливаются.
  static const _maxSegments = 12;

  final FlutterLocalNotificationsPlugin _local;

  /// Смахнули — до следующего похода не показываем.
  bool _dismissed = false;

  @override
  Future<void> show(ShoppingTrip trip, {required bool start}) async {
    if (start) _dismissed = false;
    if (!_dismissed) await _post(trip);
  }

  @override
  Future<void> end() => _local.cancel(id: notificationId);

  /// Отклик уведомления в работающем приложении. `true` — он от похода; тап
  /// по самому уведомлению разбирает [linkFrom].
  bool handleDismiss(
    NotificationResponseType type,
    Map<String, dynamic> payload,
  ) {
    if (type != NotificationResponseType.notificationDismissed) return false;
    if (payload['type'] == _payloadType) _dismissed = true;
    return true;
  }

  /// Тап по уведомлению → список похода.
  static Map<String, dynamic>? linkFrom(Map<String, dynamic> payload) {
    if (payload['type'] != _payloadType) return null;
    return {'screen': 'list', 'list-id': _trip(payload).listId};
  }

  /// «Взято» в уведомлении. Работает и в фоновом изоляте: товар уходит в
  /// очередь, уведомление переходит к следующему без приложения.
  Future<void> take(Map<String, dynamic> payload) async {
    final trip = _trip(payload);
    final current = trip.current;
    if (current == null) return;
    await PendingBoughtQueue.instance.add(current.id);
    final rest = trip.takeCurrent();
    await (rest.items.isEmpty ? end() : _post(rest));
  }

  static ShoppingTrip _trip(Map<String, dynamic> payload) =>
      ShoppingTrip.fromJson(payload['trip'] as Map<String, dynamic>);

  Future<void> _post(ShoppingTrip trip) {
    final current = trip.current!;
    final next = trip.next;
    return _local.show(
      id: notificationId,
      title: [
        current.name,
        if (current.amount.isNotEmpty) current.amount,
      ].join(' · '),
      body: next == null ? trip.listName : '${trip.labels.next}: ${next.name}',
      notificationDetails: NotificationDetails(android: details(trip)),
      payload: jsonEncode({'type': _payloadType, 'trip': trip.toJson()}),
    );
  }

  static AndroidNotificationDetails details(ShoppingTrip trip) =>
      AndroidNotificationDetails(
        _channelId,
        trip.labels.channel,
        icon: 'ic_shortcut_shop',
        color: _accent,
        // Тихо: обновляется на каждом товаре.
        importance: Importance.low,
        priority: Priority.low,
        onlyAlertOnce: true,
        ongoing: true,
        autoCancel: false,
        showWhen: false,
        subText: trip.listName,
        category: AndroidNotificationCategory.progress,
        requestPromotedOngoing: true,
        // Чип показывает целиком только до 7 знаков.
        shortCriticalText: '${trip.done}/${trip.total}',
        showProgress: true,
        maxProgress: trip.total,
        progress: trip.done,
        styleInformation: ProgressStyleInformation([
          if (trip.total <= _maxSegments)
            for (var i = 0; i < trip.total; i++)
              const ProgressStyleSegment(1, color: _accent)
          else
            ProgressStyleSegment(trip.total, color: _accent),
        ], progress: trip.done),
        // Поход, про который забыли, не висит вечно.
        timeoutAfter: const Duration(hours: 4).inMilliseconds,
        dismissIsolate: NotificationDismissedIsolate.main,
        actions: [
          AndroidNotificationAction(
            actionTake,
            trip.labels.take,
            showsUserInterface: false,
            cancelNotification: false,
          ),
        ],
      );
}
