import 'package:dio/dio.dart';
import 'package:pora/core/features/notifications/domain/entity/notification_entity.dart';
import 'package:pora/core/internal/logging/logger.dart';

abstract class INotificationsRemote {
  Future<List<NotificationEntity>> fetch();
  Future<void> markRead(String id);
  Future<void> markAllRead();
  Future<void> delete(String id);
  Future<void> clearAll();
}

class NotificationsRemote implements INotificationsRemote {
  NotificationsRemote(this._dio);

  final Dio _dio;

  @override
  Future<List<NotificationEntity>> fetch() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/notifications');
      final raw = res.data?['notifications'];
      if (raw is! List) return const [];
      return raw
          .whereType<Map>()
          .map(
            (e) => NotificationEntity.fromServerJson(e.cast<String, dynamic>()),
          )
          .toList();
    } catch (e, s) {
      Logger.talker.warning('Failed to fetch server notifications', e, s);
      return const [];
    }
  }

  @override
  Future<void> markRead(String id) async {
    try {
      await _dio.patch<void>('/notifications/$id/read');
    } catch (e) {
      Logger.talker.warning('Failed to mark server notification read: $e');
    }
  }

  @override
  Future<void> markAllRead() async {
    try {
      await _dio.post<void>('/notifications/read-all');
    } catch (e) {
      Logger.talker.warning('Failed to mark all server notifications read: $e');
    }
  }

  @override
  Future<void> delete(String id) async {
    try {
      await _dio.delete<void>('/notifications/$id');
    } catch (e) {
      Logger.talker.warning('Failed to delete server notification: $e');
    }
  }

  @override
  Future<void> clearAll() async {
    try {
      await _dio.delete<void>('/notifications');
    } catch (e) {
      Logger.talker.warning('Failed to clear server notifications: $e');
    }
  }
}
