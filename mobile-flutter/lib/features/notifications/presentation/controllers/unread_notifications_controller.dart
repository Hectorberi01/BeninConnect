import 'package:beninconnect/features/auth/presentation/controllers/session_controller.dart';
import 'package:beninconnect/features/notifications/di/notifications_providers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final unreadNotificationsControllerProvider =
    NotifierProvider<UnreadNotificationsController, int>(UnreadNotificationsController.new);

/// Notifications non lues (cloche de l'accueil) ; relu au retour au premier plan.
class UnreadNotificationsController extends Notifier<int> {
  @override
  int build() {
    final userId = ref.watch(currentUserProvider.select((u) => u?.id));
    if (userId == null) return 0;
    final lifecycle = AppLifecycleListener(onResume: refresh);
    ref.onDispose(lifecycle.dispose);
    Future.microtask(refresh);
    return 0;
  }

  Future<void> refresh() async {
    try {
      final count = await ref.read(getUnreadNotificationCountProvider)();
      if (ref.mounted) state = count;
    } catch (_) {
      // Compteur inchangé hors connexion.
    }
  }

  void set(int count) => state = count < 0 ? 0 : count;
}
