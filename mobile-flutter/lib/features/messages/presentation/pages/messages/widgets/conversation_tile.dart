import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/utils/color_parser.dart';
import 'package:beninconnect/core/utils/date_formatter.dart';
import 'package:beninconnect/features/messages/domain/entities/conversation_summary.dart';
import 'package:beninconnect/shared/widgets/app_avatar.dart';
import 'package:beninconnect/shared/widgets/app_badge.dart';
import 'package:flutter/material.dart';

/// Ligne d'une discussion : avatar, nom, aperçu, heure et non lus.
class ConversationTile extends StatelessWidget {
  const ConversationTile({
    super.key,
    required this.summary,
    required this.preview,
    required this.onTap,
    required this.onLongPress,
  });

  final ConversationSummary summary;
  final String preview;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final other = summary.other;
    final unread = summary.unreadCount > 0;
    return Semantics(
      hint: 'Appui long pour supprimer la discussion',
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: colors.border, width: 0.5))),
          child: Row(
            children: [
              AppAvatar(
                initials: other.initials,
                color: ColorParser.fromHex(other.avatarColor),
                imagePath: other.avatarImage,
                size: 50,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            other.displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.label.copyWith(fontSize: 15, color: colors.text),
                          ),
                        ),
                        Text(
                          DateFormatter.chatTime(summary.lastActivity),
                          style: AppTextStyles.caption.copyWith(color: unread ? colors.primary : colors.textSecondary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            preview,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption.copyWith(
                              color: unread ? colors.text : colors.textSecondary,
                              fontWeight: unread ? FontWeight.w600 : FontWeight.w400,
                            ),
                          ),
                        ),
                        if (unread) ...[const SizedBox(width: 8), AppBadge(count: summary.unreadCount)],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
