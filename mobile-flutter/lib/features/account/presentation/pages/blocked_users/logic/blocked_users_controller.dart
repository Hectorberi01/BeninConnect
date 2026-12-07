import 'package:beninconnect/features/moderation/di/moderation_providers.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final blockedUsersControllerProvider =
    AsyncNotifierProvider.autoDispose<BlockedUsersController, List<User>>(BlockedUsersController.new);

/// Membres que j'ai bloqués.
class BlockedUsersController extends AsyncNotifier<List<User>> {
  @override
  Future<List<User>> build() => ref.read(getBlockedMembersProvider)();

  /// Retire le membre de la liste après son déblocage.
  void removed(String userId) {
    final users = state.value;
    if (users != null) state = AsyncData([for (final u in users) if (u.id != userId) u]);
  }
}
