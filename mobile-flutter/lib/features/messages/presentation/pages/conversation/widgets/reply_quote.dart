import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/features/messages/domain/entities/message_reply.dart';
import 'package:flutter/material.dart';

/// Message cité dans une réponse ; un appui fait défiler jusqu'à lui.
class ReplyQuote extends StatelessWidget {
  const ReplyQuote({super.key, required this.reply, required this.author, required this.mine, this.onTap});

  final MessageReply reply;
  final String author;
  final bool mine;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final accent = mine ? Colors.white : colors.primary;
    return Semantics(
      button: onTap != null,
      label: 'Réponse à $author',
      child: GestureDetector(
        onTap: reply.isDeleted ? null : onTap,
        child: Container(
          margin: const EdgeInsets.only(bottom: 6),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          decoration: BoxDecoration(
            color: mine ? Colors.white.withValues(alpha: 0.18) : colors.surfaceVariant,
            borderRadius: BorderRadius.circular(8),
            border: Border(left: BorderSide(color: accent, width: 3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(author, maxLines: 1, style: AppTextStyles.label.copyWith(fontSize: 12, color: accent)),
              Text(
                reply.isDeleted ? 'Message supprimé' : reply.excerpt,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption.copyWith(
                  color: (mine ? Colors.white : colors.text).withValues(alpha: 0.85),
                  fontStyle: reply.isDeleted ? FontStyle.italic : FontStyle.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
