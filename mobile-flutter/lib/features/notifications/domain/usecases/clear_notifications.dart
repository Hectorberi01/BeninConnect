import 'package:beninconnect/features/notifications/domain/entities/notification_category.dart';
import 'package:beninconnect/features/notifications/domain/repositories/notifications_repository.dart';

class ClearNotifications {
  const ClearNotifications(this._r);

  final NotificationsRepository _r;

  Future<int> call({NotificationCategory? category}) => _r.clear(category: category);
}
