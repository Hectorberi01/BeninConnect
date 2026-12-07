import 'package:beninconnect/features/auth/presentation/controllers/session_controller.dart';
import 'package:beninconnect/features/users/di/users_providers.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Un membre par son identifiant (le membre connecté sans appel réseau).
final userProvider = FutureProvider.autoDispose.family<User, String>((ref, id) {
  final me = ref.watch(currentUserProvider);
  if (me?.id == id) return me!;
  return ref.watch(getUserProvider)(id);
});
