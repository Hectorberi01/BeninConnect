import 'dart:async';
import 'dart:convert';

import 'package:beninconnect/features/notifications/domain/entities/push_payload.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Firebase Cloud Messaging et bannières locales (app ouverte).
class PushMessagingDataSource {
  static const _channelId = 'default';
  static const _channelName = 'BéninConnect';

  final _local = FlutterLocalNotificationsPlugin();
  final _localTaps = StreamController<PushPayload>.broadcast();
  var _localReady = false;

  /// Faux sans configuration Firebase (et dans les tests).
  bool get isAvailable {
    try {
      return Firebase.apps.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  FirebaseMessaging get _messaging => FirebaseMessaging.instance;

  Future<String?> register() async {
    final settings = await _messaging.requestPermission();
    if (settings.authorizationStatus == AuthorizationStatus.denied) return null;
    await _ensureLocal();
    // iOS : le jeton FCM n'existe qu'une fois le jeton APNs reçu.
    if (defaultTargetPlatform == TargetPlatform.iOS && await _messaging.getAPNSToken() == null) {
      await Future<void>.delayed(const Duration(seconds: 2));
    }
    // Jeton d'enregistrement attendu par l'API FCM v1 du serveur (register() donne un identifiant d'installation).
    // ignore: deprecated_member_use
    return _messaging.getToken();
  }

  // ignore: deprecated_member_use
  Stream<String> get tokenRefreshes => _messaging.onTokenRefresh;

  Stream<PushPayload> get received => FirebaseMessaging.onMessage.map(_payloadOf);

  Stream<PushPayload> get opened =>
      StreamGroupLite.merge([FirebaseMessaging.onMessageOpenedApp.map(_payloadOf), _localTaps.stream]);

  Future<PushPayload?> initialPayload() async {
    final message = await _messaging.getInitialMessage();
    if (message != null) return _payloadOf(message);
    final launch = await _local.getNotificationAppLaunchDetails();
    final payload = launch?.didNotificationLaunchApp == true ? launch?.notificationResponse?.payload : null;
    return payload == null ? null : _decode(payload);
  }

  Future<void> showLocal(PushPayload payload) async {
    await _ensureLocal();
    await _local.show(
      id: (payload.notificationId ?? DateTime.now().toIso8601String()).hashCode,
      title: payload.title,
      body: payload.body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(_channelId, _channelName, importance: Importance.high, priority: Priority.high),
        iOS: DarwinNotificationDetails(),
      ),
      payload: jsonEncode({
        'notificationId': payload.notificationId,
        'target': payload.target.apiValue,
        'targetId': payload.targetId,
      }),
    );
  }

  // ignore: deprecated_member_use
  Future<void> deleteToken() => _messaging.deleteToken();

  Future<void> _ensureLocal() async {
    if (_localReady) return;
    _localReady = true;
    await _local.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (response) {
        if (response.payload case final payload?) _localTaps.add(_decode(payload));
      },
    );
    await _local
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(
          const AndroidNotificationChannel(_channelId, _channelName, importance: Importance.high),
        );
  }

  PushPayload _payloadOf(RemoteMessage message) =>
      PushPayload.fromData(message.data, title: message.notification?.title, body: message.notification?.body);

  PushPayload _decode(String payload) {
    try {
      return PushPayload.fromData(jsonDecode(payload) as Map<String, Object?>);
    } catch (_) {
      return const PushPayload();
    }
  }
}

/// Fusion de flux, sans dépendance supplémentaire.
abstract final class StreamGroupLite {
  static Stream<T> merge<T>(List<Stream<T>> streams) {
    late final StreamController<T> controller;
    final subscriptions = <StreamSubscription<T>>[];
    controller = StreamController<T>.broadcast(
      onListen: () {
        for (final s in streams) {
          subscriptions.add(s.listen(controller.add, onError: controller.addError));
        }
      },
      onCancel: () {
        for (final s in subscriptions) {
          s.cancel();
        }
        subscriptions.clear();
      },
    );
    return controller.stream;
  }
}
