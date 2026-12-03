import 'package:beninconnect/features/feed/domain/entities/post.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:beninconnect/shared/widgets/app_button.dart';
import 'package:beninconnect/shared/widgets/empty_state_view.dart';
import 'package:beninconnect/shared/widgets/post_card.dart';
import 'package:flutter/material.dart';

/// Publications de la communauté, avec bouton « Publier » pour les membres.
class CommunityPostsSection extends StatelessWidget {
  const CommunityPostsSection({
    super.key,
    required this.posts,
    required this.authors,
    required this.currentUserId,
    required this.canPublish,
    required this.onPublish,
    required this.onLike,
    required this.onUnavailableAction,
  });

  final List<Post> posts;
  final Map<String, User> authors;
  final String currentUserId;
  final bool canPublish;
  final VoidCallback onPublish;
  final ValueChanged<Post> onLike;
  final VoidCallback onUnavailableAction;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (canPublish)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: AppButton(
              label: 'Publier dans la communauté',
              icon: Icons.edit_outlined,
              kind: AppButtonKind.secondary,
              onPressed: onPublish,
            ),
          ),
        if (posts.isEmpty)
          const EmptyStateView(
            icon: Icons.article_outlined,
            title: 'Aucune publication',
            message: 'Lancez la discussion dans cette communauté.',
          )
        else
          for (final post in posts)
            PostCard(
              key: ValueKey(post.id),
              post: post,
              author: authors[post.authorId],
              currentUserId: currentUserId,
              onLike: () => onLike(post),
              onUnavailableAction: onUnavailableAction,
            ),
      ],
    );
  }
}
