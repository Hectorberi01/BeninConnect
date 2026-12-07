import 'package:beninconnect/features/notifications/domain/repositories/notifications_repository.dart';

class UnregisterPushDevice {
  const UnregisterPushDevice(this._r);

  final NotificationsRepository _r;

  Future<void> call(String token) => _r.unregisterDevice(token);
}
