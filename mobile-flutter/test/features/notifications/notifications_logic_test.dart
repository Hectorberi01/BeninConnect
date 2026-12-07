import 'package:beninconnect/features/notifications/data/models/app_notification_model.dart';
import 'package:beninconnect/features/notifications/domain/entities/notification_category.dart';
import 'package:beninconnect/features/notifications/domain/entities/notification_target.dart';
import 'package:beninconnect/features/notifications/domain/entities/push_payload.dart';
import 'package:beninconnect/features/notifications/domain/rules/muted_categories.dart';
import 'package:beninconnect/features/notifications/domain/rules/notification_route.dart';
import 'package:beninconnect/features/preferences/domain/entities/notification_preferences.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('notification de l’API', () {
    final n = AppNotificationModel.fromJson(const {
      'id': 'n1',
      'userId': 'u1',
      'category': 'Communities',
      'title': 'Nouveau membre',
      'body': 'Awa a rejoint la communauté',
      'createdAt': '2026-12-03T10:00:00Z',
      'isRead': false,
      'target': 'Community',
      'targetId': 'c1',
    });
    expect(n.category, NotificationCategory.communities);
    expect(n.target, NotificationTarget.community);
    expect(n.isRead, isFalse);
    expect(NotificationCategory.fromApi('Inconnue'), NotificationCategory.system);
  });

  test('écran ouvert par chaque cible', () {
    expect(NotificationRoute.of(NotificationTarget.post, 'p1'), '/post/p1');
    expect(NotificationRoute.of(NotificationTarget.conversation, 'c1'), '/conversation/c1');
    expect(NotificationRoute.of(NotificationTarget.profile, 'u1'), '/user/u1');
    expect(NotificationRoute.of(NotificationTarget.post, null), isNull);
    expect(NotificationRoute.of(NotificationTarget.event, 'e1'), '/events/e1');
    expect(NotificationRoute.of(NotificationTarget.none, 'x'), isNull);
  });

  test('données d’une push', () {
    final p = PushPayload.fromData(
      const {'notificationId': 'n1', 'target': 'Conversation', 'targetId': 'c1'},
      title: 'Message',
    );
    expect(p.target, NotificationTarget.conversation);
    expect(p.targetId, 'c1');
    expect(PushPayload.fromData(const {'target': 'Post', 'targetId': ''}).targetId, isNull);
  });

  test('catégories coupées envoyées au serveur', () {
    expect(MutedCategories.of(const NotificationPreferences()), isEmpty);
    expect(
      MutedCategories.of(const NotificationPreferences(social: false, events: false)),
      [NotificationCategory.social, NotificationCategory.events],
    );
  });
}
