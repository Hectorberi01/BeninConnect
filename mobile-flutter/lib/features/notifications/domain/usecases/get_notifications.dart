import 'package:beninconnect/features/notifications/domain/entities/app_notification.dart';
import 'package:beninconnect/features/notifications/domain/entities/notification_category.dart';
import 'package:beninconnect/features/notifications/domain/repositories/notifications_repository.dart';

class GetNotifications {
  const GetNotifications(this._r);

  final NotificationsRepository _r;

  Future<List<AppNotification>> call({NotificationCategory? category}) => _r.getNotifications(category: category);
}
