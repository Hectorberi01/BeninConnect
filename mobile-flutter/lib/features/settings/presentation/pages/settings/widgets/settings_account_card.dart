import 'package:beninconnect/core/theme/app_text_styles.dart';
import 'package:beninconnect/core/theme/theme_context.dart';
import 'package:beninconnect/core/utils/color_parser.dart';
import 'package:beninconnect/features/users/domain/entities/user.dart';
import 'package:beninconnect/shared/widgets/app_avatar.dart';
import 'package:beninconnect/shared/widgets/app_card.dart';
import 'package:beninconnect/shared/widgets/muted_text.dart';
import 'package:flutter/material.dart';

/// Membre connecté, avec accès à « Modifier le profil ».
class SettingsAccountCard extends StatelessWidget {
  const SettingsAccountCard({super.key, required this.user, required this.onEdit});

  final User user;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AppCard(
      onTap: onEdit,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          AppAvatar(
            initials: user.initials,
            color: ColorParser.fromHex(user.avatarColor),
            imagePath: user.avatarImage,
            size: 52,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.displayName, style: AppTextStyles.h3.copyWith(color: colors.text)),
                MutedText(user.email, maxLines: 1),
              ],
            ),
          ),
          Text('Modifier', style: AppTextStyles.label.copyWith(color: colors.primary)),
        ],
      ),
    );
  }
}
