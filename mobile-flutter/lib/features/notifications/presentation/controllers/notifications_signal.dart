import 'package:flutter_riverpod/flutter_riverpod.dart';

final notificationsSignalProvider = NotifierProvider<NotificationsSignal, int>(NotificationsSignal.new);

/// Nouvelle notification reçue : l'écran Notifications ouvert se recharge.
class NotificationsSignal extends Notifier<int> {
  @override
  int build() => 0;

  void ping() => state++;
}
