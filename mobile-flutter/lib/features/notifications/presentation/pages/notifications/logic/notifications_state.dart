import 'package:beninconnect/features/notifications/domain/entities/app_notification.dart';
import 'package:beninconnect/features/notifications/domain/entities/notification_category.dart';
import 'package:beninconnect/shared/models/load_status.dart';

/// Liste de l'écran Notifications pour la catégorie choisie.
class NotificationsState {
  const NotificationsState({
    this.status = LoadStatus.loading,
    this.category,
    this.items = const [],
    this.errorMessage,
  });

  final LoadStatus status;

  /// Null : toutes.
  final NotificationCategory? category;
  final List<AppNotification> items;
  final String? errorMessage;

  NotificationsState copyWith({
    LoadStatus? status,
    NotificationCategory? Function()? category,
    List<AppNotification>? items,
    String? errorMessage,
  }) {
    return NotificationsState(
      status: status ?? this.status,
      category: category == null ? this.category : category(),
      items: items ?? this.items,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
