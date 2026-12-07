import 'package:flutter_riverpod/flutter_riverpod.dart';

final notificationNavigationProvider =
    NotifierProvider<NotificationNavigation, String?>(NotificationNavigation.new);

/// Écran demandé par une notification push touchée ; ouvert par la zone connectée.
class NotificationNavigation extends Notifier<String?> {
  @override
  String? build() => null;

  void request(String route) => state = route;

  void consumed() => state = null;
}
