import 'package:beninconnect/features/notifications/domain/repositories/notifications_repository.dart';

class GetUnreadNotificationCount {
  const GetUnreadNotificationCount(this._r);

  final NotificationsRepository _r;

  Future<int> call() => _r.unreadCount();
}
