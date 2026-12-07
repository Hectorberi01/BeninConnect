import 'package:beninconnect/features/communities/di/communities_providers.dart';
import 'package:beninconnect/features/communities/domain/entities/community.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Communauté organisatrice (lien « Organisé dans … ») ; null si inaccessible.
final eventCommunityProvider = FutureProvider.autoDispose.family<Community?, String>((ref, communityId) async {
  try {
    return await ref.watch(getCommunityProvider)(communityId);
  } catch (_) {
    return null;
  }
});
