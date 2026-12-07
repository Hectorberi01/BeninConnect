import 'package:beninconnect/core/errors/app_exception.dart';
import 'package:beninconnect/features/auth/presentation/controllers/session_controller.dart';
import 'package:beninconnect/features/posts/di/posts_providers.dart';
import 'package:beninconnect/features/posts/domain/entities/post.dart';
import 'package:beninconnect/features/posts/presentation/controllers/post_events.dart';
import 'package:beninconnect/features/posts/presentation/controllers/post_share_message.dart';
import 'package:beninconnect/shared/models/action_outcome.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

final postActionsProvider = Provider<PostActions>(PostActions.new);

/// Actions sur une publication ; chaque changement est diffusé aux écrans ouverts.
class PostActions {
  PostActions(this._ref);

  final Ref _ref;

  PostEventBus get _bus => _ref.read(postEventBusProvider);

  /// J'aime optimiste, annulé si l'API refuse. Renvoie le message d'erreur éventuel.
  Future<String?> toggleLike(Post post) async {
    final userId = _ref.read(sessionControllerProvider).user?.id;
    if (userId == null) return null;
    _bus.emit(PostChanged(post.toggleLikeBy(userId)));
    try {
      _bus.emit(PostChanged(await _ref.read(togglePostLikeProvider)(post.id)));
      return null;
    } catch (error) {
      _bus.emit(PostChanged(post));
      return AppException.messageOf(error);
    }
  }

  Future<ActionOutcome> setPinned(Post post, {required bool pinned}) => _run(() async {
        final updated = await _ref.read(setPostPinnedProvider)(post.id, pinned: pinned);
        _bus.emit(PostChanged(updated));
        return updated.pinnedAt != null ? 'Publication épinglée sur votre profil.' : 'Publication désépinglée.';
      });

  Future<ActionOutcome> delete(Post post) => _run(() async {
        await _ref.read(deletePostProvider)(post.id);
        _bus.emit(PostRemoved(post.id));
        return 'Publication supprimée.';
      });

  /// Feuille de partage du téléphone ; le partage n'est compté que s'il a eu lieu.
  Future<String?> share(Post post, String authorName) async {
    try {
      final result = await SharePlus.instance.share(ShareParams(text: PostShareMessage.build(post, authorName)));
      if (result.status != ShareResultStatus.success) return null;
      _bus.emit(PostChanged(await _ref.read(recordPostShareProvider)(post.id)));
      return null;
    } catch (error) {
      return error is AppException ? error.message : 'Partage impossible.';
    }
  }

  /// Publication créée par l'éditeur.
  void publishCreated(Post post) => _bus.emit(PostCreated(post));

  /// Publication modifiée ailleurs (commentaire ajouté, commentaire épinglé…).
  void publish(Post post) => _bus.emit(PostChanged(post));

  Future<ActionOutcome> _run(Future<String> Function() action) async {
    try {
      return ActionOutcome.success(await action());
    } catch (error) {
      return ActionOutcome.failure(AppException.messageOf(error));
    }
  }
}
