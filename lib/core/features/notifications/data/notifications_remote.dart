import 'package:pora/core/internal/extensions/either.dart';
import 'package:pora/core/internal/errors/failure_mapper.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:dio/dio.dart';
import 'package:pora/core/features/notifications/domain/entity/notification_entity.dart';
import 'package:pora/core/internal/logging/logger.dart';

abstract class INotificationsRemote {
  Future<Either<Failure, List<NotificationEntity>>> fetch();
  Future<void> markRead(String id);
  Future<void> markAllRead();
  Future<void> delete(String id);
  Future<void> clearAll();
}

class NotificationsRemote implements INotificationsRemote {
  NotificationsRemote(this._dio);

  final Dio _dio;

  @override
  Future<Either<Failure, List<NotificationEntity>>> fetch() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/notifications');
      final raw = res.data?['notifications'];
      if (raw is! List) return Right(const []);
      final items = raw
          .whereType<Map>()
          .map(
            (e) => NotificationEntity.fromServerJson(e.cast<String, dynamic>()),
          )
          .toList();
      return Right(items);
    } catch (e, s) {
      return Left(FailureMapper.map(e, s));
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
