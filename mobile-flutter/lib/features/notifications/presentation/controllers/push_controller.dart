import 'dart:async';

import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/session/sign_out_hooks.dart';
import 'package:beninconnect/features/auth/presentation/controllers/session_controller.dart';
import 'package:beninconnect/features/messages/presentation/controllers/conversations_controller.dart';
import 'package:beninconnect/features/notifications/di/notifications_providers.dart';
import 'package:beninconnect/features/notifications/domain/entities/notification_target.dart';
import 'package:beninconnect/features/notifications/domain/entities/push_payload.dart';
import 'package:beninconnect/features/notifications/domain/rules/muted_categories.dart';
import 'package:beninconnect/features/notifications/domain/rules/notification_route.dart';
import 'package:beninconnect/features/notifications/presentation/controllers/notification_navigation.dart';
import 'package:beninconnect/features/notifications/presentation/controllers/notifications_signal.dart';
import 'package:beninconnect/features/notifications/presentation/controllers/unread_notifications_controller.dart';
import 'package:beninconnect/features/preferences/presentation/controllers/preferences_controller.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Push tant que le membre est connecté : inscription du téléphone, bannières, ouverture au toucher.
final pushControllerProvider = Provider<void>((ref) {
  final userId = ref.watch(currentUserProvider.select((u) => u?.id));
  final push = ref.watch(pushRepositoryProvider);
  if (userId == null || !push.isAvailable) return;

  String? token;
  final platform = defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android';

  Future<void> register() async {
    final current = token;
    if (current == null) return;
    final muted = MutedCategories.of(ref.read(preferencesControllerProvider).notifications);
    try {
      await ref.read(registerPushDeviceProvider)(current, platform, muted);
    } catch (error) {
      if (kDebugMode) debugPrint('[push] inscription impossible : $error');
    }
  }

  bool isOpenConversation(PushPayload p) =>
      p.target == NotificationTarget.conversation &&
      p.targetId != null &&
      p.targetId == ref.read(conversationsControllerProvider).openConversationId;

  void open(PushPayload p) {
    if (p.notificationId case final id?) unawaited(ref.read(markNotificationReadProvider)(id).catchError((_) {}));
    unawaited(ref.read(unreadNotificationsControllerProvider.notifier).refresh());
    if (isOpenConversation(p)) return;
    ref
        .read(notificationNavigationProvider.notifier)
        .request(NotificationRoute.of(p.target, p.targetId) ?? AppRoutes.notifications);
  }

  final subscriptions = <StreamSubscription<Object?>>[
    push.tokenRefreshes.listen((value) {
      token = value;
      register();
    }),
    push.received.listen((p) {
      unawaited(ref.read(unreadNotificationsControllerProvider.notifier).refresh());
      ref.read(notificationsSignalProvider.notifier).ping();
      // Pas de bannière pour la discussion déjà affichée.
      if (!isOpenConversation(p)) unawaited(push.showLocal(p));
    }),
    push.opened.listen(open),
  ];

  // Réglages modifiés : catégories coupées renvoyées au serveur.
  ref.listen(preferencesControllerProvider.select((p) => p.notifications), (_, _) => register());

  Future<void> unregister() async {
    final current = token;
    if (current == null) return;
    token = null;
    await ref.read(unregisterPushDeviceProvider)(current);
  }

  final hooks = ref.read(signOutHooksProvider)..add(unregister);

  Future<void>(() async {
    try {
      token = await push.register();
      await register();
      if (await push.initialPayload() case final initial?) open(initial);
    } catch (error) {
      if (kDebugMode) debugPrint('[push] indisponible : $error');
    }
  });

  ref.onDispose(() {
    hooks.remove(unregister);
    for (final s in subscriptions) {
      s.cancel();
    }
  });
});
