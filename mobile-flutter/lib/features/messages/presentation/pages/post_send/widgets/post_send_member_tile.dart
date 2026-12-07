import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/utils/color_parser.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:beninconnect/shared/widgets/app_avatar.dart';
import 'package:beninconnect/shared/widgets/app_button.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:flutter/material.dart';

/// Membre destinataire : bouton « Envoyer », puis « Envoyé ».
class PostSendMemberTile extends StatelessWidget {
  const PostSendMemberTile({
    super.key,
    required this.user,
    required this.subtitle,
    required this.sent,
    required this.sending,
    required this.onSend,
  });

  final User user;
  final String subtitle;
  final bool sent;
  final bool sending;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: colors.border, width: 0.5))),
      child: Row(
        children: [
          AppAvatar(
            initials: user.initials,
            color: ColorParser.fromHex(user.avatarColor),
            imagePath: user.avatarImage,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.label.copyWith(fontSize: 15, color: colors.text),
                ),
                if (subtitle.isNotEmpty) MutedText(subtitle, maxLines: 1),
              ],
            ),
          ),
          if (sent)
            Row(
              children: [
                Icon(Icons.check, size: 18, color: colors.primary),
                const SizedBox(width: 4),
                Text('Envoyé', style: AppTextStyles.label.copyWith(color: colors.primary)),
              ],
            )
          else
            AppButton(label: 'Envoyer', small: true, loading: sending, onPressed: onSend),
        ],
      ),
    );
  }
}
