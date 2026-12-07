import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/utils/color_parser.dart';
import 'package:beninconnect/core/utils/date_formatter.dart';
import 'package:beninconnect/features/posts/domain/entities/comment.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:beninconnect/shared/models/reaction.dart';
import 'package:beninconnect/shared/widgets/app_avatar.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:beninconnect/shared/widgets/reaction_chips.dart';
import 'package:beninconnect/shared/widgets/social_rich_text.dart';
import 'package:flutter/material.dart';

/// Commentaire : avatar, auteur, texte, réactions, « Répondre » et cœur.
class CommentTile extends StatelessWidget {
  const CommentTile({
    super.key,
    required this.comment,
    required this.author,
    required this.currentUserId,
    required this.isPinned,
    required this.isByPostAuthor,
    required this.showMenu,
    required this.onReply,
    required this.onReact,
    required this.onLongPress,
    required this.onMenu,
    required this.onAuthorTap,
  });

  final Comment comment;
  final User author;
  final String currentUserId;
  final bool isPinned;
  final bool isByPostAuthor;
  final bool showMenu;
  final VoidCallback onReply;
  final ValueChanged<String> onReact;
  final VoidCallback onLongPress;
  final VoidCallback onMenu;
  final VoidCallback onAuthorTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final reply = comment.isReply;
    final liked = Reactions.mineOf(comment.reactions, currentUserId) == Reactions.heart;
    final hearts = comment.reactions.where((r) => r.emoji == Reactions.heart).length;
    final others = comment.reactions.where((r) => r.emoji != Reactions.heart).toList();

    return InkWell(
      onLongPress: onLongPress,
      child: Padding(
        padding: EdgeInsets.fromLTRB(reply ? 64 : 16, 8, 16, 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppAvatar(
              initials: author.initials,
              color: ColorParser.fromHex(author.avatarColor),
              imagePath: author.avatarImage,
              size: reply ? 28 : 36,
              onTap: onAuthorTap,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isPinned)
                    Row(
                      children: [
                        Icon(Icons.push_pin, size: 12, color: colors.textSecondary),
                        const SizedBox(width: 4),
                        const MutedText("Épinglé par l'auteur", style: TextStyle(fontSize: 12)),
                      ],
                    ),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: author.displayName, style: AppTextStyles.label.copyWith(color: colors.text)),
                        TextSpan(text: '  ${DateFormatter.compact(comment.createdAt)}'),
                        if (isByPostAuthor) const TextSpan(text: ' · Auteur'),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption.copyWith(color: colors.textSecondary),
                  ),
                  const SizedBox(height: 1),
                  SocialRichText(text: comment.content, mentionIds: comment.mentionIds),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      GestureDetector(
                        onTap: onReply,
                        child: Text('Répondre', style: AppTextStyles.label.copyWith(color: colors.textSecondary)),
                      ),
                      if (others.isNotEmpty) ...[
                        const SizedBox(width: 12),
                        Flexible(
                          child: ReactionChips(reactions: others, currentUserId: currentUserId, onToggle: onReact),
                        ),
                      ],
                      const Spacer(),
                      if (showMenu)
                        Semantics(
                          button: true,
                          label: 'Options du commentaire',
                          child: GestureDetector(
                            onTap: onMenu,
                            child: Icon(Icons.more_horiz, size: 18, color: colors.textSecondary),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            Semantics(
              button: true,
              label: liked ? "Je n'aime plus ce commentaire" : "J'aime ce commentaire",
              child: GestureDetector(
                onTap: () => onReact(Reactions.heart),
                child: Padding(
                  padding: const EdgeInsets.only(top: 10, left: 8),
                  child: Column(
                    children: [
                      Icon(
                        liked ? Icons.favorite : Icons.favorite_border,
                        size: 18,
                        color: liked ? colors.error : colors.textSecondary,
                      ),
                      if (hearts > 0) MutedText('$hearts', style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
