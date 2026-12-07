import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/features/posts/domain/entities/post.dart';
import 'package:beninconnect/shared/widgets/post_action_button.dart';
import 'package:flutter/material.dart';

/// J'aime, commenter, partager, envoyer, enregistrer.
class PostActionsBar extends StatelessWidget {
  const PostActionsBar({
    super.key,
    required this.post,
    required this.isLiked,
    required this.isSaved,
    required this.onLike,
    required this.onComment,
    required this.onShare,
    required this.onSend,
    required this.onSave,
  });

  final Post post;
  final bool isLiked;
  final bool isSaved;
  final VoidCallback onLike;
  final VoidCallback onComment;
  final VoidCallback onShare;
  final VoidCallback onSend;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(border: Border(top: BorderSide(color: colors.border))),
      child: Row(
        children: [
          PostActionButton(
            icon: isLiked ? Icons.favorite : Icons.favorite_border,
            color: isLiked ? colors.error : null,
            count: post.likeCount,
            semanticLabel: isLiked ? "Je n'aime plus" : "J'aime",
            onTap: onLike,
          ),
          PostActionButton(
            icon: Icons.chat_bubble_outline,
            count: post.commentCount,
            semanticLabel: 'Commenter',
            onTap: onComment,
          ),
          PostActionButton(
            icon: Icons.share_outlined,
            count: post.shareCount,
            semanticLabel: "Partager hors de l'application",
            onTap: onShare,
          ),
          PostActionButton(icon: Icons.send_outlined, semanticLabel: 'Envoyer à un membre', onTap: onSend),
          const Spacer(),
          PostActionButton(
            icon: isSaved ? Icons.bookmark : Icons.bookmark_border,
            color: isSaved ? colors.primary : null,
            semanticLabel: isSaved ? 'Retirer des enregistrements' : 'Enregistrer',
            onTap: onSave,
          ),
        ],
      ),
    );
  }
}
