import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/utils/date_formatter.dart';
import 'package:beninconnect/features/messages/domain/entities/conversation_summary.dart';
import 'package:beninconnect/shared/widgets/app_avatar.dart';
import 'package:beninconnect/shared/widgets/app_badge.dart';
import 'package:beninconnect/shared/widgets/official_badge.dart';
import 'package:flutter/material.dart';

/// Discussion avec l'équipe BéninConnect, épinglée en tête (même avant le premier message).
class SupportTile extends StatelessWidget {
  const SupportTile({super.key, required this.summary, required this.preview, required this.onTap});

  final ConversationSummary? summary;
  final String? preview;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final s = summary;
    final unread = (s?.unreadCount ?? 0) > 0;
    final last = s?.lastMessage;
    return Semantics(
      button: true,
      label: "Écrire à l'équipe BéninConnect",
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: colors.primaryLight,
            border: Border(bottom: BorderSide(color: colors.border, width: 0.5)),
          ),
          child: Row(
            children: [
              AppAvatar(initials: 'BC', color: const Color(0xFF087F5B), imagePath: s?.other.avatarImage, size: 50),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text('BéninConnect', style: AppTextStyles.label.copyWith(fontSize: 15, color: colors.text)),
                        const SizedBox(width: 4),
                        const OfficialBadge(),
                        const Spacer(),
                        if (last != null)
                          Text(
                            DateFormatter.chatTime(last.sentAt),
                            style: AppTextStyles.caption.copyWith(color: unread ? colors.primary : colors.textSecondary),
                          )
                        else
                          Icon(Icons.push_pin, size: 16, color: colors.primary),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            last == null ? 'Une question, une idée, un souci ? Écrivez-nous.' : preview ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption.copyWith(
                              color: unread ? colors.text : colors.textSecondary,
                              fontWeight: unread ? FontWeight.w600 : FontWeight.w400,
                            ),
                          ),
                        ),
                        if (unread) ...[const SizedBox(width: 8), AppBadge(count: s!.unreadCount)],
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
