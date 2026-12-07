import 'package:beninconnect/core/network/network_providers.dart';
import 'package:beninconnect/features/notifications/data/datasources/app_badge_data_source.dart';
import 'package:beninconnect/features/notifications/data/datasources/notifications_remote_data_source.dart';
import 'package:beninconnect/features/notifications/data/datasources/push_messaging_data_source.dart';
import 'package:beninconnect/features/notifications/data/repositories/app_badge_repository_impl.dart';
import 'package:beninconnect/features/notifications/data/repositories/notifications_repository_impl.dart';
import 'package:beninconnect/features/notifications/data/repositories/push_repository_impl.dart';
import 'package:beninconnect/features/notifications/domain/repositories/app_badge_repository.dart';
import 'package:beninconnect/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:beninconnect/features/notifications/domain/repositories/push_repository.dart';
import 'package:beninconnect/features/notifications/domain/usecases/clear_notifications.dart';
import 'package:beninconnect/features/notifications/domain/usecases/delete_notification.dart';
import 'package:beninconnect/features/notifications/domain/usecases/get_notifications.dart';
import 'package:beninconnect/features/notifications/domain/usecases/get_unread_notification_count.dart';
import 'package:beninconnect/features/notifications/domain/usecases/mark_all_notifications_read.dart';
import 'package:beninconnect/features/notifications/domain/usecases/mark_notification_read.dart';
import 'package:beninconnect/features/notifications/domain/usecases/register_push_device.dart';
import 'package:beninconnect/features/notifications/domain/usecases/unregister_push_device.dart';
import 'package:beninconnect/features/notifications/domain/usecases/update_app_badge.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final notificationsRepositoryProvider = Provider<NotificationsRepository>(
  (ref) => NotificationsRepositoryImpl(NotificationsRemoteDataSource(ref.watch(apiClientProvider))),
);

final pushRepositoryProvider = Provider<PushRepository>((ref) => PushRepositoryImpl(PushMessagingDataSource()));

final appBadgeRepositoryProvider = Provider<AppBadgeRepository>((ref) => AppBadgeRepositoryImpl(AppBadgeDataSource()));

NotificationsRepository _repo(Ref ref) => ref.watch(notificationsRepositoryProvider);

final getNotificationsProvider = Provider((ref) => GetNotifications(_repo(ref)));
final getUnreadNotificationCountProvider = Provider((ref) => GetUnreadNotificationCount(_repo(ref)));
final markNotificationReadProvider = Provider((ref) => MarkNotificationRead(_repo(ref)));
final markAllNotificationsReadProvider = Provider((ref) => MarkAllNotificationsRead(_repo(ref)));
final deleteNotificationProvider = Provider((ref) => DeleteNotification(_repo(ref)));
final clearNotificationsProvider = Provider((ref) => ClearNotifications(_repo(ref)));
final registerPushDeviceProvider = Provider((ref) => RegisterPushDevice(_repo(ref)));
final unregisterPushDeviceProvider = Provider((ref) => UnregisterPushDevice(_repo(ref)));
final updateAppBadgeProvider = Provider((ref) => UpdateAppBadge(ref.watch(appBadgeRepositoryProvider)));
