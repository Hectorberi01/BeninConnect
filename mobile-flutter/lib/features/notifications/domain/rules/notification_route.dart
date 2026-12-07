import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/features/notifications/domain/entities/notification_target.dart';

/// Écran à ouvrir pour une cible ; null : rien à ouvrir (ou écran pas encore porté).
abstract final class NotificationRoute {
  static String? of(NotificationTarget target, String? targetId) {
    if (targetId == null || targetId.isEmpty) return null;
    return switch (target) {
      NotificationTarget.post => AppRoutes.post(targetId),
      NotificationTarget.community => AppRoutes.community(targetId),
      NotificationTarget.conversation => AppRoutes.conversation(targetId),
      NotificationTarget.profile => AppRoutes.user(targetId),
      NotificationTarget.event => AppRoutes.event(targetId),
      NotificationTarget.none => null,
    };
  }
}
