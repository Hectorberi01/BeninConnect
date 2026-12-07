import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/utils/color_parser.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:beninconnect/shared/widgets/app_avatar.dart';
import 'package:beninconnect/shared/widgets/app_button.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:flutter/material.dart';

/// Membre bloqué avec le bouton « Débloquer ».
class BlockedUserTile extends StatelessWidget {
  const BlockedUserTile({super.key, required this.user, required this.onUnblock});

  final User user;
  final VoidCallback onUnblock;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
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
                  style: AppTextStyles.label.copyWith(color: colors.text),
                ),
                if (user.location.isNotEmpty) MutedText(user.location, maxLines: 1),
              ],
            ),
          ),
          AppButton(label: 'Débloquer', kind: AppButtonKind.secondary, small: true, onPressed: onUnblock),
        ],
      ),
    );
  }
}
