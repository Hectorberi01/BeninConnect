import 'dart:async';

import 'package:beninconnect/core/session/sign_out_hooks.dart';
import 'package:beninconnect/features/notifications/di/notifications_providers.dart';
import 'package:beninconnect/features/notifications/presentation/controllers/unread_notifications_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Chiffre de l'icône = notifications non lues ; retiré à la déconnexion.
/// Le serveur le fixe à l'envoi d'un push ; on le corrige après lecture et au retour dans l'app.
final appBadgeControllerProvider = Provider<void>((ref) {
  final update = ref.watch(updateAppBadgeProvider);
  ref.listen(
    unreadNotificationsControllerProvider,
    (_, count) => unawaited(update(count)),
    fireImmediately: true,
  );

  Future<void> clear() => update(0);
  final hooks = ref.read(signOutHooksProvider)..add(clear);
  ref.onDispose(() => hooks.remove(clear));
});
