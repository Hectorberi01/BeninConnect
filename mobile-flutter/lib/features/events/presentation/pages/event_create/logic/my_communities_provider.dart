import 'package:beninconnect/features/auth/presentation/controllers/session_controller.dart';
import 'package:beninconnect/features/communities/di/communities_providers.dart';
import 'package:beninconnect/features/communities/domain/entities/community.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Mes communautés, pour « Communauté organisatrice ».
final myCommunitiesProvider = FutureProvider.autoDispose<List<Community>>((ref) async {
  final me = ref.watch(currentUserProvider);
  return me == null ? const [] : ref.watch(getMemberCommunitiesProvider)(me.id);
});
