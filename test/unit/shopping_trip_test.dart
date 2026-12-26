import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pora/core/features/catalog/domain/product_catalog.dart';
import 'package:pora/core/features/lists/domain/shopping_trip.dart';
import 'package:pora/core/internal/notifications/notification_service.dart';
import 'package:pora/core/internal/notifications/shopping_trip_service.dart';
import 'package:pora/core/internal/notifications/trip_notification.dart';
import 'package:pora/core/internal/platform/pending_bought_queue.dart';

const _labels = TripLabels(
  take: 'Take',
  next: 'Next',
  done: 'Done',
  channel: 'Trip',
);

ShoppingTrip _trip(
  List<String> names, {
  int total = 5,
  int? left,
  String listId = 'l',
}) => ShoppingTrip(
  listId: listId,
  listName: 'List',
  total: total,
  left: left ?? names.length,
  items: [
    // Не длиннее uuid, как у настоящих товаров.
    for (final n in names)
      TripItem(
        id: 'id-$n'.padRight(36).substring(0, 36).trim(),
        name: n,
        amount: '2 l',
      ),
  ],
  labels: _labels,
);

class _FakeSurface implements TripSurface {
  final log = <String>[];
  Object? error;
  Completer<void>? gate;

  @override
  Future<void> show(ShoppingTrip trip, {required bool start}) async {
    await gate?.future;
    if (error case final e?) throw e;
    log.add('${start ? 'start' : 'update'} ${trip.current!.name}');
  }

  @override
  Future<void> end() async => log.add('end');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ShoppingTrip', () {
    test('taking the current item moves to the next one', () {
      final trip = _trip(['a', 'b'], total: 5).takeCurrent();
      expect(trip.current!.name, 'b');
      expect(trip.next, isNull);
      expect((trip.left, trip.done), (1, 4));

      final done = trip.takeCurrent();
      expect((done.current, done.left), (null, 0));
      expect(done.takeCurrent().left, 0);
    });

    test('survives a JSON round trip', () {
      final trip = _trip(['a', 'b']);
      final json = jsonDecode(jsonEncode(trip.toJson()));
      expect(
        ShoppingTrip.fromJson(json as Map<String, dynamic>).toJson(),
        trip.toJson(),
      );
    });

    test('capped trip fits ActivityKit and keeps the real count', () {
      final trip = _trip([for (var i = 0; i < 60; i++) '$i${'я' * 200}']);
      final capped = trip.capped(maxItems: 12, maxChars: 40);
      expect(capped.items, hasLength(12));
      expect(capped.left, 60);
      expect(capped.items.first.name.runes.length, 40);
      expect(capped.items.first.name, endsWith('…'));
      // Запас — под прошлый товар, его дописывает натив.
      expect(utf8.encode(jsonEncode(capped.toJson())).length, lessThan(3840));
    });

    test('items carry the picture and tint of their product tile', () {
      final kind = ProductCatalog.match('Молоко');
      expect(const TripItem(id: '1', name: 'Молоко').toJson()['face'], {
        'art': kind.art,
        'tint': kind.tint,
      });
    });

    test('every product picture is bundled with the Live Activity', () {
      const dir = 'ios/PoraLiveActivityWidget/ProductArt.xcassets';
      for (final kind in [...ProductCatalog.kinds, ProductCatalog.fallback]) {
        final name = 'product_${kind.art}';
        expect(
          File('$dir/$name.imageset/$name.png').existsSync(),
          isTrue,
          reason: 'add a 180 px PNG of assets/products3d/${kind.art}.webp',
        );
      }
    });
  });

  group('ShoppingTripService', () {
    late _FakeSurface surface;
    late ShoppingTripService service;
    setUp(() {
      surface = _FakeSurface();
      service = ShoppingTripService(surface: surface);
    });

    test('starts once, then only updates; an empty trip ends', () async {
      await service.show(_trip(['a', 'b']));
      await service.show(_trip(['b']));
      expect(service.activeListId, 'l');
      await service.show(_trip([]));
      expect(service.activeListId, isNull);
      await service.show(_trip(['c']));
      expect(surface.log, ['start a', 'update b', 'end', 'start c']);
    });

    test('another list starts a new trip', () async {
      await service.show(_trip(['a']));
      await service.show(_trip(['b'], listId: 'l2'));
      expect(surface.log, ['start a', 'start b']);
    });

    test('a late update never revives a finished trip', () async {
      surface.gate = Completer();
      final show = service.show(_trip(['a']));
      final end = service.end();
      surface.gate!.complete();
      await Future.wait([show, end]);
      expect(surface.log, ['start a', 'end']);
    });

    test('stale cleanup leaves the current trip alone', () async {
      await service.endStale();
      expect(surface.log, ['end']);
      await service.show(_trip(['a']));
      await service.endStale();
      expect(surface.log, ['end', 'start a']);
    });

    test('a failing surface does not block the next call', () async {
      surface.error = StateError('no activity');
      await service.show(_trip(['a']));
      await service.end();
      expect(surface.log, ['end']);
    });
  });

  group('TripNotification', () {
    final payload = {
      'type': 'trip',
      'trip': _trip(['a', 'b']).toJson(),
    };
    final storage = <String, Object?>{};

    setUp(() {
      storage.clear();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(const MethodChannel('home_widget'), (
            call,
          ) async {
            final args = call.arguments;
            switch (call.method) {
              case 'saveWidgetData':
                storage[args['id'] as String] = args['data'];
                return true;
              case 'getWidgetData':
                return storage[args['id'] as String];
              default:
                return true;
            }
          });
    });

    test('a tap opens the list, other payloads are not ours', () {
      expect(TripNotification.linkFrom(payload), {
        'screen': 'list',
        'list-id': 'l',
      });
      expect(TripNotification.linkFrom({'screen': 'list'}), isNull);
    });

    test('a dismissal is never treated as a tap', () {
      final trip = TripNotification(FlutterLocalNotificationsPlugin());
      const dismissed = NotificationResponseType.notificationDismissed;
      expect(trip.handleDismiss(dismissed, payload), isTrue);
      expect(trip.handleDismiss(dismissed, const {}), isTrue);
      expect(
        trip.handleDismiss(
          NotificationResponseType.selectedNotification,
          payload,
        ),
        isFalse,
      );
    });

    test('asks for a Live Update with a short chip', () {
      final d = TripNotification.details(_trip(['a', 'b'], total: 12, left: 2));
      expect(d.requestPromotedOngoing, isTrue);
      expect(d.ongoing, isTrue);
      expect(d.shortCriticalText, '10/12');
      expect(d.actions!.single.id, TripNotification.actionTake);
    });

    test('"taken" in the background queues the current item', () async {
      await notificationActionBackground(
        NotificationResponse(
          notificationResponseType:
              NotificationResponseType.selectedNotificationAction,
          actionId: TripNotification.actionTake,
          payload: jsonEncode(payload),
        ),
      );
      expect(storage[PendingBoughtQueue.storageKey], 'id-a');
    });
  });
}
