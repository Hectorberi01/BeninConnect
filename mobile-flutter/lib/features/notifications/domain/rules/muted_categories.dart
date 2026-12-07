import 'package:beninconnect/features/notifications/domain/entities/notification_category.dart';
import 'package:beninconnect/features/preferences/domain/entities/notification_preferences.dart';

/// Catégories coupées dans Paramètres › Notifications (le serveur ne les pousse pas).
abstract final class MutedCategories {
  static List<NotificationCategory> of(NotificationPreferences p) => [
        if (!p.social) NotificationCategory.social,
        if (!p.communities) NotificationCategory.communities,
        if (!p.messages) NotificationCategory.messages,
        if (!p.events) NotificationCategory.events,
      ];
}
