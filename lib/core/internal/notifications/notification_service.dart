import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:pora/core/features/notifications/domain/entity/notification_entity.dart';
import 'package:pora/core/internal/di/export.dart' show ILocalDB;
import 'package:pora/core/internal/local_storage/abstract_local_db.dart'
    show ILocalDB;
import 'package:pora/core/internal/logging/logger.dart';
import 'package:pora/core/internal/notifications/deep_link_handler.dart';
import 'package:pora/core/internal/notifications/device_token_sync.dart';
import 'package:pora/core/internal/notifications/important_reminder_service.dart';
import 'package:pora/core/internal/notifications/trip_notification.dart';
import 'package:pora/core/internal/platform/pending_bought_queue.dart';

/// Имя Hive-бокса для истории уведомлений.
/// Хранится под собственным ключом (не через [ILocalDB]), т.к. background
/// isolate из FCM handler не имеет доступа к DI-контейнеру.
const String kNotificationsBoxName = 'notifications';

/// Android channel для локальных уведомлений в foreground.
const AndroidNotificationChannel _kAndroidChannel = AndroidNotificationChannel(
  'main_channel',
  'Main',
  description: 'Основной канал уведомлений',
  importance: Importance.high,
);

/// Top-level handler для FCM в background/terminated.
/// Должен быть top-level или static + помечен `@pragma('vm:entry-point')`.
@pragma('vm:entry-point')
Future<void> firebaseBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  await Hive.initFlutter();
  final box = await Hive.openBox<String>(kNotificationsBoxName);
  final entity = _messageToEntity(message, unread: true);
  await box.put(entity.id, jsonEncode(entity.toJson()));
}

/// Кнопка «Куплено», нажатая без открытия приложения: фоновый изолят, DI нет.
@pragma('vm:entry-point')
Future<void> notificationActionBackground(NotificationResponse response) async {
  final action = response.actionId;
  if (action != ImportantReminderService.actionMarkBought &&
      action != TripNotification.actionTake) {
    return;
  }
  try {
    final data = jsonDecode(response.payload ?? '') as Map<String, dynamic>;
    if (action == TripNotification.actionTake) {
      return await TripNotification.instance.take(data);
    }
    final itemId = data['item-id']?.toString() ?? '';
    if (itemId.isNotEmpty) await PendingBoughtQueue.instance.add(itemId);
  } catch (e, s) {
    Logger.talker.warning('Background notification action failed', e, s);
  }
}

NotificationEntity _messageToEntity(
  RemoteMessage message, {
  required bool unread,
}) {
  final id =
      message.messageId ?? DateTime.now().microsecondsSinceEpoch.toString();
  return NotificationEntity(
    id: id,
    title: message.notification?.title,
    body: message.notification?.body,
    data: Map<String, dynamic>.from(message.data),
    receivedAt: message.sentTime ?? DateTime.now(),
    unread: unread,
  );
}

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  /// Ленивое — обращение к `FirebaseMessaging.instance` до
  /// `Firebase.initializeApp()` бросает `[core/no-app]`. Инициализируется
  /// в [init] после того как Firebase готов.
  late final FirebaseMessaging _fcm;
  final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();
  late final ImportantReminderService _importantReminder =
      ImportantReminderService(_local);
  final StreamController<NotificationEntity> _stream =
      StreamController<NotificationEntity>.broadcast();

  /// Кросс-платформенный LiveActivity-аналог (важные «купи X» напоминания).
  ImportantReminderService get importantReminder => _importantReminder;

  String? _fcmToken;
  bool _initialized = false;

  /// Последний известный FCM токен (для передачи в auth).
  String? get fcmToken => _fcmToken;

  /// Тип устройства для контракта `/authorize/verify-otp`.
  String get deviceType => Platform.isIOS ? 'ios' : 'android';

  /// Поток новых входящих уведомлений (foreground/opened/initial).
  /// Background-события пишутся в Hive из отдельного изолата — поток на
  /// них не срабатывает, но UI получит их через `loadHistory()` при
  /// следующем открытии страницы.
  Stream<NotificationEntity> get notifications$ => _stream.stream;

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;

    // Firebase уже должен быть initialized выше по стеку (AppBootstrap).
    _fcm = FirebaseMessaging.instance;

    await Hive.openBox<String>(kNotificationsBoxName);

    await _local.initialize(
      settings: InitializationSettings(
        android: const AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          notificationCategories: [_importantReminder.iosCategory],
        ),
      ),
      onDidReceiveNotificationResponse: _onLocalTap,
      onDidReceiveBackgroundNotificationResponse: notificationActionBackground,
    );

    await _local
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_kAndroidChannel);
    await _importantReminder.ensureChannel();

    // Тап по локальному уведомлению, который запустил приложение.
    final launch = await _local.getNotificationAppLaunchDetails();
    final response = launch?.notificationResponse;
    if (launch?.didNotificationLaunchApp == true && response != null) {
      await _onLocalTap(response);
    }

    final settings = await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.denied) {
      Logger.talker.warning('FCM permission denied');
      return;
    }

    if (Platform.isIOS) {
      await _fcm.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
    }

    // Бэкенд шлёт по FCM-токену; register() выдаёт FID — нужна правка бэкенда.
    // ignore: deprecated_member_use
    _fcmToken = await _fcm.getToken();
    if (kDebugMode) {
      Logger.talker.info('FCM token acquired');
    }

    // ignore: deprecated_member_use
    _fcm.onTokenRefresh.listen((token) {
      _fcmToken = token;
      if (kDebugMode) {
        Logger.talker.info('FCM token refreshed');
      }
      // Отправляем на бэкенд если пользователь уже authed.
      syncDeviceToken();
    });

    FirebaseMessaging.onBackgroundMessage(firebaseBackgroundHandler);
    FirebaseMessaging.onMessage.listen(_onForeground);
    FirebaseMessaging.onMessageOpenedApp.listen(_onOpenedApp);

    final initial = await _fcm.getInitialMessage();
    if (initial != null) {
      await _persist(initial, unread: false);
      // Cold-start: роутер/auth ещё не готовы — pending раскроется в bindToAuth.
      await DeepLinkHandler.instance.handle(
        Map<String, dynamic>.from(initial.data),
      );
    }
  }

  Future<void> _onForeground(RemoteMessage message) async {
    await _persist(message, unread: true);
    // Срочная просьба купить (type=urgent + item-id) → важное «LiveActivity»-
    // напоминание с действием «Куплено» вместо обычного уведомления.
    if (_tryShowImportantReminder(message)) return;
    await _showLocal(message);
  }

  /// Возвращает `true`, если сообщение — срочное напоминание и показано как
  /// важное (ongoing) уведомление.
  bool _tryShowImportantReminder(RemoteMessage message) {
    final data = message.data;
    if (data['type']?.toString() != 'urgent') return false;
    final itemId = data['item-id']?.toString();
    if (itemId == null || itemId.isEmpty) return false;
    // productName/fromUser: из data, иначе из текста уведомления.
    final productName =
        data['item-name']?.toString() ?? message.notification?.title ?? 'товар';
    final fromUser = data['from']?.toString() ?? data['added-by']?.toString();
    unawaited(
      _importantReminder.show(
        itemId: itemId,
        productName: productName,
        fromUser: fromUser,
      ),
    );
    return true;
  }

  Future<void> _onOpenedApp(RemoteMessage message) async {
    await _persist(message, unread: false);
    await DeepLinkHandler.instance.handle(
      Map<String, dynamic>.from(message.data),
    );
  }

  Future<void> _persist(RemoteMessage message, {required bool unread}) async {
    final box = await _openBox();
    final entity = _messageToEntity(message, unread: unread);
    await box.put(entity.id, jsonEncode(entity.toJson()));
    if (!_stream.isClosed) _stream.add(entity);
  }

  Future<void> _showLocal(RemoteMessage message) async {
    final notif = message.notification;
    if (notif == null) return;
    await _local.show(
      id: DateTime.now().millisecondsSinceEpoch.remainder(1 << 31),
      title: notif.title,
      body: notif.body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _kAndroidChannel.id,
          _kAndroidChannel.name,
          channelDescription: _kAndroidChannel.description,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      payload: jsonEncode(message.data),
    );
  }

  /// Все сохранённые уведомления, отсортированы от новых к старым.
  Future<List<NotificationEntity>> loadHistory() async {
    final box = await _openBox();
    final list = <NotificationEntity>[];
    for (final raw in box.values) {
      try {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        list.add(NotificationEntity.fromJson(decoded));
      } catch (e, s) {
        Logger.talker.error('Notification decode failed', e, s);
      }
    }
    list.sort((a, b) => b.receivedAt.compareTo(a.receivedAt));
    return list;
  }

  Future<void> markAsRead(String id) async {
    final box = await _openBox();
    final raw = box.get(id);
    if (raw == null) return;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final entity = NotificationEntity.fromJson(decoded)
          .copyWith(unread: false);
      await box.put(id, jsonEncode(entity.toJson()));
    } catch (_) {}
  }

  Future<void> markAllRead() async {
    final box = await _openBox();
    for (final key in box.keys.toList()) {
      final raw = box.get(key);
      if (raw == null) continue;
      try {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        final entity = NotificationEntity.fromJson(decoded)
            .copyWith(unread: false);
        await box.put(key, jsonEncode(entity.toJson()));
      } catch (_) {}
    }
  }

  Future<void> clear() async {
    final box = await _openBox();
    await box.clear();
  }

  /// Удаление одного уведомления по [id].
  Future<void> deleteById(String id) async {
    final box = await _openBox();
    await box.delete(id);
  }

  Future<void> deleteToken() async {
    // ignore: deprecated_member_use
    await _fcm.deleteToken();
    _fcmToken = null;
  }

  Future<void> _onLocalTap(NotificationResponse response) async {
    final raw = response.payload;
    if (raw == null || raw.isEmpty) return;
    try {
      final data = jsonDecode(raw) as Map<String, dynamic>;
      final trip = TripNotification.instance;
      if (trip.handleDismiss(response.notificationResponseType, data)) return;
      // Действие «Куплено» в важном напоминании — обрабатываем и выходим.
      final handled = await _importantReminder.handleAction(
        response.actionId,
        data,
      );
      if (handled) return;
      await DeepLinkHandler.instance.handle(
        TripNotification.linkFrom(data) ?? data,
      );
    } catch (e, s) {
      Logger.talker.error('Local notification payload decode failed', e, s);
    }
  }

  Future<Box<String>> _openBox() async {
    if (Hive.isBoxOpen(kNotificationsBoxName)) {
      return Hive.box<String>(kNotificationsBoxName);
    }
    return Hive.openBox<String>(kNotificationsBoxName);
  }

  @visibleForTesting
  Future<void> dispose() async {
    await _stream.close();
  }
}
