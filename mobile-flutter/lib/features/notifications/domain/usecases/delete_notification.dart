import 'package:beninconnect/features/notifications/domain/repositories/notifications_repository.dart';

class DeleteNotification {
  const DeleteNotification(this._r);

  final NotificationsRepository _r;

  Future<void> call(String id) => _r.delete(id);
}
