import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/features/feed/domain/entities/post.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:beninconnect/shared/widgets/app_card.dart';
import 'package:beninconnect/shared/widgets/post_actions_bar.dart';
import 'package:beninconnect/shared/widgets/post_card_header.dart';
import 'package:beninconnect/shared/widgets/post_media_view.dart';
import 'package:flutter/material.dart';

/// Carte d'une publication (fil, communauté, profil).
class PostCard extends StatelessWidget {
  const PostCard({
    super.key,
    required this.post,
    required this.author,
    required this.currentUserId,
    required this.onLike,
    required this.onUnavailableAction,
    this.communityName,
    this.onCommunityTap,
  });

  final Post post;
  final User? author;
  final String currentUserId;
  final VoidCallback onLike;

  /// Actions pas encore portées (commentaires, partage, menu…).
  final VoidCallback onUnavailableAction;

  /// Communauté de la publication (masquée dans la page de la communauté).
  final String? communityName;
  final VoidCallback? onCommunityTap;

  @override
  Widget build(BuildContext context) {
    final isLiked = post.isLikedBy(currentUserId);
    return AppCard(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PostCardHeader(
            post: post,
            author: author,
            communityName: communityName,
            onCommunityTap: onCommunityTap,
            onMenuTap: onUnavailableAction,
          ),
          if (post.content.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Text(
                post.content,
                maxLines: 6,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.body.copyWith(color: context.colors.text),
              ),
            ),
          // Double appui : aime seulement (ne retire jamais le j'aime).
          PostMediaView(post: post, onDoubleTap: isLiked ? () {} : onLike),
          PostActionsBar(
            post: post,
            isLiked: isLiked,
            onLike: onLike,
            onComment: onUnavailableAction,
            onShare: onUnavailableAction,
            onSend: onUnavailableAction,
            onSave: onUnavailableAction,
          ),
        ],
      ),
    );
  }
}
