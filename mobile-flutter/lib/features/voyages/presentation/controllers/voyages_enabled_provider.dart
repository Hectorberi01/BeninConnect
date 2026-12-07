import 'package:beninconnect/features/auth/presentation/controllers/session_controller.dart';
import 'package:beninconnect/features/voyages/di/voyages_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Module Voyages ouvert ; false tant que la réponse n'est pas arrivée ou en cas d'erreur.
final voyagesEnabledProvider = FutureProvider<bool>((ref) async {
  // Relu à chaque nouvelle session.
  final userId = ref.watch(currentUserProvider.select((u) => u?.id));
  if (userId == null) return false;
  try {
    return await ref.watch(getVoyagesEnabledProvider)();
  } catch (_) {
    return false;
  }
});
