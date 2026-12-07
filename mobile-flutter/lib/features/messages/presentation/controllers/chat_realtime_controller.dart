import 'package:beninconnect/features/auth/presentation/controllers/session_controller.dart';
import 'package:beninconnect/features/messages/di/messages_providers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Connexion temps réel ouverte tant que le membre est connecté.
final chatRealtimeControllerProvider = Provider<void>((ref) {
  final userId = ref.watch(currentUserProvider.select((u) => u?.id));
  if (userId == null) return;
  final realtime = ref.watch(chatRealtimeRepositoryProvider)..start();
  // Retour au premier plan : reconnexion si le système a coupé la connexion.
  final lifecycle = AppLifecycleListener(onResume: realtime.resume);
  ref.onDispose(() {
    lifecycle.dispose();
    realtime.stop();
  });
});
