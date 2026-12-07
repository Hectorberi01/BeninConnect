import 'package:beninconnect/features/notifications/domain/repositories/notifications_repository.dart';

class MarkNotificationRead {
  const MarkNotificationRead(this._r);

  final NotificationsRepository _r;

  Future<void> call(String id) => _r.markRead(id);
}
