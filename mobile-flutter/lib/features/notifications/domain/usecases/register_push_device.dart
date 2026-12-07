import 'package:beninconnect/features/notifications/domain/entities/notification_category.dart';
import 'package:beninconnect/features/notifications/domain/repositories/notifications_repository.dart';

class RegisterPushDevice {
  const RegisterPushDevice(this._r);

  final NotificationsRepository _r;

  Future<void> call(String token, String platform, List<NotificationCategory> muted) =>
      _r.registerDevice(token, platform, muted);
}
