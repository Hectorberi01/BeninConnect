import 'package:beninconnect/features/notifications/domain/entities/notification_target.dart';

/// Données d'une notification push (envoyées par le serveur avec le titre et le texte).
class PushPayload {
  const PushPayload({this.notificationId, this.target = NotificationTarget.none, this.targetId, this.title, this.body});

  factory PushPayload.fromData(Map<String, Object?> data, {String? title, String? body}) => PushPayload(
        notificationId: data['notificationId'] as String?,
        target: NotificationTarget.fromApi(data['target']),
        targetId: switch (data['targetId']) {
          final String id when id.isNotEmpty => id,
          _ => null,
        },
        title: title,
        body: body,
      );

  final String? notificationId;
  final NotificationTarget target;
  final String? targetId;
  final String? title;
  final String? body;
}
