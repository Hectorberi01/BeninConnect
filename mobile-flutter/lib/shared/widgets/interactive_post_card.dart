import 'package:beninconnect/app/router/app_routes.dart';
import 'package:beninconnect/core/ui/app_toast.dart';
import 'package:beninconnect/features/auth/presentation/controllers/session_controller.dart';
import 'package:beninconnect/features/media/presentation/pages/photo_viewer/logic/photo_viewer_args.dart';
import 'package:beninconnect/features/posts/domain/entities/post.dart';
import 'package:beninconnect/features/posts/presentation/controllers/post_actions.dart';
import 'package:beninconnect/features/posts/presentation/controllers/post_menu_flow.dart';
import 'package:beninconnect/features/posts/presentation/controllers/saved_posts_controller.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:beninconnect/shared/widgets/post_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Carte d'une publication branchée sur les actions (j'aime, enregistrement, menu, navigation).
class InteractivePostCard extends ConsumerWidget {
  const InteractivePostCard({
    super.key,
    required this.post,
    required this.author,
    this.communityName,
    this.detailed = false,
    this.onComment,
    this.onLeave,
  });

  final Post post;
  final User? author;
  final String? communityName;
  final bool detailed;

  /// Remplace l'ouverture de la page (page de la publication : focus sur la saisie).
  final VoidCallback? onComment;

  /// Publication supprimée ou auteur bloqué (quitter la page de la publication).
  final VoidCallback? onLeave;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userId = ref.watch(currentUserProvider)?.id;
    if (userId == null) return const SizedBox.shrink();
    final isSaved = ref.watch(savedPostsControllerProvider.select((ids) => ids.contains(post.id)));
    final actions = ref.read(postActionsProvider);
    final communityId = post.communityId;

    Future<void> like() async {
      final error = await actions.toggleLike(post);
      if (error != null) AppToast.show(error, kind: ToastKind.error);
    }

    Future<void> share() async {
      final error = await actions.share(post, author?.displayName ?? 'Un membre');
      if (error != null) AppToast.show(error, kind: ToastKind.error);
    }

    Future<void> save() async {
      final outcome = await ref.read(savedPostsControllerProvider.notifier).toggle(post);
      AppToast.show(outcome.message, kind: outcome.isSuccess ? ToastKind.info : ToastKind.error);
    }

    return PostCard(
      post: post,
      author: author,
      currentUserId: userId,
      isSaved: isSaved,
      detailed: detailed,
      communityName: communityName,
      onCommunityTap: communityId == null ? null : () => context.push(AppRoutes.community(communityId)),
      onOpen: () => context.push(AppRoutes.post(post.id)),
      onLike: like,
      onComment: onComment ?? () => context.push(AppRoutes.post(post.id, focusComments: true)),
      onShare: share,
      onSend: () => context.push(AppRoutes.postSend(post.id)),
      onSave: save,
      onMenu: () => PostMenuFlow.open(
        context,
        ref,
        post: post,
        author: author,
        currentUserId: userId,
        onLeave: onLeave,
      ),
      onPhotoTap: (index) => context.push(
        AppRoutes.photos,
        extra: PhotoViewerArgs(paths: post.photos, initialIndex: index),
      ),
      onAuthorTap: () => context.push(AppRoutes.user(post.authorId)),
    );
  }
}
