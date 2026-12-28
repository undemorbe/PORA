import 'dart:async';

import 'package:pora/core/internal/extensions/either.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:mobx/mobx.dart';
import 'package:pora/core/features/notifications/data/notifications_remote.dart';
import 'package:pora/core/features/notifications/domain/entity/notification_entity.dart';
import 'package:pora/core/internal/notifications/notification_service.dart';
part 'notifications_store.g.dart';

class NotificationsStore extends _NotificationsStoreBase
    with _$NotificationsStore {
  NotificationsStore({super.service, super.remote});
}

abstract class _NotificationsStoreBase with Store {
  final NotificationService service;
  final INotificationsRemote? remote;

  _NotificationsStoreBase({NotificationService? service, this.remote})
    : service = service ?? NotificationService.instance;

  @observable
  ObservableList<NotificationEntity> items =
      ObservableList<NotificationEntity>();

  @observable
  bool isLoading = false;

  /// Почему сервер не отдал уведомления.
  @observable
  Failure? failure;

  @computed
  int get unreadCount => items.where((n) => n.unread).length;

  /// Группирует `items` по локальным датам. UI сам форматирует label.
  List<({DateTime day, List<NotificationEntity> items})> groupedByDay() {
    final byKey = <DateTime, List<NotificationEntity>>{};
    for (final n in items) {
      final local = n.receivedAt.toLocal();
      final key = DateTime(local.year, local.month, local.day);
      (byKey[key] ??= []).add(n);
    }
    final keys = byKey.keys.toList()..sort((a, b) => b.compareTo(a));
    return keys.map((k) => (day: k, items: byKey[k]!)).toList();
  }

  StreamSubscription<NotificationEntity>? _sub;

  @action
  Future<void> load() async {
    isLoading = true;
    final (local, fetched) = await (
      service.loadHistory(),
      remote?.fetch() ??
          Future.value(Right<Failure, List<NotificationEntity>>(const [])),
    ).wait;
    failure = fetched.isLeft ? fetched.left : null;
    final server = fetched.isRight
        ? fetched.right
        : const <NotificationEntity>[];

    final merged = <String, NotificationEntity>{};
    for (final n in local) {
      merged[n.id] = n;
    }
    for (final n in server) {
      merged[n.id] = n;
    }
    final list = merged.values.toList()
      ..sort((a, b) => b.receivedAt.compareTo(a.receivedAt));

    items = ObservableList.of(list);
    isLoading = false;
    _sub ??= service.notifications$.listen(_onIncoming);
  }

  @action
  void _onIncoming(NotificationEntity n) {
    items.removeWhere((e) => e.id == n.id);
    items.insert(0, n);
  }

  @action
  Future<void> markAllRead() async {
    await Future.wait([
      service.markAllRead(),
      if (remote != null) remote!.markAllRead(),
    ]);
    items = ObservableList.of(items.map((n) => n.copyWith(unread: false)));
  }

  @action
  Future<void> markRead(String id) async {
    final idx = items.indexWhere((e) => e.id == id);
    final isServer = idx >= 0 && items[idx].fromServer;
    await Future.wait([
      service.markAsRead(id),
      if (isServer && remote != null) remote!.markRead(id),
    ]);
    if (idx >= 0) items[idx] = items[idx].copyWith(unread: false);
  }

  @action
  Future<void> delete(String id) async {
    final idx = items.indexWhere((e) => e.id == id);
    final isServer = idx >= 0 && items[idx].fromServer;
    await Future.wait([
      service.deleteById(id),
      if (isServer && remote != null) remote!.delete(id),
    ]);
    items.removeWhere((e) => e.id == id);
  }

  @action
  Future<void> clearAll() async {
    await Future.wait([
      service.clear(),
      if (remote != null) remote!.clearAll(),
    ]);
    items.clear();
  }

  void dispose() {
    _sub?.cancel();
    _sub = null;
  }
}
