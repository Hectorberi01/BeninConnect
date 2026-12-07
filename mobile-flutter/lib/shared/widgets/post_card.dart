import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/utils/date_formatter.dart';
import 'package:beninconnect/features/posts/domain/entities/post.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:beninconnect/shared/widgets/app_card.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:beninconnect/shared/widgets/post_actions_bar.dart';
import 'package:beninconnect/shared/widgets/post_card_header.dart';
import 'package:beninconnect/shared/widgets/post_media_view.dart';
import 'package:beninconnect/shared/widgets/social_rich_text.dart';
import 'package:flutter/material.dart';

/// Carte d'une publication (affichage seul ; les actions arrivent par les callbacks).
class PostCard extends StatelessWidget {
  const PostCard({
    super.key,
    required this.post,
    required this.author,
    required this.currentUserId,
    required this.isSaved,
    required this.onOpen,
    required this.onLike,
    required this.onComment,
    required this.onShare,
    required this.onSend,
    required this.onSave,
    required this.onMenu,
    required this.onPhotoTap,
    required this.onAuthorTap,
    this.detailed = false,
    this.communityName,
    this.onCommunityTap,
  });

  final Post post;
  final User? author;
  final String currentUserId;
  final bool isSaved;

  /// Page de la publication : texte complet et compteurs, carte non cliquable.
  final bool detailed;
  final String? communityName;
  final VoidCallback? onCommunityTap;
  final VoidCallback onOpen;
  final VoidCallback onLike;
  final VoidCallback onComment;
  final VoidCallback onShare;
  final VoidCallback onSend;
  final VoidCallback onSave;
  final VoidCallback onMenu;
  final ValueChanged<int> onPhotoTap;
  final VoidCallback onAuthorTap;

  String get _stats =>
      "${post.likeCount} j'aime · ${DateFormatter.plural(post.commentCount, 'commentaire')} · "
      "${DateFormatter.plural(post.shareCount, 'partage')}";

  @override
  Widget build(BuildContext context) {
    final isLiked = post.isLikedBy(currentUserId);
    return AppCard(
      onTap: detailed ? null : onOpen,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PostCardHeader(
            post: post,
            author: author,
            communityName: communityName,
            onCommunityTap: onCommunityTap,
            onMenuTap: onMenu,
            onAuthorTap: onAuthorTap,
          ),
          if (post.content.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: SocialRichText(
                text: post.content,
                mentionIds: post.mentionIds,
                maxLines: detailed ? null : 6,
              ),
            ),
          PostMediaView(
            post: post,
            onPhotoTap: detailed ? onPhotoTap : (_) => onOpen(),
            // Double appui : aime seulement (ne retire jamais le j'aime).
            onDoubleTap: isLiked ? () {} : onLike,
          ),
          if (detailed)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: MutedText(_stats, style: TextStyle(fontSize: 13, color: context.colors.textSecondary)),
            ),
          PostActionsBar(
            post: post,
            isLiked: isLiked,
            isSaved: isSaved,
            onLike: onLike,
            onComment: onComment,
            onShare: onShare,
            onSend: onSend,
            onSave: onSave,
          ),
        ],
      ),
    );
  }
}
