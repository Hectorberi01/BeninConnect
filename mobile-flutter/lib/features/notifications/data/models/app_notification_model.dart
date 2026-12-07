import 'package:beninconnect/features/notifications/domain/entities/app_notification.dart';
import 'package:beninconnect/features/notifications/domain/entities/notification_category.dart';
import 'package:beninconnect/features/notifications/domain/entities/notification_target.dart';

abstract final class AppNotificationModel {
  static AppNotification fromJson(Map<String, Object?> json) => AppNotification(
        id: json['id'] as String,
        category: NotificationCategory.fromApi(json['category']),
        title: json['title'] as String? ?? '',
        body: json['body'] as String? ?? '',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
        isRead: json['isRead'] as bool? ?? false,
        target: NotificationTarget.fromApi(json['target']),
        targetId: json['targetId'] as String?,
      );
}
