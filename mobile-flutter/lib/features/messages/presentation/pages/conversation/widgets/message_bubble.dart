import 'package:beninconnect/core/theme/app_shadows.dart';
import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/utils/date_formatter.dart';
import 'package:beninconnect/features/messages/domain/entities/message.dart';
import 'package:beninconnect/features/messages/presentation/pages/conversation/widgets/message_attachment_view.dart';
import 'package:beninconnect/features/messages/presentation/pages/conversation/widgets/reply_quote.dart';
import 'package:beninconnect/shared/widgets/reaction_chips.dart';
import 'package:beninconnect/shared/widgets/shared_post_preview.dart';
import 'package:beninconnect/shared/widgets/social_rich_text.dart';
import 'package:flutter/material.dart';

/// Bulle d'un message (verte pour les miens) avec citation, pièce jointe, réactions et heure.
class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.message,
    required this.mine,
    required this.currentUserId,
    required this.replyAuthor,
    required this.onLongPress,
    required this.onToggleReaction,
    required this.onReplyTap,
  });

  final Message message;
  final bool mine;
  final String currentUserId;

  /// « Vous » ou le prénom de l'auteur du message cité.
  final String Function(String senderId) replyAuthor;
  final VoidCallback onLongPress;
  final ValueChanged<String> onToggleReaction;
  final ValueChanged<String> onReplyTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final deleted = message.isDeleted;
    final onGreen = mine && !deleted;
    final metaStyle = AppTextStyles.caption.copyWith(
      fontSize: 11,
      color: onGreen ? const Color(0xFFD1FAE5) : colors.textSecondary,
    );
    const radius = Radius.circular(18);
    const tail = Radius.circular(6);

    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (deleted)
          Text(
            'Message supprimé',
            style: AppTextStyles.body.copyWith(color: colors.textSecondary, fontStyle: FontStyle.italic),
          )
        else ...[
          if (message.replyTo case final reply?)
            ReplyQuote(
              reply: reply,
              author: replyAuthor(reply.senderId),
              mine: mine,
              onTap: () => onReplyTap(reply.id),
            ),
          if (message.attachment case final attachment?)
            MessageAttachmentView(message: message, attachment: attachment, mine: mine),
          if (message.sharedPostId case final postId?) SharedPostPreview(postId: postId, onDark: mine),
          if (message.content.isNotEmpty)
            SocialRichText(text: message.content, color: onGreen ? Colors.white : null),
        ],
        const SizedBox(height: 2),
        Align(
          alignment: Alignment.centerRight,
          widthFactor: 1,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (message.isSimulated) ...[Text('Simulé', style: metaStyle), const SizedBox(width: 6)],
              if (!deleted && message.editedAt != null) ...[Text('modifié', style: metaStyle), const SizedBox(width: 6)],
              Text(DateFormatter.clock(message.sentAt), style: metaStyle),
              if (mine && !deleted) ...[
                const SizedBox(width: 4),
                Icon(message.isRead ? Icons.done_all : Icons.done, size: 14, color: metaStyle.color),
              ],
            ],
          ),
        ),
      ],
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      child: Column(
        crossAxisAlignment: mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Semantics(
            hint: deleted
                ? null
                : mine
                    ? 'Appui long pour répondre, réagir, modifier ou supprimer'
                    : 'Appui long pour répondre ou réagir',
            child: GestureDetector(
              onLongPress: deleted ? null : onLongPress,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: onGreen
                        ? LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [colors.primaryTop, colors.primary],
                          )
                        : null,
                    color: onGreen ? null : (deleted ? Colors.transparent : colors.glassStrong),
                    border: onGreen ? null : Border.all(color: colors.glassBorder),
                    borderRadius: BorderRadius.only(
                      topLeft: radius,
                      topRight: radius,
                      bottomLeft: mine ? radius : tail,
                      bottomRight: mine ? tail : radius,
                    ),
                    boxShadow: deleted ? null : AppShadows.depth(colors),
                  ),
                  child: body,
                ),
              ),
            ),
          ),
          if (!deleted && message.reactions.isNotEmpty)
            Transform.translate(
              offset: const Offset(0, -6),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: ReactionChips(
                  reactions: message.reactions,
                  currentUserId: currentUserId,
                  onToggle: onToggleReaction,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
