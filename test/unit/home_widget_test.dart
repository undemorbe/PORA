import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pora/core/features/groups/domain/entity/group.dart';
import 'package:pora/core/features/lists/data/models/lists/list_model.dart';
import 'package:pora/core/internal/notifications/important_reminder_service.dart';
import 'package:pora/core/internal/notifications/notification_service.dart';
import 'package:pora/core/internal/platform/home_widget_links.dart';
import 'package:pora/core/internal/platform/home_widget_service.dart';
import 'package:pora/core/internal/platform/pending_bought_queue.dart';

GroupEntity _group(String id, List<Map<String, dynamic>> items) => GroupEntity(
  list: ListModel.fromJson({
    'id': id,
    'name': 'List $id',
    'sections': [
      {'name': 'S', 'items': items},
    ],
  }),
);

Map<String, dynamic> _item(
  String name, {
  bool urgent = false,
  bool checked = false,
}) => {'id': name, 'name': name, 'urgent': urgent, 'checked': checked};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  /// Нативное хранилище home_widget (SharedPreferences / App Group).
  final storage = <String, Object?>{};
  final queue = PendingBoughtQueue.instance;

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

  group('HomeWidgetService', () {
    test('urgent items first, bought ones hidden, at most 4 lists', () {
      final json = jsonDecode(
        HomeWidgetService.encode(
          emptyLabel: 'empty',
          groups: [
            _group('a', [
              _item('Milk'),
              _item('Eggs', checked: true),
              _item('Bread', urgent: true),
            ]),
            for (final id in ['b', 'c', 'd', 'e']) _group(id, []),
          ],
        ),
      ) as Map<String, dynamic>;

      final lists = json['lists'] as List;
      expect(json['empty'], 'empty');
      expect(lists, hasLength(4));
      expect(lists.first, {
        'id': 'a',
        'name': 'List a',
        'left': 2,
        'products': [
          {'id': 'Bread', 'name': 'Bread'},
          {'id': 'Milk', 'name': 'Milk'},
        ],
      });
    });

    test('clear removes the lists from native storage', () async {
      final service = HomeWidgetService.instance;
      await service.update(groups: [_group('a', [])], emptyLabel: '');
      expect(storage[HomeWidgetService.storageKey], isNotNull);

      await service.clear();
      expect(storage[HomeWidgetService.storageKey], isNull);
    });
  });

  group('HomeWidgetLinks', () {
    const id = '6f9619ff-8b86-4011-b42d-00c04fc964ff';

    test('opens a list by uuid, with the iOS marker too', () {
      for (final query in ['list-id=$id', 'homeWidget&list-id=$id']) {
        expect(HomeWidgetLinks.parse(Uri.parse('pora://widget?$query')), {
          'screen': 'list',
          'list-id': id,
        });
      }
    });

    test('a non-uuid id never reaches the API path', () {
      expect(
        HomeWidgetLinks.parse(
          Uri.parse('pora://widget?list-id=..%2Fuser%2Fme'),
        ),
        {'screen': 'families'},
      );
    });

    test('ignores foreign links', () {
      expect(HomeWidgetLinks.parse(null), isNull);
      expect(HomeWidgetLinks.parse(Uri.parse('https://widget/')), isNull);
      expect(HomeWidgetLinks.parse(Uri.parse('pora://other')), isNull);
    });
  });

  group('PendingBoughtQueue', () {
    test('keeps only the items that must be retried', () async {
      await queue.add('1');
      await queue.add('2');
      await queue.add('1');

      final seen = <String>[];
      await queue.drain((id) async {
        seen.add(id);
        return id == '1';
      });

      expect(seen, ['1', '2']);
      expect(storage[PendingBoughtQueue.storageKey], '2');
    });

    test('an item added during drain is not lost', () async {
      await queue.add('1');
      await queue.drain((id) async {
        await queue.add('2');
        return true;
      });
      expect(storage[PendingBoughtQueue.storageKey], '2');
    });

    test('accepted ids are announced, the rejected ones are not', () async {
      final applied = <String>[];
      final sub = queue.applied.listen(applied.add);
      addTearDown(sub.cancel);
      await queue.add('1');
      await queue.add('2');

      await queue.drain((id) async => id == '1');
      await pumpEventQueue();

      expect(applied, ['1']);
    });

    test('a native signal during drain runs the queue once more', () async {
      final seen = <String>[];
      Future<bool> mark(String id) async {
        seen.add(id);
        if (id == '1') {
          await queue.add('2');
          await queue.drain(mark);
        }
        return true;
      }

      await queue.add('1');
      await queue.drain(mark);

      expect(seen, ['1', '2']);
      expect(storage[PendingBoughtQueue.storageKey], isNull);
    });

    test('native "changed" call starts the drain', () async {
      var drains = 0;
      queue.onNativeChange(() async => drains++);
      await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .handlePlatformMessage(
            'pora/pending_bought',
            const StandardMethodCodec().encodeMethodCall(
              const MethodCall('changed'),
            ),
            (_) {},
          );
      expect(drains, 1);
    });

    test('notification action in the background queues the item', () async {
      NotificationResponse response(String? actionId) => NotificationResponse(
        notificationResponseType:
            NotificationResponseType.selectedNotificationAction,
        actionId: actionId,
        payload: jsonEncode({'item-id': 'i-1'}),
      );

      await notificationActionBackground(response('other'));
      expect(storage[PendingBoughtQueue.storageKey], isNull);

      await notificationActionBackground(
        response(ImportantReminderService.actionMarkBought),
      );
      expect(storage[PendingBoughtQueue.storageKey], 'i-1');
    });
  });
}
