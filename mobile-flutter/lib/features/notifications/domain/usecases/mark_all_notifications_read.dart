import 'package:beninconnect/features/notifications/domain/repositories/notifications_repository.dart';

class MarkAllNotificationsRead {
  const MarkAllNotificationsRead(this._r);

  final NotificationsRepository _r;

  Future<void> call() => _r.markAllRead();
}
