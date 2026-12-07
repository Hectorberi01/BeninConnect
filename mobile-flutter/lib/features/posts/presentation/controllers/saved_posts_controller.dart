import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/features/auth/presentation/controllers/session_controller.dart';
import 'package:beninconnect/features/posts/di/posts_providers.dart';
import 'package:beninconnect/features/posts/domain/entities/post.dart';
import 'package:beninconnect/shared/models/action_outcome.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final savedPostsControllerProvider =
    NotifierProvider<SavedPostsController, Set<String>>(SavedPostsController.new);

/// Publications enregistrées par le membre (visibles par lui seul).
class SavedPostsController extends Notifier<Set<String>> {
  @override
  Set<String> build() {
    final userId = ref.watch(sessionControllerProvider.select((s) => s.user?.id));
    if (userId != null) Future.microtask(_load);
    return const {};
  }

  Future<void> _load() async {
    try {
      final ids = await ref.read(getSavedPostIdsProvider)();
      if (ref.mounted) state = ids;
    } catch (_) {
      // Icônes non remplies : sans gravité.
    }
  }

  /// Mise à jour immédiate, annulée si l'API refuse.
  Future<ActionOutcome> toggle(Post post) async {
    final previous = state;
    state = previous.contains(post.id) ? ({...previous}..remove(post.id)) : {...previous, post.id};
    try {
      final saved = await ref.read(togglePostSaveProvider)(post.id);
      if (ref.mounted) state = saved ? {...state, post.id} : ({...state}..remove(post.id));
      return ActionOutcome.success(saved ? 'Publication enregistrée.' : 'Retirée de vos enregistrements.');
    } catch (error) {
      if (ref.mounted) state = previous;
      return ActionOutcome.failure(AppException.messageOf(error));
    }
  }
}
