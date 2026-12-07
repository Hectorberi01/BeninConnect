import 'package:beninconnect/core/network/api_client.dart';
import 'package:beninconnect/features/notifications/data/models/app_notification_model.dart';
import 'package:beninconnect/features/notifications/domain/entities/app_notification.dart';
import 'package:beninconnect/features/notifications/domain/entities/notification_category.dart';

class NotificationsRemoteDataSource {
  NotificationsRemoteDataSource(this._api);

  final ApiClient _api;

  Future<List<AppNotification>> list(NotificationCategory? category) async =>
      (await _api.get('api/notifications', query: {'category': ?category?.apiValue}) as List<Object?>)
          .cast<Map<String, Object?>>()
          .map(AppNotificationModel.fromJson)
          .toList();

  Future<int> unreadCount() async => _count(await _api.get('api/notifications/unread-count'));

  Future<void> markRead(String id) => _api.post('api/notifications/$id/read');

  Future<void> markAllRead() => _api.post('api/notifications/read-all');

  Future<void> delete(String id) => _api.delete('api/notifications/$id');

  Future<int> clear(NotificationCategory? category) async => _count(
        await _api.delete(category == null ? 'api/notifications' : 'api/notifications?category=${category.apiValue}'),
      );

  Future<void> registerDevice(String token, String platform, List<NotificationCategory> muted) => _api.post(
        'api/notifications/devices',
        body: {'token': token, 'platform': platform, 'mutedCategories': [for (final c in muted) c.apiValue]},
      );

  Future<void> unregisterDevice(String token) => _api.post('api/notifications/devices/unregister', body: {'token': token});

  int _count(Object? json) => ((json as Map<String, Object?>?)?['count'] as num?)?.toInt() ?? 0;
}
