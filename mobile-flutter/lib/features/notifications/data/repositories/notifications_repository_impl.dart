import 'package:beninconnect/features/notifications/data/datasources/notifications_remote_data_source.dart';
import 'package:beninconnect/features/notifications/domain/entities/app_notification.dart';
import 'package:beninconnect/features/notifications/domain/entities/notification_category.dart';
import 'package:beninconnect/features/notifications/domain/repositories/notifications_repository.dart';

class NotificationsRepositoryImpl implements NotificationsRepository {
  NotificationsRepositoryImpl(this._remote);

  final NotificationsRemoteDataSource _remote;

  @override
  Future<List<AppNotification>> getNotifications({NotificationCategory? category}) => _remote.list(category);

  @override
  Future<int> unreadCount() => _remote.unreadCount();

  @override
  Future<void> markRead(String id) => _remote.markRead(id);

  @override
  Future<void> markAllRead() => _remote.markAllRead();

  @override
  Future<void> delete(String id) => _remote.delete(id);

  @override
  Future<int> clear({NotificationCategory? category}) => _remote.clear(category);

  @override
  Future<void> registerDevice(String token, String platform, List<NotificationCategory> muted) =>
      _remote.registerDevice(token, platform, muted);

  @override
  Future<void> unregisterDevice(String token) => _remote.unregisterDevice(token);
}
