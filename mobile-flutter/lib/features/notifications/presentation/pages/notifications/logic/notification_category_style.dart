import 'package:beninconnect/features/notifications/domain/entities/notification_category.dart';
import 'package:flutter/material.dart';

/// Icône d'une catégorie de notification.
abstract final class NotificationCategoryStyle {
  static IconData iconOf(NotificationCategory category) => switch (category) {
        NotificationCategory.social => Icons.favorite_border,
        NotificationCategory.communities => Icons.groups_outlined,
        NotificationCategory.messages => Icons.chat_bubble_outline,
        NotificationCategory.events => Icons.event_outlined,
        NotificationCategory.system => Icons.notifications_none,
      };
}
