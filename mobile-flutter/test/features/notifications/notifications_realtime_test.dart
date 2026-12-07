import 'package:beninconnect/core/session/sign_out_hooks.dart';
import 'package:beninconnect/features/notifications/di/notifications_providers.dart';
import 'package:beninconnect/features/notifications/domain/entities/app_notification.dart';
import 'package:beninconnect/features/notifications/domain/entities/notification_category.dart';
import 'package:beninconnect/features/notifications/domain/entities/notification_target.dart';
import 'package:beninconnect/features/notifications/domain/repositories/app_badge_repository.dart';
import 'package:beninconnect/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:beninconnect/features/notifications/presentation/controllers/app_badge_controller.dart';
import 'package:beninconnect/features/notifications/presentation/controllers/notifications_signal.dart';
import 'package:beninconnect/features/notifications/presentation/controllers/unread_notifications_controller.dart';
import 'package:beninconnect/features/notifications/presentation/pages/notifications/logic/notifications_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

AppNotification _notification(String id) => AppNotification(
      id: id,
      category: NotificationCategory.social,
      title: 'Titre',
      body: 'Texte',
      createdAt: DateTime(2026, 12, 4),
      isRead: false,
      target: NotificationTarget.none,
    );

class _FakeRepository implements NotificationsRepository {
  final items = <AppNotification>[_notification('n1')];
  var loads = 0;

  @override
  Future<List<AppNotification>> getNotifications({NotificationCategory? category}) async {
    loads++;
    return [...items];
  }

  @override
  Future<int> unreadCount() async => items.length;
  @override
  Future<void> markRead(String id) async {}
  @override
  Future<void> markAllRead() async {}
  @override
  Future<void> delete(String id) async {}
  @override
  Future<int> clear({NotificationCategory? category}) async => 0;
  @override
  Future<void> registerDevice(String token, String platform, List<NotificationCategory> muted) async {}
  @override
  Future<void> unregisterDevice(String token) async {}
}

class _FakeBadge implements AppBadgeRepository {
  final shown = <int>[];

  @override
  Future<void> show(int count) async => shown.add(count);
}

class _FakeUnread extends UnreadNotificationsController {
  @override
  int build() => 3;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('la liste se recharge quand un push arrive', () async {
    final repository = _FakeRepository();
    final container = ProviderContainer(overrides: [notificationsRepositoryProvider.overrideWithValue(repository)]);
    addTearDown(container.dispose);
    container.listen(notificationsControllerProvider, (_, _) {});
    await Future<void>.delayed(Duration.zero);
    expect(repository.loads, 1);

    repository.items.insert(0, _notification('n2'));
    container.read(notificationsSignalProvider.notifier).ping();
    await Future<void>.delayed(Duration.zero);

    expect(repository.loads, 2);
    expect(container.read(notificationsControllerProvider).items.map((n) => n.id), ['n2', 'n1']);
  });

  test('chiffre de l’icône : non lues, puis 0 à la déconnexion', () async {
    final badge = _FakeBadge();
    final container = ProviderContainer(
      overrides: [
        appBadgeRepositoryProvider.overrideWithValue(badge),
        unreadNotificationsControllerProvider.overrideWith(_FakeUnread.new),
      ],
    );
    addTearDown(container.dispose);
    container.listen(appBadgeControllerProvider, (_, _) {});
    expect(badge.shown, [3]);

    container.read(unreadNotificationsControllerProvider.notifier).set(5);
    expect(badge.shown, [3, 5]);

    container.read(unreadNotificationsControllerProvider.notifier).set(-2);
    expect(badge.shown.last, 0);

    await container.read(signOutHooksProvider).runAll();
    expect(badge.shown.last, 0);
  });
}
