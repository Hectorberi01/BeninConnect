import 'package:beninconnect/features/notifications/domain/entities/app_notification.dart';
import 'package:beninconnect/features/notifications/domain/entities/notification_category.dart';

abstract interface class NotificationsRepository {
  /// category null : toutes.
  Future<List<AppNotification>> getNotifications({NotificationCategory? category});

  Future<int> unreadCount();

  Future<void> markRead(String id);

  Future<void> markAllRead();

  Future<void> delete(String id);

  /// Nombre de notifications supprimées.
  Future<int> clear({NotificationCategory? category});

  /// Téléphone inscrit aux notifications push (catégories coupées non envoyées).
  Future<void> registerDevice(String token, String platform, List<NotificationCategory> muted);

  Future<void> unregisterDevice(String token);
}
